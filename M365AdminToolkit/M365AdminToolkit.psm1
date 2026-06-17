# M365AdminToolkit.psm1
# Loads every function from Public/ and Private/ and exports the public ones.

$Public  = @( Get-ChildItem -Path "$PSScriptRoot/Public/*.ps1"  -ErrorAction SilentlyContinue )
$Private = @( Get-ChildItem -Path "$PSScriptRoot/Private/*.ps1" -ErrorAction SilentlyContinue )

foreach ($file in @($Public + $Private)) {
    try {
        . $file.FullName
    }
    catch {
        Write-Error "No se pudo cargar la función $($file.FullName): $_"
    }
}

# Solo se exportan las funciones públicas; las de Private son helpers internos.
Export-ModuleMember -Function $Public.BaseName
