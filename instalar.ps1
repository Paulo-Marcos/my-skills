<#
.SYNOPSIS
  Instala ou atualiza as skills deste repositório nos agentes do PC.

.DESCRIPTION
  Claude Code: pelo marketplace de plugins, o mesmo que a nuvem usa pelo
  claude.ai. Uma estrutura só nos dois lados, e a versão é a do GitHub: edição
  local só vale depois do push e de rodar este script de novo. Junctions
  antigas em ~\.claude\skills que apontam para cá são removidas (só o link; a
  pasta daqui fica), senão cada skill aparece duas vezes.

  Outros agentes (Antigravity, Codex e afins) não leem plugin do Claude: ganham
  uma junction por skill em ~\.agents\skills. Junction é o link de pasta nativo
  do Windows: não exige administrador nem Modo de Desenvolvedor. Uma pasta REAL
  com o mesmo nome no destino (cópia antiga) vai para o backup.

  Idempotente: rodar de novo só aplica o que mudou.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File instalar.ps1
#>
param(
    [string[]]$Destinos = @("$HOME\.agents\skills"),
    [string]$Backup = "$HOME\.claude\skills-backup"
)

$ErrorActionPreference = "Stop"
$Raiz = $PSScriptRoot
$Marketplace = "my-skills"
$Repositorio = "Paulo-Marcos/my-skills"
$Skills = Get-ChildItem -Path $Raiz -Directory |
    Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") }

function Test-LinkPara([string]$Caminho, [string]$Alvo) {
    $item = Get-Item -LiteralPath $Caminho -Force -ErrorAction SilentlyContinue
    if (-not $item -or -not $item.LinkType) { return $false }
    $atual = [string]($item.Target | Select-Object -First 1)
    return ($atual.TrimEnd('\', '/') -replace '/', '\') -ieq ($Alvo -replace '/', '\')
}

function Remove-Link([string]$Caminho) {
    # rmdir sem /s desfaz só o link; Remove-Item numa junction pode descer
    # até a pasta de verdade no PowerShell 5.1.
    cmd /c rmdir "$Caminho"
    if ($LASTEXITCODE -ne 0) { throw "Não consegui remover o link $Caminho" }
}

function Move-ParaBackup([string]$Caminho) {
    $pasta = Join-Path $Backup (Get-Date -Format "yyyy-MM-dd")
    New-Item -ItemType Directory -Force -Path $pasta | Out-Null
    $destino = Join-Path $pasta (Split-Path $Caminho -Leaf)
    if (Test-Path -LiteralPath $destino) { throw "Backup já existe: $destino. Resolva à mão." }
    Move-Item -LiteralPath $Caminho -Destination $destino
    Write-Host "  cópia antiga movida para $destino"
}

function Invoke-Claude([string[]]$Argumentos) {
    # No PowerShell 5.1, linha no stderr de um exe com "Stop" vira erro fatal,
    # e o claude escreve aviso de hook no stderr mesmo dando certo: quem
    # decide é o código de saída.
    $anterior = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try { $saida = & claude @Argumentos 2>&1 | ForEach-Object { "$_" } | Out-String }
    finally { $ErrorActionPreference = $anterior }
    if ($LASTEXITCODE -ne 0) { throw "claude $($Argumentos -join ' ') falhou:`n$saida" }
    return $saida
}

Write-Host "== Claude Code (marketplace $Marketplace)"
$claudeSkills = "$HOME\.claude\skills"
foreach ($skill in $Skills) {
    $link = Join-Path $claudeSkills $skill.Name
    if (Test-LinkPara $link $skill.FullName) {
        Remove-Link $link
        Write-Host "  - junction antiga $($skill.Name)"
    }
}
if ((Invoke-Claude @("plugin", "marketplace", "list")) -notmatch "(?m)^\s*.\s*$Marketplace\b") {
    Invoke-Claude @("plugin", "marketplace", "add", $Repositorio) | Out-Null
}
Invoke-Claude @("plugin", "marketplace", "update", $Marketplace) | Out-Null
foreach ($skill in $Skills) {
    $plugin = "$($skill.Name)@$Marketplace"
    Invoke-Claude @("plugin", "install", $plugin, "-y") | Out-Null
    $saida = Invoke-Claude @("plugin", "update", $plugin)
    if ($saida -notmatch "already at the latest") { Write-Host "  ~ $($skill.Name) atualizada" }
}

foreach ($destino in $Destinos) {
    New-Item -ItemType Directory -Force -Path $destino | Out-Null
    Write-Host "== $destino"
    foreach ($skill in $Skills) {
        $link = Join-Path $destino $skill.Name
        if (Test-LinkPara $link $skill.FullName) { continue }
        $existente = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
        if ($existente) {
            if ($existente.LinkType) { Remove-Link $link }
            else { Move-ParaBackup $link }
        }
        New-Item -ItemType Junction -Path $link -Target $skill.FullName | Out-Null
        Write-Host "  + $($skill.Name)"
    }
}
Write-Host "Pronto. Reinicie o agente para ele recarregar as skills."
