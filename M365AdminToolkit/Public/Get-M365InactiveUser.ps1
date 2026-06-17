function Get-M365InactiveUser {
    <#
    .SYNOPSIS
        Lista usuarios que no han iniciado sesión en los últimos N días.

    .DESCRIPTION
        Consulta la propiedad signInActivity de cada usuario y devuelve aquellos cuyo
        último inicio de sesión es anterior al umbral indicado (o que nunca han iniciado
        sesión). Útil para revisar cuentas candidatas a deshabilitar o a liberar licencia.

    .PARAMETER DaysInactive
        Número de días de inactividad a partir del cual se considera inactivo (por defecto 90).

    .PARAMETER IncludeNeverSignedIn
        Incluye también las cuentas sin ningún inicio de sesión registrado.

    .EXAMPLE
        Get-M365InactiveUser -DaysInactive 60 | Format-Table -AutoSize

    .OUTPUTS
        PSCustomObject (uno por usuario inactivo)
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [ValidateRange(1, 3650)]
        [int] $DaysInactive = 90,

        [switch] $IncludeNeverSignedIn
    )

    Connect-ToGraph -Scopes 'User.Read.All','AuditLog.Read.All'

    $threshold = (Get-Date).AddDays(-$DaysInactive)

    $users = Get-MgUser -All -Property 'id,displayName,userPrincipalName,accountEnabled,signInActivity'

    $report = foreach ($u in $users) {
        $last = $u.SignInActivity.LastSignInDateTime

        $isInactive = if ($null -eq $last) {
            $IncludeNeverSignedIn.IsPresent
        }
        else {
            $last -lt $threshold
        }

        if ($isInactive) {
            [pscustomobject]@{
                Usuario        = $u.UserPrincipalName
                Nombre         = $u.DisplayName
                Habilitada     = $u.AccountEnabled
                UltimoAcceso   = if ($last) { $last } else { 'Nunca' }
                DiasInactivo   = if ($last) { [int]((Get-Date) - $last).TotalDays } else { $null }
            }
        }
    }

    return $report | Sort-Object DiasInactivo -Descending
}
