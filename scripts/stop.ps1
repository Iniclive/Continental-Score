<#
.SYNOPSIS
    Cierra build_runner watch y los emuladores de Firebase del entorno de desarrollo.

.DESCRIPTION
    Exporta los datos de los emuladores a .emulator-data, cierra las ventanas que abrió
    scripts/start.ps1 (PID en .dart_tool/start-continental.json) y borra ese archivo.
    También cierra build_runner watch y los emuladores lanzados desde las tareas de VS Code.
#>
[CmdletBinding()]
param()

$root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $root

$stateFile = Join-Path $root '.dart_tool/start-continental.json'
$firestorePort = 8080

function Test-Port([int]$Port) {
    [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners().Port -contains $Port
}

# Procesos a cerrar (PID → descripción).
$targets = @{}

# Ventanas de start.ps1. Solo si siguen siendo PowerShell, por si el PID lo usa ya otro proceso.
if (Test-Path -LiteralPath $stateFile) {
    $state = Get-Content -Raw -LiteralPath $stateFile | ConvertFrom-Json
    Remove-Item -LiteralPath $stateFile
    foreach ($window in @(@($state.buildRunnerPid, 'ventana de build_runner'), @($state.emulatorsPid, 'ventana de los emuladores'))) {
        $process = Get-Process -Id $window[0] -ErrorAction SilentlyContinue
        if ($process -and $process.ProcessName -eq 'powershell') { $targets[$process.Id] = $window[1] }
    }
}

# Servicios lanzados desde las tareas de VS Code, que no dejan archivo de PID.
$services = @{ 'emulators:start' = 'emuladores'; 'build_runner watch' = 'build_runner' }
foreach ($process in (Get-CimInstance Win32_Process -Filter "Name = 'node.exe' OR Name = 'dart.exe'")) {
    foreach ($token in $services.Keys) {
        if ($process.CommandLine -like "*$token*") { $targets[[int]$process.ProcessId] = $services[$token] }
    }
}

if ($targets.Count -eq 0) {
    Write-Host 'No hay nada del entorno en marcha.'
    exit 0
}

# 1. Exportar antes de cerrar: matar el proceso en Windows no dispara --export-on-exit.
if (Test-Port $firestorePort) {
    Write-Host 'Exportando los datos de los emuladores a .emulator-data...' -ForegroundColor Cyan
    & firebase emulators:export .emulator-data --force
    if ($LASTEXITCODE -ne 0) { Write-Host 'No se han podido exportar los datos; se cierran igualmente.' -ForegroundColor Yellow }
}

# 2. Cerrar cada árbol de procesos (la ventana y lo que cuelga de ella: node, java, dart).
foreach ($processId in $targets.Keys) {
    if (Get-Process -Id $processId -ErrorAction SilentlyContinue) {
        & taskkill /PID $processId /T /F | Out-Null
        Write-Host "Cerrado: $($targets[$processId]) (PID $processId)"
    }
}
Write-Host 'Entorno cerrado.' -ForegroundColor Green
