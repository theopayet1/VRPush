# Liste des casques branchés : état, modèle, appli et scénario, rafraîchis toutes les 2 s.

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
