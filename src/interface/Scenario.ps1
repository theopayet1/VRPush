# Choix du scénario : analyse de l'export choisi et réactions des boutons du panneau 2.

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
