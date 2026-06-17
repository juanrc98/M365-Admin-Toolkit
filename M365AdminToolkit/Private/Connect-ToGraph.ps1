function Connect-ToGraph {
    <#
    .SYNOPSIS
        Garantiza una conexión a Microsoft Graph con los scopes necesarios.

    .DESCRIPTION
        Comprueba si ya hay una sesión de Microsoft Graph activa con los permisos
        requeridos. Si no la hay, lanza Connect-MgGraph solicitando esos scopes.
        Función interna del módulo; no se exporta.

    .PARAMETER Scopes
        Lista de scopes de Microsoft Graph que necesita la operación.

    .EXAMPLE
        Connect-ToGraph -Scopes 'User.ReadWrite.All','Group.ReadWrite.All'
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string[]] $Scopes
    )

    $context = Get-MgContext -ErrorAction SilentlyContinue

    $needsConnect = $true
    if ($context) {
        $missing = $Scopes | Where-Object { $_ -notin $context.Scopes }
        if (-not $missing) { $needsConnect = $false }
    }

    if ($needsConnect) {
        Write-Verbose "Conectando a Microsoft Graph con scopes: $($Scopes -join ', ')"
        Connect-MgGraph -Scopes $Scopes -NoWelcome -ErrorAction Stop | Out-Null
    }
    else {
        Write-Verbose 'Reutilizando sesión de Microsoft Graph existente.'
    }
}
