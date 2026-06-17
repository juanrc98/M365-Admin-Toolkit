# Changelog

Todas las novedades relevantes de este proyecto se documentan aquí.
El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/)
y el proyecto usa [versionado semántico](https://semver.org/lang/es/).

## [0.1.0] - 2026-06-17
### Añadido
- `New-M365User`: alta de usuario en Entra ID con licencia, grupos y manager.
- `Disable-M365User`: baja segura (deshabilita, revoca sesiones, quita licencias y grupos).
- `Get-M365LicenseReport`: informe de uso de licencias del tenant.
- `Get-M365MfaReport`: estado de registro de MFA por usuario.
- `Get-M365InactiveUser`: cuentas inactivas por último inicio de sesión.
- Tests con Pester (mocks de Graph) y CI con PSScriptAnalyzer + Pester.

### Roadmap
- Informe de dispositivos Intune obsoletos.
- Onboarding masivo desde CSV.
- Soporte de autenticación por app registration (no interactiva) para automatización.
