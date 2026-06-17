function Get-M365LicenseReport {
    <#
    .SYNOPSIS
        Informe de uso de licencias del tenant: asignadas, disponibles y coste potencial.

    .DESCRIPTION
        Recorre las licencias suscritas (Get-MgSubscribedSku) y devuelve, por cada SKU,
        las unidades totales, consumidas y disponibles, además del porcentaje de uso.
        Útil para detectar licencias desperdiciadas o a punto de agotarse.

    .PARAMETER OnlyWithAvailable
        Si se indica, devuelve solo las licencias que tienen unidades libres.

    .EXAMPLE
        Get-M365LicenseReport | Format-Table -AutoSize

    .EXAMPLE
        Get-M365LicenseReport | Export-Csv ./licencias.csv -NoTypeInformation -Encoding UTF8

    .OUTPUTS
        PSCustomObject (uno por SKU)
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [switch] $OnlyWithAvailable
    )

    Connect-ToGraph -Scopes 'Organization.Read.All'

    $report = Get-MgSubscribedSku -All | ForEach-Object {
        $enabled   = $_.PrepaidUnits.Enabled
        $consumed  = $_.ConsumedUnits
        $available = $enabled - $consumed
        $usage     = if ($enabled -gt 0) { [math]::Round(($consumed / $enabled) * 100, 1) } else { 0 }

        [pscustomobject]@{
            Licencia    = $_.SkuPartNumber
            Total       = $enabled
            Asignadas   = $consumed
            Disponibles = $available
            UsoPct      = $usage
        }
    }

    if ($OnlyWithAvailable) {
        $report = $report | Where-Object Disponibles -gt 0
    }

    return $report | Sort-Object UsoPct -Descending
}
