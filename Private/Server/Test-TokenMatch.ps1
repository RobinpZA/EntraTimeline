function Test-TokenMatch {
    <#
    .SYNOPSIS
        Constant-time comparison of a supplied token against the expected one.
    .DESCRIPTION
        Fails closed: a null/empty expected token (none configured) or a null/empty
        supplied token never matches, so "no token configured" can never mean "allow".
        FixedTimeEquals avoids leaking the matching prefix length through timing.
    .PARAMETER Expected
        The session token the server holds.
    .PARAMETER Supplied
        The token presented by the client.
    .OUTPUTS
        Boolean — $true only when both are non-empty and identical.
    .EXAMPLE
        Test-TokenMatch -Expected $script:ServerState.Token -Supplied $cookieValue
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [AllowNull()][AllowEmptyString()][string]$Expected,
        [AllowNull()][AllowEmptyString()][string]$Supplied
    )

    if ([string]::IsNullOrEmpty($Expected) -or [string]::IsNullOrEmpty($Supplied)) { return $false }

    $a = [System.Text.Encoding]::UTF8.GetBytes($Expected)
    $b = [System.Text.Encoding]::UTF8.GetBytes($Supplied)

    # FixedTimeEquals returns false immediately for different lengths; the length of a
    # fixed-size token is not a secret.
    return [System.Security.Cryptography.CryptographicOperations]::FixedTimeEquals($a, $b)
}
