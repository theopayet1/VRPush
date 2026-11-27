# Contenu de la fenêtre : 1. casques branchés, 2. scénario à injecter, 3. options,
# bouton Injecter, barre de progression et journal.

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
