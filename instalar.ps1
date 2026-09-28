<#
.SYNOPSIS
  Liga cada skill deste repositório às pastas de skills dos agentes.

.DESCRIPTION
  Uma skill é editada num lugar só (este repositório, versionado no git) e
  aparece para todos os agentes: cada pasta de destino ganha uma junction por
  skill apontando para cá. Junction é o link de pasta nativo do Windows: ao
  contrário do symlink, não exige administrador nem Modo de Desenvolvedor.
  Idempotente: rodar de novo não muda nada.

  Uma pasta REAL com o mesmo nome no destino (uma cópia antiga da skill) não é
  apagada: é movida para o backup e trocada pelo link.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File instalar.ps1
  powershell -ExecutionPolicy Bypass -File instalar.ps1 -Destinos "$HOME\.claude\skills"
#>
param(
    [string[]]$Destinos = @("$HOME\.claude\skills", "$HOME\.agents\skills"),
    [string]$Backup = "$HOME\.claude\skills-backup"
)

$ErrorActionPreference = "Stop"
$Raiz = $PSScriptRoot
$Skills = Get-ChildItem -Path $Raiz -Directory |
    Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") }

function Test-LinkPara([string]$Caminho, [string]$Alvo) {
    $item = Get-Item -LiteralPath $Caminho -Force -ErrorAction SilentlyContinue
    if (-not $item -or -not $item.LinkType) { return $false }
    $atual = [string]($item.Target | Select-Object -First 1)
    return ($atual.TrimEnd('\', '/') -replace '/', '\') -ieq ($Alvo -replace '/', '\')
}

function Mover-ParaBackup([string]$Caminho) {
    $pasta = Join-Path $Backup (Get-Date -Format "yyyy-MM-dd")
    New-Item -ItemType Directory -Force -Path $pasta | Out-Null
    $destino = Join-Path $pasta (Split-Path $Caminho -Leaf)
    if (Test-Path -LiteralPath $destino) { throw "Backup já existe: $destino. Resolva à mão." }
    Move-Item -LiteralPath $Caminho -Destination $destino
    Write-Host "  cópia antiga movida para $destino"
}

foreach ($destino in $Destinos) {
    New-Item -ItemType Directory -Force -Path $destino | Out-Null
    Write-Host "== $destino"
    foreach ($skill in $Skills) {
        $link = Join-Path $destino $skill.Name
        if (Test-LinkPara $link $skill.FullName) { continue }
        $existente = Get-Item -LiteralPath $link -Force -ErrorAction SilentlyContinue
        if ($existente) {
            if ($existente.LinkType) { Remove-Item -LiteralPath $link -Force }
            else { Mover-ParaBackup $link }
        }
        New-Item -ItemType Junction -Path $link -Target $skill.FullName | Out-Null
        Write-Host "  + $($skill.Name)"
    }
}
Write-Host "Pronto. Reinicie o agente para ele recarregar as skills."
