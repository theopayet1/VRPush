# Lancement et suivi d'une injection (runspace), minuteur, ouverture et fermeture de la fenêtre.

function Fin-Travail {
    try { $script:tache.Ps.EndInvoke($script:tache.Handle) } catch { Ecrire "Erreur interne : $_" }
    foreach ($e in $script:tache.Ps.Streams.Error) { Ecrire "Erreur interne : $e" }
    $script:tache.Ps.Dispose()
    $script:tache.Rs.Close()
    $s = $script:tache.Sync
    foreach ($serie in $script:tache.Series) { $cacheCasques.Remove($serie) }
    $script:tache = $null
    $script:occupe = $false
    foreach ($c in @($btnInjecter, $btnDossier, $btnZip, $radIntegre, $radExport, $liste, $chkEffacer, $chkOuvrir)) { $c.Enabled = $true }
    $btnInjecter.Text = "Injecter dans les casques cochés"
    if ($s.Echecs -eq 0) {
        Ecrire "Terminé : $($s.Reussis) casque(s) prêt(s)."
        try { [Console]::Beep(880, 150); [Console]::Beep(1320, 250) } catch {}
    } else {
        Ecrire "Terminé : $($s.Reussis) réussi(s), $($s.Echecs) en échec (voir ci-dessus)."
        [void][Windows.Forms.MessageBox]::Show("$($s.Echecs) casque(s) en échec. Le détail est dans le journal de la fenêtre.", "VRPush", "OK", "Warning")
    }
    Actualiser-Casques
}

$btnInjecter.Add_Click({
    $series = @($liste.CheckedItems | Where-Object { $_.SubItems[2].Text -eq "Prêt" } | ForEach-Object { $_.Text })
    if ($series.Count -eq 0) {
        [void][Windows.Forms.MessageBox]::Show("Cochez au moins un casque à l'état « Prêt ».", "VRPush", "OK", "Information")
        return
    }
    if ($radExport.Checked -and -not $script:analyse) {
        [void][Windows.Forms.MessageBox]::Show("Choisissez d'abord l'export Sphere à injecter.", "VRPush", "OK", "Information")
        return
    }
    $a = $script:analyse
    $p = [pscustomobject]@{
        Adb = $ADB; Apk = $APK; TailleApk = (Get-Item $APK).Length; Paquet = $PAQUET; DossierCasque = $DOSSIER_CASQUE
        Activite = $ACTIVITE; TagLog = $TAG_LOG; Anciennes = $ANCIENNES_APPLIS
        Journal = $JOURNAL; EnteteJournal = $ENTETE_JOURNAL; ScenarioIntegre = $SCENARIO_INTEGRE
        Temp = $TEMP_INJ; Series = $series
        Mode = $(if ($radExport.Checked) { "export" } else { "integre" })
        Effacer = $chkEffacer.Checked; Ouvrir = $chkOuvrir.Checked
        Titre = $(if ($a) { $a.Titre } else { "" }); Sphere = $(if ($a) { $a.Sphere } else { "" })
        DataDir = $(if ($a) { $a.DataDir } else { "" }); Fichiers = $(if ($a) { $a.Fichiers } else { @() })
        Taille = $(if ($a) { $a.Taille } else { 0 })
    }
    $sync = [hashtable]::Synchronized(@{ Log = New-Object 'System.Collections.Concurrent.ConcurrentQueue[string]'; Progress = 0; Reussis = 0; Echecs = 0 })
    $rs = [runspacefactory]::CreateRunspace()
    $rs.Open()
    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    [void]$ps.AddScript($travail.ToString()).AddArgument($sync).AddArgument($p)
    $script:tache = @{ Ps = $ps; Rs = $rs; Sync = $sync; Series = $series; Handle = $ps.BeginInvoke() }
    $script:occupe = $true
    foreach ($c in @($btnInjecter, $btnDossier, $btnZip, $radIntegre, $radExport, $liste, $chkEffacer, $chkOuvrir)) { $c.Enabled = $false }
    $btnInjecter.Text = "Injection en cours… ne débranchez pas les casques"
    $barre.Value = 0
    Ecrire "Début : $($series.Count) casque(s)."
})

$minuteur = New-Object Windows.Forms.Timer
$minuteur.Interval = 300
$script:prochainScan = [DateTime]::MinValue
$minuteur.Add_Tick({
    if ($script:tache) {
        $s = $script:tache.Sync
        $ligne = $null
        while ($s.Log.TryDequeue([ref]$ligne)) { $txtLog.AppendText($ligne + "`r`n") }
        $barre.Value = [math]::Min(100, [math]::Max(0, [int]$s.Progress))
        if ($script:tache.Handle.IsCompleted) {
            while ($s.Log.TryDequeue([ref]$ligne)) { $txtLog.AppendText($ligne + "`r`n") }
            Fin-Travail
        }
    } elseif ([DateTime]::Now -ge $script:prochainScan) {
        $script:prochainScan = [DateTime]::Now.AddSeconds(2)
        Actualiser-Casques
    }
})

$form.Add_Shown({
    if (-not (Test-Path $ADB)) { Ecrire "Outil adb introuvable : $ADB" }
    if (-not (Test-Path $APK)) { Ecrire "Appli introuvable : $APK" }
    & $ADB start-server *> $null
    Ecrire "Prêt. Branchez un casque allumé en USB."
    if ($Scenario) { Choisir-Scenario $Scenario }
    Actualiser-Casques
    if ($Capture) {
        $form.Refresh()
        $bmp = New-Object Drawing.Bitmap($form.Width, $form.Height)
        $form.DrawToBitmap($bmp, (New-Object Drawing.Rectangle(0, 0, $form.Width, $form.Height)))
        $bmp.Save($Capture, [Drawing.Imaging.ImageFormat]::Png)
        $form.Close()
    } else {
        $minuteur.Start()
    }
})
$form.Add_FormClosing({
    if ($script:occupe) {
        $r = [Windows.Forms.MessageBox]::Show("Une injection est en cours. Fermer quand même ?", "VRPush", "YesNo", "Warning")
        if ($r -ne "Yes") { $_.Cancel = $true }
    }
})
