<#
.SYNOPSIS
    Arranca el entorno de desarrollo de Continental Score fuera de VS Code.

.DESCRIPTION
    1. Comprueba flutter, dart, java (21 o superior) y firebase.
    2. Ejecuta flutter pub get.
    3. Abre build_runner watch en una ventana aparte.
    4. Abre los emuladores de Firebase (Auth y Firestore) en otra ventana.
    5. Mientras arrancan, elige un emulador de Android (o lanza uno).
    6. Espera a que respondan los emuladores de Firebase y ejecuta la app contra ellos.
    Los PID de las ventanas quedan en .dart_tool/start-continental.json; scripts/stop.ps1 las cierra.

.PARAMETER Device
    Id del dispositivo para flutter run. Si se indica, no se pregunta.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File scripts/start.ps1 -Device emulator-5554
#>
[CmdletBinding()]
param(
    [string]$Device
)

# La salida de flutter va en UTF-8 (usa el carácter •).
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$root = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $root

$stateFile = Join-Path $root '.dart_tool/start-continental.json'
$authPort = 9099
$firestorePort = 8080
$minJavaMajor = 21

function Write-Step([string]$Message) {
    Write-Host ''
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Stop-WithError([string]$Message) {
    Write-Host $Message -ForegroundColor Red
    exit 1
}

function Get-JavaMajorVersion {
    $line = (& cmd /c 'java -version 2>&1' | Select-Object -First 1)
    if ([string]$line -match '"(\d+)(?:\.(\d+))?') {
        $major = [int]$Matches[1]
        # Formato antiguo: "1.8.0_x" significa Java 8.
        if ($major -eq 1 -and $Matches[2]) { $major = [int]$Matches[2] }
        return $major
    }
    return 0
}

function Test-Port([int]$Port) {
    [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners().Port -contains $Port
}

function Start-Window([string]$Title, [string]$Command) {
    Start-Process -FilePath 'powershell' -WorkingDirectory $root -PassThru -ArgumentList @(
        '-NoExit', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command',
        "`$Host.UI.RawUI.WindowTitle = '$Title'; $Command"
    )
}

function Test-EmulatorsAlive([int]$WindowId) {
    # La ventana sigue abierta (-NoExit) aunque firebase falle: se mira si su proceso sigue vivo.
    [bool](Get-CimInstance Win32_Process -Filter "ParentProcessId = $WindowId AND (Name = 'node.exe' OR Name = 'cmd.exe')")
}

function Get-AndroidEmulatorDevices {
    $output = (& flutter devices --machine) -join "`n"
    $start = $output.IndexOf('[')
    if ($start -lt 0) { return }
    $devices = $output.Substring($start) | ConvertFrom-Json
    # Solo emuladores de Android: son los que llegan a los emuladores de Firebase en 10.0.2.2.
    $devices | Where-Object { $_.emulator -and ([string]$_.targetPlatform).StartsWith('android') }
}

function Get-AndroidAvds {
    foreach ($line in (& flutter emulators)) {
        $parts = @([string]$line -split '\s+•\s+' | ForEach-Object { $_.Trim() })
        if ($parts.Count -ge 4 -and $parts[0] -ne 'Id' -and $parts[-1] -eq 'android') {
            [pscustomobject]@{ Id = $parts[0]; Name = $parts[1] }
        }
    }
}

function Read-Choice([string]$Prompt, [string[]]$Options) {
    for ($i = 0; $i -lt $Options.Count; $i++) { Write-Host "  $($i + 1). $($Options[$i])" }
    while ($true) {
        $answer = Read-Host "$Prompt [1-$($Options.Count), Enter = 1]"
        if (-not $answer) { return 0 }
        $number = 0
        if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $Options.Count) { return $number - 1 }
        Write-Host 'Opción no válida.' -ForegroundColor Yellow
    }
}

# 1. Herramientas
Write-Step 'Comprobando herramientas'
$missing = @('flutter', 'dart', 'java', 'firebase' | Where-Object { -not (Get-Command $_ -ErrorAction SilentlyContinue) })
if ($missing.Count -gt 0) {
    Stop-WithError "Faltan herramientas en el PATH: $($missing -join ', '). Instálalas y vuelve a ejecutar el script."
}
$javaMajor = Get-JavaMajorVersion
if ($javaMajor -lt $minJavaMajor) {
    Stop-WithError "Los emuladores de Firebase necesitan Java $minJavaMajor o superior y el 'java' del PATH es la versión $javaMajor."
}
if (Test-Path -LiteralPath $stateFile) {
    $previous = Get-Content -Raw -LiteralPath $stateFile | ConvertFrom-Json
    if (Get-Process -Id $previous.buildRunnerPid, $previous.emulatorsPid -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -eq 'powershell' }) {
        Stop-WithError 'Ya hay un entorno arrancado. Ciérralo antes con scripts/stop.ps1.'
    }
    # Quedó de una sesión anterior (ventanas cerradas a mano o reinicio).
    Remove-Item -LiteralPath $stateFile
}

# 2. Dependencias
Write-Step 'flutter pub get'
& flutter pub get
if ($LASTEXITCODE -ne 0) { Stop-WithError 'flutter pub get ha fallado.' }

# 3 y 4. build_runner y emuladores en ventanas aparte
Write-Step 'Abriendo build_runner watch y los emuladores de Firebase'
New-Item -ItemType Directory -Force -Path (Join-Path $root '.emulator-data') | Out-Null
$buildRunner = Start-Window 'Continental: build_runner' 'dart run build_runner watch --delete-conflicting-outputs'
$emulators = Start-Window 'Continental: emuladores' 'firebase emulators:start --only auth,firestore --import .emulator-data --export-on-exit'
$emulatorsLaunchedAt = Get-Date

# Se guardan ya, para que stop.ps1 pueda cerrarlas aunque algo falle después.
[pscustomobject]@{ buildRunnerPid = $buildRunner.Id; emulatorsPid = $emulators.Id } |
    ConvertTo-Json | Set-Content -LiteralPath $stateFile -Encoding UTF8

# 5. Dispositivo, mientras arrancan los emuladores de Firebase
if (-not $Device) {
    Write-Step 'Buscando un emulador de Android'
    $devices = @(Get-AndroidEmulatorDevices)

    if ($devices.Count -eq 0) {
        $avds = @(Get-AndroidAvds)
        if ($avds.Count -eq 0) {
            Stop-WithError 'No hay emuladores de Android. Crea uno en Android Studio (Device Manager), vuelve a intentarlo y, mientras, cierra lo abierto con scripts/stop.ps1.'
        }
        Write-Host 'No hay ningún emulador de Android en marcha. Disponibles:'
        $avd = $avds[(Read-Choice 'Cuál lanzo' @($avds | ForEach-Object { "$($_.Name) ($($_.Id))" }))]

        Write-Host "Lanzando $($avd.Id)..."
        & flutter emulators --launch $avd.Id
        $deadline = (Get-Date).AddMinutes(4)
        do {
            Start-Sleep -Seconds 5
            $devices = @(Get-AndroidEmulatorDevices)
            if ((Get-Date) -gt $deadline) { Stop-WithError 'El emulador no ha aparecido tras 4 minutos.' }
        } while ($devices.Count -eq 0)
    }

    if ($devices.Count -eq 1) {
        $Device = $devices[0].id
    } else {
        Write-Host 'Hay varios emuladores de Android en marcha:'
        $Device = $devices[(Read-Choice 'Cuál uso' @($devices | ForEach-Object { "$($_.name) ($($_.id))" }))].id
    }
}

# 6. Esperar a los emuladores de Firebase y lanzar la app
Write-Step "Esperando a Auth ($authPort) y Firestore ($firestorePort)"
$deadline = (Get-Date).AddMinutes(3)
while (-not ((Test-Port $authPort) -and (Test-Port $firestorePort))) {
    $graceOver = (Get-Date) -gt $emulatorsLaunchedAt.AddSeconds(15)
    if ($graceOver -and -not (Test-EmulatorsAlive $emulators.Id)) {
        Stop-WithError 'Los emuladores de Firebase se han detenido. Revisa su ventana y ejecuta scripts/stop.ps1.'
    }
    if ((Get-Date) -gt $deadline) { Stop-WithError 'Los emuladores no responden tras 3 minutos. Revisa su ventana y ejecuta scripts/stop.ps1.' }
    Start-Sleep -Seconds 2
}
Write-Host 'Emuladores listos.' -ForegroundColor Green

Write-Step "flutter run en $Device (emuladores de Firebase)"
Write-Host 'Al terminar, cierra build_runner y los emuladores con scripts/stop.ps1.' -ForegroundColor Yellow
& flutter run -d $Device --dart-define=USE_FIREBASE_EMULATOR=true
