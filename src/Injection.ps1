# Injection dans les casques : tourne en arrière-plan (runspace) pour que la fenêtre reste
# fluide. Reçoit tous ses réglages dans $p et rend compte par la file $sync.Log.

$travail = {
    param($sync, $p)
    $adb = $p.Adb
    function Log([string]$t) { $sync.Log.Enqueue(("[{0:HH:mm:ss}] {1}" -f (Get-Date), $t)) }
    function A { $s = & $adb @args 2>&1; (($s | ForEach-Object { "$_" }) -join "`n").Trim() }

    # Dossier à envoyer : uniquement ce que l'appli lit, plus une fiche d'identité.
    $envoi = $null
    if ($p.Mode -eq "export") {
        $envoi = Join-Path $p.Temp "envoi"
        if (Test-Path $envoi) { Remove-Item $envoi -Recurse -Force }
        New-Item -ItemType Directory -Force $envoi | Out-Null
        Copy-Item $p.Sphere (Join-Path $envoi "simulation.sphere")
        foreach ($f in $p.Fichiers) {
            $dest = Join-Path $envoi $f
            New-Item -ItemType Directory -Force (Split-Path $dest -Parent) | Out-Null
            Copy-Item (Join-Path $p.DataDir $f) $dest
        }
        $info = "$($p.Titre)`n$(Get-Date -Format 'yyyy-MM-dd HH:mm')`n"
        [IO.File]::WriteAllText((Join-Path $envoi "vrpush-info.txt"), $info, (New-Object Text.UTF8Encoding($false)))
    }

    $n = $p.Series.Count
    $i = 0
    foreach ($serie in $p.Series) {
        $base = [int](100 * $i / $n)
        $pas = [int](100 / $n)
        $sync.Progress = $base
        Log "──── Casque $serie ────"
        $ok = $true
        $detail = ""
        try {
            foreach ($vieux in $p.Anciennes) {
                if ((A -s $serie shell pm path $vieux) -match "package:") { A -s $serie uninstall $vieux | Out-Null; Log "Ancienne appli retirée : $vieux" }
            }
            # Appli : installée seulement si absente ou différente de celle du kit.
            $chemin = ((A -s $serie shell pm path $p.Paquet) -replace "package:", "").Trim()
            $tailleCasque = if ($chemin) { (A -s $serie shell stat -c %s $chemin).Trim() } else { "" }
            if ($tailleCasque -ne "$($p.TailleApk)") {
                Log "Installation du lecteur VR (1 minute environ)…"
                $r = A -s $serie install -r $p.Apk
                if ($r -match "INSTALL_FAILED_UPDATE_INCOMPATIBLE|INSTALL_FAILED_VERSION_DOWNGRADE") {
                    Log "Ancienne version signée autrement : remplacement"
                    A -s $serie uninstall $p.Paquet | Out-Null
                    $r = A -s $serie install $p.Apk
                }
                if ($r -notmatch "(?m)^Success") { throw "installation refusée : $r" }
                Log "Appli installée."
            } else {
                Log "Appli déjà à jour."
            }
            $sync.Progress = $base + [int]($pas * 0.4)
            A -s $serie shell am force-stop $p.Paquet | Out-Null
            if ($p.Effacer) { A -s $serie shell pm clear $p.Paquet | Out-Null; Log "Progression effacée : le visiteur repartira de l'accueil." }

            $dossier = $p.DossierCasque
            if ($p.Mode -eq "export") {
                Log "Envoi du scénario « $($p.Titre) » ($([math]::Round($p.Taille / 1MB)) Mo)…"
                A -s $serie shell "rm -rf $dossier/scenario.tmp; mkdir -p $dossier" | Out-Null
                $r = A -s $serie push $envoi "$dossier/scenario.tmp"
                if ($LASTEXITCODE -ne 0 -or $r -match "error|failed") { throw "envoi du scénario impossible : $r" }
                A -s $serie shell "rm -rf $dossier/scenario && mv $dossier/scenario.tmp $dossier/scenario" | Out-Null
                if ((A -s $serie shell ls "$dossier/scenario/simulation.sphere") -notmatch "simulation.sphere") { throw "le scénario n'est pas arrivé dans le casque" }
                Log "Scénario copié dans le casque."
            } else {
                A -s $serie shell "rm -rf $dossier/scenario $dossier/scenario.tmp" | Out-Null
                Log "Scénario retiré : l'appli affichera son écran d'accueil."
            }
            $sync.Progress = $base + [int]($pas * 0.8)

            if ($p.Ouvrir) {
                A -s $serie logcat -c | Out-Null
                A -s $serie shell am start -n $p.Activite | Out-Null
                $log = ""
                for ($k = 0; $k -lt 24 -and $log -notmatch "nario charg|illisible"; $k++) {
                    Start-Sleep -Milliseconds 750
                    $log = A -s $serie logcat -d -s "$($p.TagLog):*"
                }
                if ($log -match "illisible") {
                    $ok = $false; $detail = "scénario illisible par l'appli"
                    Log "L'appli n'a pas pu lire ce scénario : elle affiche son écran d'accueil à la place."
                } elseif ($log -match "nario charg[^\n]*") {
                    $ligne = $Matches[0]
                    if ($p.Mode -eq "export" -and $ligne -match "source=int") {
                        $ok = $false; $detail = "l'appli a ignoré le scénario envoyé"
                        Log "Attention : l'appli a démarré sur son écran d'accueil, pas sur le scénario envoyé."
                    } else { Log "Appli ouverte, scénario chargé." }
                } else {
                    $detail = "démarrage non confirmé"
                    Log "Appli lancée, mais démarrage non confirmé : vérifiez dans le casque."
                }
            }
        } catch {
            $ok = $false; $detail = "$_"
            Log "ÉCHEC : $_"
        }
        $modele = (A -s $serie shell getprop ro.product.model)
        $res = if ($ok) { "OK" } else { "ECHEC $detail" }
        $quoi = if ($p.Mode -eq "export") { $p.Titre } else { $p.ScenarioIntegre }
        if (-not (Test-Path $p.Journal)) { $p.EnteteJournal | Out-File $p.Journal -Encoding UTF8 }
        ("{0:yyyy-MM-dd HH:mm};{1};{2};{3};{4}" -f (Get-Date), $serie, $modele, $quoi, $res) | Out-File $p.Journal -Encoding UTF8 -Append
        if ($ok) { Log "PRÊT : casque $serie. Vous pouvez le débrancher."; $sync.Reussis++ } else { $sync.Echecs++ }
        $i++
    }
    $sync.Progress = 100
}
