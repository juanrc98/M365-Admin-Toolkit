#Requires -Modules Pester

# Tests del módulo M365AdminToolkit.
# Usan mocks de los cmdlets de Microsoft Graph, así que se ejecutan SIN tenant ni red.
# Ejecutar:  Invoke-Pester ./tests

BeforeAll {
    $modulePath = Join-Path $PSScriptRoot '..' 'M365AdminToolkit' 'M365AdminToolkit.psd1'
    Import-Module $modulePath -Force
}

Describe 'M365AdminToolkit - manifiesto y exportaciones' {

    It 'el manifiesto es válido' {
        $manifest = Join-Path $PSScriptRoot '..' 'M365AdminToolkit' 'M365AdminToolkit.psd1'
        { Test-ModuleManifest -Path $manifest -ErrorAction Stop } | Should -Not -Throw
    }

    It 'exporta exactamente las funciones públicas esperadas' {
        $expected = 'New-M365User','Disable-M365User','Get-M365LicenseReport','Get-M365MfaReport','Get-M365InactiveUser'
        $exported = (Get-Command -Module M365AdminToolkit).Name
        $exported | Should -Be ($expected | Sort-Object)
    }
}

Describe 'Get-M365LicenseReport' {

    BeforeAll {
        # Evita que el helper intente conectar de verdad.
        Mock -ModuleName M365AdminToolkit Connect-ToGraph {}

        Mock -ModuleName M365AdminToolkit Get-MgSubscribedSku {
            @(
                [pscustomobject]@{
                    SkuPartNumber = 'SPE_E3'
                    ConsumedUnits = 8
                    PrepaidUnits  = [pscustomobject]@{ Enabled = 10 }
                },
                [pscustomobject]@{
                    SkuPartNumber = 'EXCHANGESTANDARD'
                    ConsumedUnits = 5
                    PrepaidUnits  = [pscustomobject]@{ Enabled = 5 }
                }
            )
        }
    }

    It 'calcula correctamente las unidades disponibles' {
        $r = Get-M365LicenseReport
        ($r | Where-Object Licencia -eq 'SPE_E3').Disponibles | Should -Be 2
    }

    It 'calcula el porcentaje de uso' {
        $r = Get-M365LicenseReport
        ($r | Where-Object Licencia -eq 'SPE_E3').UsoPct | Should -Be 80
    }

    It 'con -OnlyWithAvailable oculta las licencias agotadas' {
        $r = Get-M365LicenseReport -OnlyWithAvailable
        $r.Licencia | Should -Not -Contain 'EXCHANGESTANDARD'
    }
}

Describe 'New-M365User - validación de parámetros' {

    BeforeAll {
        Mock -ModuleName M365AdminToolkit Connect-ToGraph {}
    }

    It 'rechaza un UserPrincipalName con formato no válido' {
        { New-M365User -DisplayName 'Test' -UserPrincipalName 'no-es-un-email' -WhatIf } |
            Should -Throw
    }

    It 'acepta -WhatIf sin crear nada' {
        Mock -ModuleName M365AdminToolkit New-MgUser {}
        New-M365User -DisplayName 'Ana López' -UserPrincipalName 'ana.lopez@contoso.com' -WhatIf
        Should -Invoke -ModuleName M365AdminToolkit New-MgUser -Times 0
    }
}
