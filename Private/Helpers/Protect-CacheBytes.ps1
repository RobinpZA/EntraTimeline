function Protect-CacheBytes {
    <#
    .SYNOPSIS
        Encrypts bytes with DPAPI for the current Windows user.
    .DESCRIPTION
        Cache files hold tenant activity. DPAPI CurrentUser ties them to this user's
        Windows logon, so a copied cache folder (or another local user) cannot read them.
        A fixed module entropy keeps other DPAPI-using apps of the same user from
        decrypting the files by accident.
    .PARAMETER Bytes
        Plaintext bytes.
    .OUTPUTS
        Byte[] — the protected blob.
    .EXAMPLE
        $blob = Protect-CacheBytes -Bytes ([Text.Encoding]::UTF8.GetBytes($json))
    #>
    [CmdletBinding()]
    [OutputType([byte[]])]
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][byte[]]$Bytes
    )

    if (-not $IsWindows) { throw 'EntraTimeline cache encryption requires Windows (DPAPI).' }

    $entropy = [System.Text.Encoding]::UTF8.GetBytes('EntraTimeline.Cache.v1')
    return , [System.Security.Cryptography.ProtectedData]::Protect(
        $Bytes, $entropy, [System.Security.Cryptography.DataProtectionScope]::CurrentUser)
}
