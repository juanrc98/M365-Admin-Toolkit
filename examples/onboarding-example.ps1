<#
    examples/onboarding-example.ps1
    Ejemplo de uso del toolkit para el alta de un empleado.
    Ejecuta primero en modo -WhatIf para ver qué haría sin aplicar cambios.
#>

Import-Module "$PSScriptRoot/../M365AdminToolkit/M365AdminToolkit.psd1" -Force

# 1. Ver qué licencias hay disponibles antes de asignar.
Get-M365LicenseReport -OnlyWithAvailable | Format-Table -AutoSize

# 2. Alta del usuario (modo simulación). Quita -WhatIf para ejecutarlo de verdad.
New-M365User -DisplayName 'Ana López' `
             -UserPrincipalName 'ana.lopez@contoso.com' `
             -LicenseSkuPartNumber 'SPE_E3' `
             -GroupId '00000000-0000-0000-0000-000000000001' `
             -ManagerUserPrincipalName 'jefa.equipo@contoso.com' `
             -WhatIf

# 3. Comprobaciones de seguridad recurrentes:
#    - Usuarios sin MFA (empezando por administradores)
Get-M365MfaReport -OnlyWithoutMfa | Format-Table -AutoSize

#    - Cuentas inactivas (candidatas a revisar o liberar licencia)
Get-M365InactiveUser -DaysInactive 90 | Format-Table -AutoSize
