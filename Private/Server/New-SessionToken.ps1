function New-SessionToken {
    <#
    .SYNOPSIS
        Generates a random per-session access token (32 bytes, base64url, no padding).
    .DESCRIPTION
        The token gates /api/* so another local user or process that finds the loopback
        port cannot read tenant data. 256 bits from the OS CSPRNG makes guessing
        infeasible; base64url keeps it safe in a URL and a cookie value without escaping.
    .OUTPUTS
        String — 43 characters of [A-Za-z0-9_-].
    .EXAMPLE
        $script:ServerState.Token = New-SessionToken
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param()

    $bytes = [byte[]]::new(32)
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
    return [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_')
}
