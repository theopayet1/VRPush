# Mode chaîne : affichage console, journal et installation sur un casque.

function Ecrire([string]$texte, [string]$couleur = "Gray") {
    Write-Host ("[{0:HH:mm:ss}] {1}" -f (Get-Date), $texte) -ForegroundColor $couleur
}

function Noter([string]$serie, [string]$modele, [string]$resultat) {
    if (-not (Test-Path $JOURNAL)) { $ENTETE_JOURNAL | Out-File $JOURNAL -Encoding UTF8 }
    ("{0:yyyy-MM-dd HH:mm};{1};{2};{3};{4}" -f (Get-Date), $serie, $modele, $SCENARIO_INTEGRE, $resultat) |
        Out-File $JOURNAL -Encoding UTF8 -Append
}

function Deployer([string]$serie) {
    $modele = Adb-Texte -s $serie shell getprop ro.product.model
    Ecrire "Casque $serie ($modele) : installation en cours, 1 à 2 minutes..." Cyan

    foreach ($vieux in $ANCIENNES_APPLIS) {
        if ((Adb-Texte -s $serie shell pm path $vieux) -match "package:") {
            Adb-Texte -s $serie uninstall $vieux | Out-Null
            Ecrire "  ancienne appli retirée : $vieux"
        }
    }

    $sortie = Adb-Texte -s $serie install -r $APK
    if ($sortie -match "INSTALL_FAILED_UPDATE_INCOMPATIBLE|INSTALL_FAILED_VERSION_DOWNGRADE") {
        # Une version signée sur un autre PC est déjà là : on la remplace.
        Ecrire "  version précédente incompatible : remplacement" Yellow
        Adb-Texte -s $serie uninstall $PAQUET | Out-Null
        $sortie = Adb-Texte -s $serie install $APK
    }
    if ($sortie -notmatch "(?m)^Success") {
        Ecrire "ÉCHEC de l'installation sur $serie (débranchez et rebranchez pour réessayer) :" Red
        Write-Host $sortie -ForegroundColor Red
        Noter $serie $modele "ECHEC installation"
        return $false
    }

    # Départ propre : progression effacée, le premier visiteur arrive à l'accueil, et un
    # scénario injecté auparavant est retiré (retour à l'écran d'accueil).
    Adb-Texte -s $serie shell am force-stop $PAQUET | Out-Null
    Adb-Texte -s $serie shell pm clear $PAQUET | Out-Null
    Adb-Texte -s $serie shell "rm -rf $DOSSIER_CASQUE/scenario $DOSSIER_CASQUE/scenario.tmp" | Out-Null

    $resultat = "OK"
    if (-not $SansLancer) {
        Adb-Texte -s $serie logcat -c | Out-Null
        Adb-Texte -s $serie shell am start -n $ACTIVITE | Out-Null
        $charge = $false
        for ($i = 0; $i -lt 20 -and -not $charge; $i++) {
            Start-Sleep -Milliseconds 750
            # « Scénario chargé » (sans les accents : l'encodage de la console varie).
            $charge = (Adb-Texte -s $serie logcat -d -s "$($TAG_LOG):*") -match "nario charg"
        }
        if (-not $charge) {
            $resultat = "OK, demarrage non confirme"
            Ecrire "  installé, mais le démarrage de l'appli n'a pas été confirmé : vérifiez dans le casque." Yellow
        }
    }

    Noter $serie $modele $resultat
    Ecrire "PRÊT : casque $serie. Vous pouvez le débrancher et brancher le suivant." Green
    try { [Console]::Beep(880, 150); [Console]::Beep(1320, 250) } catch {}
    return $true
}
