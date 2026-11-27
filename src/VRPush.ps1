# VRPush : installe le lecteur VR dans des casques HTC Vive Focus Plus branchés en USB et y
# injecte un scénario SpeedernetSphere (dossier d'export ou .zip).
#
# Lancement normal : VRPush.bat. Options :
#   -Scenario <chemin>   pré-sélectionne un export
#   -Analyser <chemin>   affiche l'analyse d'un export, sans fenêtre
#   -Capture <png>       enregistre une image de la fenêtre puis la ferme (contrôle visuel)

param([string]$Scenario = "", [string]$Capture = "", [string]$Analyser = "")

$ErrorActionPreference = "Continue"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing, System.Web.Extensions, System.IO.Compression.FileSystem
[System.Windows.Forms.Application]::EnableVisualStyles()
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch {}

. (Join-Path $PSScriptRoot "Config.ps1")
. (Join-Path $PSScriptRoot "export\Lecture.ps1")
. (Join-Path $PSScriptRoot "export\Analyse.ps1")
. (Join-Path $PSScriptRoot "adb\Casques.ps1")
. (Join-Path $PSScriptRoot "injection\Travail.ps1")

if ($Analyser) {
    $chrono = [Diagnostics.Stopwatch]::StartNew()
    $r = Analyser-Scenario $Analyser
    $r | Select-Object Titre, DataDir, Scenes, @{ n = "Images"; e = { $_.Fichiers.Count } }, @{ n = "Mo"; e = { [math]::Round($_.Taille / 1MB, 1) } } | Format-List | Out-String | Write-Host
    $r.Avertissements | ForEach-Object { Write-Host "  ! $_" }
    Write-Host "Analyse en $([math]::Round($chrono.Elapsed.TotalSeconds, 1)) s"
    exit 0
}

. (Join-Path $PSScriptRoot "interface\Fenetre.ps1")
