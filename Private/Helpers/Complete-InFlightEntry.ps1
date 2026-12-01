function Complete-InFlightEntry {
    <#
    .SYNOPSIS
        Releases an in-flight entry: stores the result, unregisters it and wakes waiters.
    .DESCRIPTION
        Always called from the owner's finally so a failed collection never leaves waiters
        blocked. With no Result the waiters wake, find nothing and collect for themselves.
    .PARAMETER State
        The shared synchronized ServerState hashtable.
    .PARAMETER Key
        De-duplication key used with Get-InFlightEntry.
    .PARAMETER Entry
        The entry returned by Get-InFlightEntry.
    .PARAMETER Result
        Optional object with All/Complete/Warnings for the waiters.
    .EXAMPLE
        Complete-InFlightEntry -State $script:ServerState -Key $key -Entry $slot.Entry -Result $shared
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][hashtable]$State,
        [Parameter(Mandatory)][string]$Key,
        [Parameter(Mandatory)][object]$Entry,
        [object]$Result
    )

    $Entry.Result = $Result

    [System.Threading.Monitor]::Enter($State.SyncRoot)
    try {
        # Remove before Set so a woken waiter that retries registers a fresh entry.
        if ($State.InFlight) { $State.InFlight.Remove($Key) }
    } finally {
        [System.Threading.Monitor]::Exit($State.SyncRoot)
    }

    $Entry.Done.Set()
}
