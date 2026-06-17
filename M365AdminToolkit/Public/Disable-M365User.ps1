function Disable-M365User {
    <#
    .SYNOPSIS
        Da de baja un usuario: deshabilita la cuenta, cierra sesiones, quita licencias y grupos.

    .DESCRIPTION
        Automatiza el offboarding de un empleado de forma segura:
          1. Deshabilita la cuenta en Entra ID.
          2. Revoca todas las sesiones activas (invalida tokens / fuerza re-login).
          3. Quita todas las licencias asignadas (libera coste).
          4. Lo saca de todos sus grupos de seguridad.

        Soporta -WhatIf / -Confirm. Pensada para ejecutarse el día de la baja.

    .PARAMETER UserPrincipalName
        UPN del usuario a dar de baja.

    .PARAMETER KeepGroups
        Si se indica, no se eliminan las membresías de grupo (solo deshabilita y quita licencias).

    .EXAMPLE
        Disable-M365User -UserPrincipalName 'ana.lopez@contoso.com' -Confirm

        Pide confirmación antes de deshabilitar y limpiar la cuenta.

    .OUTPUTS
        PSCustomObject con el resumen de acciones realizadas.
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidatePattern('^[^@\s]+@[^@\s]+\.[^@\s]+$')]
        [string] $UserPrincipalName,

        [switch] $KeepGroups
    )

    begin {
        Connect-ToGraph -Scopes 'User.ReadWrite.All','Group.ReadWrite.All','Directory.ReadWrite.All'
    }

    process {
        $user = Get-MgUser -UserId $UserPrincipalName -Property 'id,displayName,assignedLicenses' -ErrorAction Stop

        if (-not $PSCmdlet.ShouldProcess($UserPrincipalName, 'Deshabilitar y limpiar cuenta (baja)')) {
            return
        }

        $actions = [ordered]@{
            User             = $UserPrincipalName
            AccountDisabled  = $false
            SessionsRevoked  = $false
            LicensesRemoved  = 0
            GroupsRemoved    = 0
        }

        # --- 1. Deshabilitar ---
        Update-MgUser -UserId $user.Id -AccountEnabled:$false -ErrorAction Stop
        $actions.AccountDisabled = $true

        # --- 2. Revocar sesiones ---
        try {
            Revoke-MgUserSignInSession -UserId $user.Id -ErrorAction Stop | Out-Null
            $actions.SessionsRevoked = $true
        }
        catch { Write-Warning "No se pudieron revocar las sesiones: $_" }

        # --- 3. Quitar licencias ---
        $skus = @($user.AssignedLicenses.SkuId)
        if ($skus.Count -gt 0) {
            Set-MgUserLicense -UserId $user.Id -AddLicenses @() -RemoveLicenses $skus -ErrorAction Stop | Out-Null
            $actions.LicensesRemoved = $skus.Count
        }

        # --- 4. Sacar de grupos ---
        if (-not $KeepGroups) {
            $groups = Get-MgUserMemberOf -UserId $user.Id -All |
                Where-Object { $_.AdditionalProperties['@odata.type'] -eq '#microsoft.graph.group' }
            foreach ($g in $groups) {
                try {
                    Remove-MgGroupMemberByRef -GroupId $g.Id -DirectoryObjectId $user.Id -ErrorAction Stop
                    $actions.GroupsRemoved++
                }
                catch { Write-Warning "No se pudo quitar del grupo $($g.Id): $_" }
            }
        }

        Write-Host "Baja completada para '$($user.DisplayName)'." -ForegroundColor Green
        return [pscustomobject]$actions
    }
}
