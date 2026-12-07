# Re-crea los junctions de Amado hacia esta carpeta maestra (C:\DAG\Agents Team - DAG\agentes\amado).
# Uso: powershell -ExecutionPolicy Bypass -File "C:\DAG\Agents Team - DAG\agentes\amado\sincronizar.ps1"
# No requiere permisos de administrador (usa junctions de directorio).

$ErrorActionPreference = "Stop"
$master = "C:\DAG\Agents Team - DAG\agentes\amado"

$links = @(
    (Join-Path $env:USERPROFILE ".cursor\skills\amado"),
    (Join-Path $env:USERPROFILE ".claude\skills\amado"),
    (Join-Path $env:USERPROFILE ".claude-trabajo\skills\amado"),
    (Join-Path $env:USERPROFILE ".agents\skills\amado"),
    (Join-Path $env:USERPROFILE ".gemini\config\skills\amado")
)

foreach ($l in $links) {
    $parent = Split-Path $l -Parent
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent | Out-Null }
    if (Test-Path $l) { Remove-Item $l -Recurse -Force }
    cmd /c mklink /J "$l" "$master" | Out-Null
    $item = Get-Item $l -Force
    "{0} -> {1}" -f $l, $item.Target[0]
}

Write-Output "Amado sincronizada. Origen unico: $master"
