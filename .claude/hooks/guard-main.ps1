# Hook PreToolUse (Bash|PowerShell): bloquea `git commit` en main y `git push` hacia main.
# Sale con código 2 para bloquear; Claude recibe el mensaje de stderr.

[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$protectedBranch = 'main'

function Exit-Blocked([string]$Reason) {
    [Console]::Error.WriteLine("Bloqueado por guard-main: $Reason Trabaja en una rama feature/<nombre> o fix/<nombre> creada desde main y abre una PR (CLAUDE.md, 'CRÍTICO: git').")
    exit 2
}

function Get-CurrentBranch([string[]]$Candidates) {
    foreach ($dir in $Candidates) {
        if (-not $dir) { continue }
        $branch = & git -C $dir rev-parse --abbrev-ref HEAD 2>$null
        if ($LASTEXITCODE -eq 0 -and $branch) { return ([string]$branch).Trim() }
    }
    return ''
}

try {
    $data = [Console]::In.ReadToEnd() | ConvertFrom-Json
} catch {
    exit 0
}

$command = [string]$data.tool_input.command
if ([string]::IsNullOrWhiteSpace($command)) { exit 0 }

# `git` (también entre comillas), con opciones globales (`-C <ruta>`, `-c <clave=valor>`, `--no-pager`…), y el subcomando.
$gitPrefix = '(?:^|[\s;&|("''])git(?:\s+(?:-[cC]\s+\S+|--[\w-]+(?:=\S+)?))*\s+'
$isCommit = $command -match ($gitPrefix + 'commit\b')
$pushMatch = [regex]::Match($command, $gitPrefix + 'push\b(?<args>[^;&|\r\n]*)')
if (-not $isCommit -and -not $pushMatch.Success) { exit 0 }

$branch = Get-CurrentBranch @([string]$data.cwd, $env:CLAUDE_PROJECT_DIR, (Get-Location).Path)

if ($isCommit -and $branch -eq $protectedBranch) {
    Exit-Blocked "no se hace commit en $protectedBranch."
}

if ($pushMatch.Success) {
    $tokens = @($pushMatch.Groups['args'].Value -split '\s+' | Where-Object { $_ } | ForEach-Object { $_.Trim('"', "'") })
    $options = @($tokens | Where-Object { $_.StartsWith('-') })
    $positional = @($tokens | Where-Object { -not $_.StartsWith('-') })

    # --all y --mirror también empujan main.
    if ($options -contains '--all' -or $options -contains '--mirror') {
        Exit-Blocked "un push con --all o --mirror incluye $protectedBranch."
    }

    # El primer argumento es el remoto; el resto, refspecs.
    $refspecs = @($positional | Select-Object -Skip 1)
    if ($refspecs.Count -eq 0 -and $branch -eq $protectedBranch) {
        Exit-Blocked "no se hace push a $protectedBranch."
    }
    foreach ($refspec in $refspecs) {
        $target = ($refspec.TrimStart('+') -split ':')[-1] -replace '^refs/heads/', ''
        if ($target -eq $protectedBranch -or ($target -eq 'HEAD' -and $branch -eq $protectedBranch)) {
            Exit-Blocked "no se hace push a $protectedBranch."
        }
    }
}

exit 0
