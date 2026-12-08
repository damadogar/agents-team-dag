# Re-crea los junctions del Cluster Seguridad hacia esta carpeta maestra (C:\DAG\Agents Team - DAG\agentes\cluster-seguridad).
# Uso: powershell -ExecutionPolicy Bypass -File "C:\DAG\Agents Team - DAG\agentes\cluster-seguridad\sincronizar.ps1"
# No requiere permisos de administrador (usa junctions de directorio).

$ErrorActionPreference = "Stop"
$master = "C:\DAG\Agents Team - DAG\agentes\cluster-seguridad"
# Copia el protocolo del equipo (fuente unica en la raiz del repo) dentro de esta carpeta,
# para que viaje por los junctions y el agente pueda leer ./TEAM-PROTOCOL.md.
$protocolo = Join-Path (Split-Path (Split-Path $master -Parent) -Parent) "TEAM-PROTOCOL.md"
if (Test-Path $protocolo) { Copy-Item $protocolo (Join-Path $master "TEAM-PROTOCOL.md") -Force }
# Copia el contrato del bus de agentes (fuente unica en la raiz) dentro de esta carpeta,
# para que la referencia ./AGENT-BUS.md de TEAM-PROTOCOL (seccion 14) resuelva por el junction.
$agentbus = Join-Path (Split-Path (Split-Path $master -Parent) -Parent) "AGENT-BUS.md"
if (Test-Path $agentbus) { Copy-Item $agentbus (Join-Path $master "AGENT-BUS.md") -Force }

$links = @(
    (Join-Path $env:USERPROFILE ".cursor\skills\cluster-seguridad"),
    (Join-Path $env:USERPROFILE ".claude\skills\cluster-seguridad"),
    (Join-Path $env:USERPROFILE ".claude-trabajo\skills\cluster-seguridad"),
    (Join-Path $env:USERPROFILE ".agents\skills\cluster-seguridad"),
    (Join-Path $env:USERPROFILE ".gemini\config\skills\cluster-seguridad")
)

foreach ($l in $links) {
    $parent = Split-Path $l -Parent
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Path $parent | Out-Null }
    if (Test-Path $l) { Remove-Item $l -Recurse -Force }
    cmd /c mklink /J "$l" "$master" | Out-Null
    $item = Get-Item $l -Force
    "{0} -> {1}" -f $l, $item.Target[0]
}

Write-Output "Cluster Seguridad sincronizado. Origen unico: $master"
