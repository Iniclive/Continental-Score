# Hook PostToolUse (Edit|Write): formatea con `dart format` el archivo .dart recién editado.
# Nunca bloquea: si algo falla o `dart` no está disponible, sale sin error.

[Console]::InputEncoding = [System.Text.Encoding]::UTF8

try {
    $data = [Console]::In.ReadToEnd() | ConvertFrom-Json
    $path = [string]$data.tool_input.file_path
    $dart = Get-Command dart -ErrorAction SilentlyContinue

    if ($path -like '*.dart' -and $dart -and (Test-Path -LiteralPath $path)) {
        # dart.exe directo: el envoltorio dart.bat de Flutter tarda unos 0,6 s más en cada llamada.
        $sdkDart = Join-Path (Split-Path -Parent $dart.Source) 'cache\dart-sdk\bin\dart.exe'
        $exe = if (Test-Path -LiteralPath $sdkDart) { $sdkDart } else { $dart.Source }
        & $exe format $path *> $null
    }
} catch {
    # Un fallo al formatear no debe interrumpir la edición.
}

exit 0
