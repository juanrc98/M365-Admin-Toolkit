function New-M365User {
    <#
    .SYNOPSIS
        Da de alta un usuario en Entra ID y lo deja listo: licencia y grupos.

    .DESCRIPTION
        Automatiza el onboarding de un empleado:
          1. Crea la cuenta en Entra ID con una contraseña temporal (cambio obligatorio).
          2. Le asigna una licencia de Microsoft 365 (por SkuPartNumber).
          3. Lo añade a los grupos indicados.
          4. Opcionalmente asigna un manager.

        Soporta -WhatIf / -Confirm para validar antes de aplicar cambios.

    .PARAMETER DisplayName
        Nombre completo del usuario (p. ej. 'Ana López').

    .PARAMETER UserPrincipalName
        UPN / correo de inicio de sesión (p. ej. 'ana.lopez@contoso.com').

    .PARAMETER LicenseSkuPartNumber
        SkuPartNumber de la licencia a asignar (p. ej. 'SPE_E3'). Opcional.

    .PARAMETER GroupId
        Uno o varios ObjectId de grupos a los que añadir al usuario. Opcional.

    .PARAMETER ManagerUserPrincipalName
        UPN del manager del usuario. Opcional.

    .PARAMETER UsageLocation
        Código de país ISO de dos letras para poder asignar licencias (por defecto 'ES').

    .EXAMPLE
        New-M365User -DisplayName 'Ana López' -UserPrincipalName 'ana.lopez@contoso.com' `
            -LicenseSkuPartNumber 'SPE_E3' -GroupId '1111-2222','3333-4444' -WhatIf

        Muestra qué haría sin aplicar cambios.

    .OUTPUTS
        Microsoft.Graph.PowerShell.Models.MicrosoftGraphUser
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
    param(
        [Parameter(Mandatory)]
        [string] $DisplayName,

        [Parameter(Mandatory)]
        [ValidatePattern('^[^@\s]+@[^@\s]+\.[^@\s]+$')]
        [string] $UserPrincipalName,

        [string] $LicenseSkuPartNumber,

        [string[]] $GroupId,

        [string] $ManagerUserPrincipalName,

        [ValidatePattern('^[A-Za-z]{2}$')]
        [string] $UsageLocation = 'ES'
    )

    begin {
        Connect-ToGraph -Scopes 'User.ReadWrite.All','Group.ReadWrite.All','Organization.Read.All'
        $mailNickname = ($UserPrincipalName -split '@')[0]
    }

    process {
        if (-not $PSCmdlet.ShouldProcess($UserPrincipalName, 'Crear usuario en Entra ID')) {
            return
        }

        # --- 1. Crear la cuenta ---
        $tempPassword = [System.Web.Security.Membership]::GeneratePassword(16, 4)
        $passwordProfile = @{
            Password                      = $tempPassword
            ForceChangePasswordNextSignIn = $true
        }

        try {
            $user = New-MgUser -DisplayName $DisplayName `
                               -UserPrincipalName $UserPrincipalName `
                               -MailNickname $mailNickname `
                               -AccountEnabled `
                               -UsageLocation $UsageLocation `
                               -PasswordProfile $passwordProfile `
                               -ErrorAction Stop
            Write-Verbose "Usuario creado: $($user.Id)"
        }
        catch {
            throw "Error creando el usuario '$UserPrincipalName': $_"
        }

        # --- 2. Licencia ---
        if ($LicenseSkuPartNumber) {
            $skuId = Resolve-LicenseSku -SkuPartNumber $LicenseSkuPartNumber
            Set-MgUserLicense -UserId $user.Id `
                              -AddLicenses @(@{ SkuId = $skuId }) `
                              -RemoveLicenses @() -ErrorAction Stop | Out-Null
            Write-Verbose "Licencia '$LicenseSkuPartNumber' asignada."
        }

        # --- 3. Grupos ---
        foreach ($gid in $GroupId) {
            try {
                New-MgGroupMember -GroupId $gid -DirectoryObjectId $user.Id -ErrorAction Stop
                Write-Verbose "Añadido al grupo $gid."
            }
            catch {
                Write-Warning "No se pudo añadir al grupo $gid : $_"
            }
        }

        # --- 4. Manager ---
        if ($ManagerUserPrincipalName) {
            $manager = Get-MgUser -UserId $ManagerUserPrincipalName -ErrorAction Stop
            $ref = @{ '@odata.id' = "https://graph.microsoft.com/v1.0/users/$($manager.Id)" }
            Set-MgUserManagerByRef -UserId $user.Id -BodyParameter $ref -ErrorAction Stop
            Write-Verbose "Manager asignado: $ManagerUserPrincipalName."
        }

        Write-Host "Usuario '$DisplayName' creado correctamente. Contraseña temporal: $tempPassword" -ForegroundColor Green
        return $user
    }
}
