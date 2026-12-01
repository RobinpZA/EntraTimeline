function Unprotect-CacheBytes {
    <#
    .SYNOPSIS
        Decrypts a DPAPI blob written by Protect-CacheBytes.
    .DESCRIPTION
        Throws if the blob was written by another user/machine or is corrupt; callers
        treat that as a cache miss.
    .PARAMETER Bytes
        The protected blob.
    .OUTPUTS
        Byte[] — the plaintext bytes.
    .EXAMPLE
        $json = [Text.Encoding]::UTF8.GetString((Unprotect-CacheBytes -Bytes $blob))
    #>
    [CmdletBinding()]
    [OutputType([byte[]])]
    param(
        [Parameter(Mandatory)][byte[]]$Bytes
    )

    if (-not $IsWindows) { throw 'EntraTimeline cache encryption requires Windows (DPAPI).' }

    $entropy = [System.Text.Encoding]::UTF8.GetBytes('EntraTimeline.Cache.v1')
    return , [System.Security.Cryptography.ProtectedData]::Unprotect(
        $Bytes, $entropy, [System.Security.Cryptography.DataProtectionScope]::CurrentUser)
}
