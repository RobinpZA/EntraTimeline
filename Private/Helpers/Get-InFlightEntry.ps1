function Get-InFlightEntry {
    <#
    .SYNOPSIS
        Joins an in-flight timeline collection for a key, or registers the caller as its owner.
    .DESCRIPTION
        ServerState is the only state shared across request workers, so de-duplication of
        concurrent collections lives there. Lookup and registration happen under the
        ServerState.SyncRoot monitor so exactly one caller becomes the owner.
        The entry holds a ManualResetEventSlim that waiters block on, plus the Result the
        owner stores before setting it.
    .PARAMETER State
        The shared synchronized ServerState hashtable.
    .PARAMETER Key
        De-duplication key, "tenantId|cacheKey".
    .OUTPUTS
        PSCustomObject — Owner (bool) and Entry (the shared entry).
    .EXAMPLE
        $slot = Get-InFlightEntry -State $script:ServerState -Key "$tenantId|$cacheKey"
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][hashtable]$State,
        [Parameter(Mandatory)][string]$Key
    )

    [System.Threading.Monitor]::Enter($State.SyncRoot)
    try {
        if (-not $State.InFlight) { $State.InFlight = @{} }

        if ($State.InFlight.ContainsKey($Key)) {
            return [PSCustomObject]@{ Owner = $false; Entry = $State.InFlight[$Key] }
        }

        $entry = [PSCustomObject]@{
            Done   = [System.Threading.ManualResetEventSlim]::new($false)
            Result = $null
        }
        $State.InFlight[$Key] = $entry
        return [PSCustomObject]@{ Owner = $true; Entry = $entry }
    } finally {
        [System.Threading.Monitor]::Exit($State.SyncRoot)
    }
}
