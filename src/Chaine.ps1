# VRPush, mode chaîne : installe le lecteur VR (écran d'accueil, sans scénario) sur chaque
# casque branché en USB, l'un après l'autre, sans fenêtre. Se lance par « VRPush - chaine.bat ».
#
# Options : -SansLancer   n'ouvre pas l'appli après l'installation
#           -UneFois      un seul passage (test), sans attendre d'autres casques

param([switch]$SansLancer, [switch]$UneFois)

$ErrorActionPreference = "Continue"
. (Join-Path $PSScriptRoot "Config.ps1")
. (Join-Path $PSScriptRoot "adb\Casques.ps1")
. (Join-Path $PSScriptRoot "chaine\Deploiement.ps1")

if (-not (Test-Path $ADB)) { Ecrire "Outil adb introuvable : $ADB" Red; exit 1 }
if (-not (Test-Path $APK)) { Ecrire "Lecteur VR introuvable : $APK (voir le README, « Installation »)" Red; exit 1 }

Adb-Texte start-server | Out-Null
Ecrire "VRPush, mode chaîne : lecteur VR ($([math]::Round((Get-Item $APK).Length / 1MB)) Mo)." White
Ecrire "Branchez un casque allumé en USB. Fermez cette fenêtre pour arrêter." White

$faits = @{}      # casques déjà traités tant qu'ils restent branchés
$prevenus = @{}   # casques à qui on a déjà demandé d'autoriser le débogage
$attenteAffichee = $false

while ($true) {
    $vus = @{}
    $lignes = (Adb-Texte devices) -split "`n" | Select-Object -Skip 1 | Where-Object { $_ -match "\t" }
    foreach ($ligne in $lignes) {
        $serie, $etat = $ligne.Trim() -split "\s+"
        if ($serie -like "emulator-*") { continue }
        $vus[$serie] = $true
        switch ($etat) {
            "device" {
                if (-not $faits.ContainsKey($serie)) {
                    $faits[$serie] = Deployer $serie
                    $attenteAffichee = $false
                }
            }
            "unauthorized" {
                if (-not $prevenus.ContainsKey($serie)) {
                    $prevenus[$serie] = $true
                    Ecrire "Casque $serie pas encore autorisé : mettez-le sur la tête, cochez « Toujours autoriser » puis OK sur « Autoriser le débogage USB ? »." Yellow
                }
            }
        }
    }
    foreach ($s in @($faits.Keys)) {
        if (-not $vus.ContainsKey($s)) { $faits.Remove($s); Ecrire "Casque $s débranché." }
    }
    foreach ($s in @($prevenus.Keys)) {
        if (-not $vus.ContainsKey($s)) { $prevenus.Remove($s) }
    }
    if ($vus.Count -eq 0 -and -not $attenteAffichee) {
        Ecrire "En attente d'un casque..." DarkGray
        $attenteAffichee = $true
    }
    if ($UneFois) { break }
    Start-Sleep -Seconds 2
}
