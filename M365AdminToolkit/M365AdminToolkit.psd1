@{
    RootModule        = 'M365AdminToolkit.psm1'
    ModuleVersion     = '0.1.0'
    GUID              = 'b6f1e7a2-3c4d-4e5f-9a8b-1c2d3e4f5a6b'
    Author            = 'Juan Rodríguez Castellano'
    CompanyName       = 'reiderer'
    Copyright         = '(c) 2026 Juan Rodríguez Castellano. MIT License.'
    Description       = 'Toolkit de administración de Microsoft 365 / Entra ID vía Microsoft Graph: alta y baja de usuarios y reportes de licencias, MFA y cuentas inactivas.'
    PowerShellVersion = '7.2'

    # Submódulos de Microsoft Graph que realmente usa el toolkit.
    RequiredModules = @(
        'Microsoft.Graph.Authentication',
        'Microsoft.Graph.Users',
        'Microsoft.Graph.Groups',
        'Microsoft.Graph.Identity.DirectoryManagement',
        'Microsoft.Graph.Reports'
    )

    FunctionsToExport = @(
        'New-M365User',
        'Disable-M365User',
        'Get-M365LicenseReport',
        'Get-M365MfaReport',
        'Get-M365InactiveUser'
    )
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()

    PrivateData = @{
        PSData = @{
            Tags         = @('Microsoft365','EntraID','MicrosoftGraph','Automation','SysAdmin','Intune','PowerShell')
            LicenseUri   = 'https://opensource.org/licenses/MIT'
            ProjectUri   = 'https://github.com/juanrc98/M365-Admin-Toolkit'
            ReleaseNotes = 'Versión inicial: onboarding, offboarding y reportes (licencias, MFA, inactividad).'
        }
    }
}
