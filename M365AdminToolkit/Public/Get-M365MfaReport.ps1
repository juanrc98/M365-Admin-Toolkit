function Get-M365MfaReport {
    <#
    .SYNOPSIS
        Informe del estado de registro de MFA por usuario.

    .DESCRIPTION
        Usa el informe de métodos de autenticación de Entra ID
        (Get-MgReportAuthenticationMethodUserRegistrationDetail) para listar qué
        usuarios tienen MFA registrado y capacidad de autenticación fuerte.
        Permite filtrar para ver solo los que NO tienen MFA (los huecos de seguridad).

    .PARAMETER OnlyWithoutMfa
        Devuelve solo los usuarios sin MFA registrado.

    .EXAMPLE
        Get-M365MfaReport -OnlyWithoutMfa | Format-Table -AutoSize

    .OUTPUTS
        PSCustomObject (uno por usuario)
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [switch] $OnlyWithoutMfa
    )

    Connect-ToGraph -Scopes 'AuditLog.Read.All','UserAuthenticationMethod.Read.All'

    $details = Get-MgReportAuthenticationMethodUserRegistrationDetail -All

    $report = $details | ForEach-Object {
        [pscustomobject]@{
            Usuario         = $_.UserPrincipalName
            Nombre          = $_.UserDisplayName
            MfaRegistrado   = $_.IsMfaRegistered
            MfaCapaz        = $_.IsMfaCapable
            MetodosDefecto  = $_.DefaultMfaMethod
            Admin           = $_.IsAdmin
        }
    }

    if ($OnlyWithoutMfa) {
        $report = $report | Where-Object { -not $_.MfaRegistrado }
    }

    # Prioriza mostrar primero los administradores sin MFA: el mayor riesgo.
    return $report | Sort-Object @{ Expression = 'Admin'; Descending = $true }, MfaRegistrado
}
