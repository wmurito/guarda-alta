# Valida o projeto no Windows: importa, roda os testes e abre a cena principal sem janela.
# Uso: tools\validate.ps1   (ou $env:GODOT="C:\caminho\Godot_v4.4.1-stable_win64_console.exe"; tools\validate.ps1)
$ErrorActionPreference = "Continue"
Set-Location (Join-Path $PSScriptRoot "..")
$godot = if ($env:GODOT) { $env:GODOT } else { "godot" }
$falhou = $false
$padrao = "SCRIPT ERROR|Parse Error|ERROR:"

Write-Host "== Importando o projeto =="
$import = & $godot --headless --path . --import 2>&1 | Out-String
if ($import -match $padrao) { Write-Host $import; $falhou = $true }

Write-Host "== Rodando testes =="
$testes = & $godot --headless --path . --script res://tests/run_tests.gd 2>&1 | Out-String
Write-Host $testes
if ($LASTEXITCODE -ne 0 -or $testes -match "SCRIPT ERROR|Parse Error") { $falhou = $true }

Write-Host "== Abrindo a cena principal (smoke test) =="
$smoke = & $godot --headless --path . --quit-after 180 2>&1 | Out-String
if ($smoke -match $padrao) { Write-Host $smoke; $falhou = $true }

if ($falhou) { Write-Host "VALIDAÇÃO FALHOU"; exit 1 }
Write-Host "VALIDAÇÃO OK"
