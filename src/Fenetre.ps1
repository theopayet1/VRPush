# La fenêtre VRPush (Windows Forms) et son comportement.

$police = New-Object Drawing.Font("Segoe UI", 10)
$gras = New-Object Drawing.Font("Segoe UI", 10, [Drawing.FontStyle]::Bold)
$form = New-Object Windows.Forms.Form
$form.Text = "VRPush – injection de scénarios VR"
$form.Font = $police
$form.ClientSize = New-Object Drawing.Size(900, 700)
$form.StartPosition = "CenterScreen"
$form.MinimumSize = New-Object Drawing.Size(820, 640)
$form.BackColor = [Drawing.Color]::White
$icone = Join-Path $RACINE "ressources\icone.png"
if (Test-Path $icone) {
    $bmpIcone = New-Object Drawing.Bitmap($icone)
    $form.Icon = [Drawing.Icon]::FromHandle($bmpIcone.GetHicon())
}

$cheminLogo = Join-Path $RACINE "ressources\logo.png"
if (Test-Path $cheminLogo) {
    $logo = New-Object Windows.Forms.PictureBox
    $logo.Image = [Drawing.Image]::FromFile($cheminLogo)
    $logo.SizeMode = "Zoom"
    $logo.SetBounds(16, 10, 54, 54)
    $form.Controls.Add($logo)
}
$entete = New-Object Windows.Forms.Label
$entete.Text = "VRPush"
$entete.Font = New-Object Drawing.Font("Segoe UI", 16, [Drawing.FontStyle]::Bold)
$entete.ForeColor = [Drawing.Color]::FromArgb(20, 32, 54)
$entete.SetBounds(78, 10, 500, 32)
$form.Controls.Add($entete)
# Signature discrète, en haut à droite
$signature = New-Object Windows.Forms.Label
$signature.Text = "by Brain Bean Studio"
$signature.Font = New-Object Drawing.Font("Segoe UI", 8)
$signature.ForeColor = [Drawing.Color]::Silver
$signature.TextAlign = "MiddleRight"
$signature.SetBounds(684, 14, 200, 18)
$signature.Anchor = "Top,Right"
$form.Controls.Add($signature)
$sousTitre = New-Object Windows.Forms.Label
$sousTitre.Text = "Branchez un ou plusieurs casques HTC Vive Focus Plus en USB, choisissez le scénario, puis Injecter."
$sousTitre.ForeColor = [Drawing.Color]::DimGray
$sousTitre.SetBounds(80, 42, 800, 22)
$form.Controls.Add($sousTitre)

# 1. Casques
$grpCasques = New-Object Windows.Forms.GroupBox
$grpCasques.Text = "1. Casques branchés"
$grpCasques.Font = $gras
$grpCasques.SetBounds(16, 74, 868, 170)
$grpCasques.Anchor = "Top,Left,Right"
$form.Controls.Add($grpCasques)
$liste = New-Object Windows.Forms.ListView
$liste.View = "Details"
$liste.CheckBoxes = $true
$liste.FullRowSelect = $true
$liste.Font = $police
$liste.SetBounds(12, 24, 844, 134)
$liste.Anchor = "Top,Left,Right"
[void]$liste.Columns.Add("Casque", 150)
[void]$liste.Columns.Add("Modèle", 160)
[void]$liste.Columns.Add("État", 200)
[void]$liste.Columns.Add("Appli", 90)
[void]$liste.Columns.Add("Scénario dans le casque", 235)
$grpCasques.Controls.Add($liste)

# 2. Scénario
$grpScen = New-Object Windows.Forms.GroupBox
$grpScen.Text = "2. Scénario à injecter"
$grpScen.Font = $gras
$grpScen.SetBounds(16, 252, 868, 176)
$grpScen.Anchor = "Top,Left,Right"
$form.Controls.Add($grpScen)
$radIntegre = New-Object Windows.Forms.RadioButton
$radIntegre.Text = "Aucun scénario (écran d'accueil de l'appli)"
$radIntegre.Font = $police
$radIntegre.SetBounds(14, 26, 600, 24)
$radIntegre.Checked = $true
$grpScen.Controls.Add($radIntegre)
$radExport = New-Object Windows.Forms.RadioButton
$radExport.Text = "Un export Sphere :"
$radExport.Font = $police
$radExport.SetBounds(14, 56, 190, 24)
$grpScen.Controls.Add($radExport)
$txtChemin = New-Object Windows.Forms.TextBox
$txtChemin.Font = $police
$txtChemin.ReadOnly = $true
$txtChemin.BackColor = [Drawing.Color]::White
$txtChemin.SetBounds(206, 56, 410, 26)
$txtChemin.Anchor = "Top,Left,Right"
$grpScen.Controls.Add($txtChemin)
$btnDossier = New-Object Windows.Forms.Button
$btnDossier.Text = "Dossier…"
$btnDossier.Font = $police
$btnDossier.SetBounds(626, 54, 110, 30)
$btnDossier.Anchor = "Top,Right"
$grpScen.Controls.Add($btnDossier)
$btnZip = New-Object Windows.Forms.Button
$btnZip.Text = "Fichier .zip…"
$btnZip.Font = $police
$btnZip.SetBounds(742, 54, 114, 30)
$btnZip.Anchor = "Top,Right"
$grpScen.Controls.Add($btnZip)
$lblInfo = New-Object Windows.Forms.Label
$lblInfo.Font = $police
$lblInfo.SetBounds(34, 90, 820, 80)
$lblInfo.Anchor = "Top,Left,Right"
$lblInfo.ForeColor = [Drawing.Color]::FromArgb(40, 40, 40)
$lblInfo.Text = "L'appli affichera son écran d'accueil : rien à envoyer."
$grpScen.Controls.Add($lblInfo)

# 3. Options + action
$chkEffacer = New-Object Windows.Forms.CheckBox
$chkEffacer.Text = "Repartir de l'accueil (effacer la progression)"
$chkEffacer.Checked = $true
$chkEffacer.SetBounds(18, 438, 380, 24)
$form.Controls.Add($chkEffacer)
$chkOuvrir = New-Object Windows.Forms.CheckBox
$chkOuvrir.Text = "Ouvrir l'appli dans le casque à la fin"
$chkOuvrir.Checked = $true
$chkOuvrir.SetBounds(410, 438, 330, 24)
$form.Controls.Add($chkOuvrir)
$btnInjecter = New-Object Windows.Forms.Button
$btnInjecter.Text = "Injecter dans les casques cochés"
$btnInjecter.Font = New-Object Drawing.Font("Segoe UI", 12, [Drawing.FontStyle]::Bold)
$btnInjecter.BackColor = [Drawing.Color]::FromArgb(86, 62, 214)
$btnInjecter.ForeColor = [Drawing.Color]::White
$btnInjecter.FlatStyle = "Flat"
$btnInjecter.FlatAppearance.BorderSize = 0
$btnInjecter.SetBounds(16, 470, 868, 46)
$btnInjecter.Anchor = "Top,Left,Right"
$form.Controls.Add($btnInjecter)
$barre = New-Object Windows.Forms.ProgressBar
$barre.SetBounds(16, 524, 868, 14)
$barre.Anchor = "Top,Left,Right"
$form.Controls.Add($barre)
$txtLog = New-Object Windows.Forms.TextBox
$txtLog.Multiline = $true
$txtLog.ReadOnly = $true
$txtLog.ScrollBars = "Vertical"
$txtLog.BackColor = [Drawing.Color]::FromArgb(247, 248, 250)
$txtLog.Font = New-Object Drawing.Font("Consolas", 9)
$txtLog.SetBounds(16, 546, 868, 140)
$txtLog.Anchor = "Top,Bottom,Left,Right"
$form.Controls.Add($txtLog)

function Ecrire([string]$t) {
    $txtLog.AppendText(("[{0:HH:mm:ss}] {1}" -f (Get-Date), $t) + "`r`n")
}

# ------------------------------------------------------------------ comportement

$script:analyse = $null
$script:occupe = $false
$script:tache = $null

function Afficher-Analyse {
    $a = $script:analyse
    $texte = "« $($a.Titre) » : $($a.Scenes) scènes, $($a.Fichiers.Count) images, $([math]::Round($a.Taille / 1MB)) Mo à envoyer."
    if ($a.Avertissements.Count -gt 0) {
        $texte += "`nNon pris en charge par l'appli : " + ($a.Avertissements -join " ; ") + "."
        $lblInfo.ForeColor = [Drawing.Color]::FromArgb(150, 80, 0)
    } else {
        $texte += "`nTout ce scénario est pris en charge par l'appli."
        $lblInfo.ForeColor = [Drawing.Color]::FromArgb(20, 110, 60)
    }
    $lblInfo.Text = $texte
}

function Choisir-Scenario([string]$chemin) {
    $form.Cursor = "WaitCursor"
    try {
        $a = Analyser-Scenario $chemin
        $script:analyse = $a
        $txtChemin.Text = $chemin
        $radExport.Checked = $true
        Afficher-Analyse
        Ecrire "Scénario choisi : $($a.Titre) ($chemin)"
    } catch {
        $script:analyse = $null
        $radIntegre.Checked = $true
        [void][Windows.Forms.MessageBox]::Show("Impossible de lire ce scénario :`n$_", "VRPush", "OK", "Warning")
    } finally { $form.Cursor = "Default" }
}

$radIntegre.Add_CheckedChanged({
    if ($radIntegre.Checked) {
        $lblInfo.ForeColor = [Drawing.Color]::FromArgb(40, 40, 40)
        $lblInfo.Text = "L'appli affichera son écran d'accueil : rien à envoyer.`nSi un autre scénario avait été injecté dans un casque, il sera retiré."
    } elseif ($script:analyse) { Afficher-Analyse }
})
$radExport.Add_Click({ if (-not $script:analyse) { $btnDossier.PerformClick() } })

$btnDossier.Add_Click({
    $dlg = New-Object Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Choisissez le dossier de l'export Sphere (celui qui contient index.html et data)."
    if ($dlg.ShowDialog($form) -eq "OK") { Choisir-Scenario $dlg.SelectedPath }
    elseif (-not $script:analyse) { $radIntegre.Checked = $true }
})
$btnZip.Add_Click({
    $dlg = New-Object Windows.Forms.OpenFileDialog
    $dlg.Filter = "Export Sphere (*.zip)|*.zip"
    $dlg.Title = "Choisissez l'export Sphere en .zip"
    if ($dlg.ShowDialog($form) -eq "OK") { Choisir-Scenario $dlg.FileName }
    elseif (-not $script:analyse) { $radIntegre.Checked = $true }
})

function Actualiser-Casques {
    $lignes = (Adb-Texte devices) -split "`n" | Select-Object -Skip 1 | Where-Object { $_ -match "\t" }
    $vus = @{}
    foreach ($l in $lignes) {
        $serie, $etat = $l.Trim() -split "\s+"
        if ($serie -like "emulator-*") { continue }
        $vus[$serie] = $etat
    }
    $liste.BeginUpdate()
    foreach ($item in @($liste.Items)) {
        if (-not $vus.ContainsKey($item.Text)) { $liste.Items.Remove($item); $cacheCasques.Remove($item.Text) }
    }
    foreach ($serie in $vus.Keys) {
        $etat = $vus[$serie]
        $item = $liste.Items | Where-Object { $_.Text -eq $serie } | Select-Object -First 1
        if (-not $item) {
            $item = New-Object Windows.Forms.ListViewItem($serie)
            1..4 | ForEach-Object { [void]$item.SubItems.Add("") }
            [void]$liste.Items.Add($item)
            $item.Checked = ($etat -eq "device")
        }
        switch ($etat) {
            "device" {
                if (-not $cacheCasques.ContainsKey($serie)) { $cacheCasques[$serie] = Infos-Casque $serie }
                $c = $cacheCasques[$serie]
                $item.SubItems[1].Text = $c.Modele
                $item.SubItems[2].Text = "Prêt"
                $item.SubItems[3].Text = $c.Appli
                $item.SubItems[4].Text = $c.Scenario
                $item.ForeColor = [Drawing.Color]::Black
            }
            "unauthorized" {
                $item.SubItems[2].Text = "À autoriser dans le casque"
                $item.ForeColor = [Drawing.Color]::FromArgb(150, 80, 0)
                $item.Checked = $false
            }
            default {
                $item.SubItems[2].Text = "Hors ligne : rebranchez"
                $item.ForeColor = [Drawing.Color]::Gray
                $item.Checked = $false
            }
        }
    }
    $liste.EndUpdate()
    $grpCasques.Text = if ($liste.Items.Count -eq 0) {
        "1. Casques branchés : aucun pour l'instant (branchez un casque allumé en USB)"
    } else { "1. Casques branchés ($($liste.Items.Count))" }
}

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

[void]$form.ShowDialog()
