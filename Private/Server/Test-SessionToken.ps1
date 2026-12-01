function Test-SessionToken {
    <#
    .SYNOPSIS
        Verifies a request carries the session cookie, replying 401 if it does not.
    .DESCRIPTION
        The cookie is named et_session_<port> so two portals on different ports (each with
        its own token) do not overwrite each other's cookie — cookies are not port-scoped.
        Writes the 401 and a Security log entry itself and returns $false so the caller can
        skip the handler. If the server holds no token the answer is always $false.
    .PARAMETER Context
        The request context (needs Request.Url.Port and Request.Cookies).
    .OUTPUTS
        Boolean — $true when the cookie matches the session token.
    .EXAMPLE
        if (Test-SessionToken -Context $Context) { Get-ApiStatus -Context $Context }
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param(
        [Parameter(Mandatory)][object]$Context
    )

    $request  = $Context.Request
    $cookie   = $request.Cookies["et_session_$($request.Url.Port)"]
    $supplied = if ($cookie) { [string]$cookie.Value } else { $null }
    $expected = if ($script:ServerState) { [string]$script:ServerState.Token } else { $null }

    if (Test-TokenMatch -Expected $expected -Supplied $supplied) { return $true }

    Write-TimelineLog -Level Warning -Source 'Security' `
        -Message "$($request.Url.LocalPath) requested without a valid session cookie — blocked"
    Write-ErrorResponse -Context $Context -StatusCode 401 `
        -Message 'Session expired or not authorised. Use the URL printed in the console.'
    return $false
}
