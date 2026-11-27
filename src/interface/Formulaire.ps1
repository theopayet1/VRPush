# Fenêtre principale : polices, icône, en-tête (logo, titre, signature, consigne).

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
