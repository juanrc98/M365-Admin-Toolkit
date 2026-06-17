# M365 Admin Toolkit

> Módulo de PowerShell para automatizar la administración diaria de **Microsoft 365 / Entra ID** vía **Microsoft Graph**: alta y baja de usuarios, y reportes de licencias, MFA y cuentas inactivas.

![PowerShell](https://img.shields.io/badge/PowerShell-7.2%2B-5391FE?logo=powershell&logoColor=white)
![Microsoft Graph](https://img.shields.io/badge/Microsoft%20Graph-SDK-0078D4?logo=microsoft)
![Tests](https://img.shields.io/badge/tests-Pester-green)
![License](https://img.shields.io/badge/license-MIT-blue)

---

## Por qué este proyecto

En una migración real a Microsoft 365 que llevé a cabo (+230 endpoints con Autopilot, Entra ID e Intune), las tareas que más se repetían no eran complejas, eran **repetitivas y propensas a error si se hacen a mano**: dar de alta usuarios con su licencia y sus grupos, dar de baja a quien se va sin dejar cabos sueltos de seguridad, y mantener visibilidad sobre licencias, MFA y cuentas muertas.

Este módulo encapsula esas tareas en funciones reutilizables, con validación, registro y soporte de `-WhatIf` para no romper nada en producción. No es una demo: está pensado como la base de una caja de herramientas de sysadmin que crece con el tiempo.

## Qué hace

| Función | Qué resuelve |
|---|---|
| `New-M365User` | **Onboarding**: crea la cuenta en Entra ID, asigna licencia, mete en grupos y asigna manager. |
| `Disable-M365User` | **Offboarding**: deshabilita la cuenta, revoca sesiones, quita licencias y saca de grupos. |
| `Get-M365LicenseReport` | Uso de licencias del tenant (total / asignadas / disponibles / % uso). |
| `Get-M365MfaReport` | Estado de registro de MFA por usuario, priorizando administradores sin MFA. |
| `Get-M365InactiveUser` | Cuentas sin inicio de sesión en los últimos N días. |

## Decisiones de diseño

- **Seguridad por defecto.** El offboarding revoca sesiones y quita licencias, no solo deshabilita. Los reportes de MFA y de inactividad están pensados para cerrar huecos, no para acumular dashboards.
- **`-WhatIf` / `-Confirm` en todo lo que modifica.** Las funciones que crean o cambian cuentas usan `SupportsShouldProcess`, así se puede validar antes de aplicar.
- **Sin secretos en el repo.** La configuración real del tenant (`licenses.json`) está en `.gitignore`; el repo solo incluye un `licenses.example.json`.
- **Privado vs. público.** Helpers internos (conexión a Graph, resolución de SKUs) viven en `Private/` y no se exportan.

## Estructura

```
M365-Admin-Toolkit/
├── M365AdminToolkit/
│   ├── M365AdminToolkit.psd1     # Manifiesto del módulo
│   ├── M365AdminToolkit.psm1     # Loader
│   ├── Public/                   # Funciones exportadas
│   ├── Private/                  # Helpers internos
│   └── config/                   # Mapeo de roles → licencia/grupos
├── tests/                        # Pruebas Pester (con mocks, sin tenant)
├── examples/                     # Ejemplos de uso
└── .github/workflows/ci.yml      # Lint (PSScriptAnalyzer) + tests (Pester)
```

## Requisitos

- PowerShell 7.2 o superior.
- Módulo [Microsoft.Graph](https://learn.microsoft.com/powershell/microsoftgraph/installation):
  ```powershell
  Install-Module Microsoft.Graph -Scope CurrentUser
  ```
- Una cuenta con permisos para los scopes que usa cada función (se solicitan automáticamente al conectar).

## Uso rápido

```powershell
# Importar el módulo
Import-Module ./M365AdminToolkit/M365AdminToolkit.psd1

# Alta de un empleado (modo simulación: quita -WhatIf para ejecutarlo de verdad)
New-M365User -DisplayName 'Ana López' -UserPrincipalName 'ana.lopez@contoso.com' `
             -LicenseSkuPartNumber 'SPE_E3' -GroupId '1111-2222' -WhatIf

# Baja de un empleado (pide confirmación)
Disable-M365User -UserPrincipalName 'ana.lopez@contoso.com' -Confirm

# Reportes
Get-M365LicenseReport | Format-Table -AutoSize
Get-M365MfaReport -OnlyWithoutMfa
Get-M365InactiveUser -DaysInactive 90
```

Cada función trae ayuda integrada:

```powershell
Get-Help New-M365User -Full
```

## Tests

Las pruebas usan mocks de los cmdlets de Graph, así que **corren sin tenant ni conexión**:

```powershell
Invoke-Pester ./tests
```

El pipeline de CI (GitHub Actions) ejecuta PSScriptAnalyzer y Pester en cada push a `main`.

## Roadmap

- [ ] Informe de dispositivos Intune obsoletos.
- [ ] Onboarding masivo desde CSV.
- [ ] Autenticación no interactiva (app registration) para ejecución programada.

## Autor

**Juan Rodríguez Castellano** — Administrador de sistemas (entorno Microsoft) y seguridad.
[reiderer.dev](https://reiderer.dev) · [LinkedIn](https://www.linkedin.com/in/juan-rodriguez-castellano/)

Licencia [MIT](LICENSE).
