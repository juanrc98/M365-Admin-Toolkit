function Resolve-LicenseSku {
    <#
    .SYNOPSIS
        Traduce el SkuPartNumber de una licencia (p. ej. 'SPE_E3') a su SkuId (GUID).

    .DESCRIPTION
        Consulta las licencias del tenant con Get-MgSubscribedSku y devuelve el
        SkuId correspondiente al SkuPartNumber indicado. Función interna del módulo.

    .PARAMETER SkuPartNumber
        Nombre corto de la licencia tal y como aparece en Get-MgSubscribedSku
        (por ejemplo 'SPE_E3', 'O365_BUSINESS_PREMIUM', 'ENTERPRISEPACK').

    .EXAMPLE
        Resolve-LicenseSku -SkuPartNumber 'SPE_E3'
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string] $SkuPartNumber
    )

    $sku = Get-MgSubscribedSku -All |
        Where-Object SkuPartNumber -eq $SkuPartNumber |
        Select-Object -First 1

    if (-not $sku) {
        throw "No se encontró ninguna licencia con SkuPartNumber '$SkuPartNumber' en el tenant."
    }

    if (($sku.PrepaidUnits.Enabled - $sku.ConsumedUnits) -le 0) {
        Write-Warning "La licencia '$SkuPartNumber' no tiene unidades disponibles (consumidas: $($sku.ConsumedUnits)/$($sku.PrepaidUnits.Enabled))."
    }

    return $sku.SkuId
}
