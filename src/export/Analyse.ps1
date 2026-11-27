# Analyse d'un export : titre, scènes, images utiles à envoyer, taille, et ce que le
# lecteur VR ne sait pas jouer.

# Ce que le lecteur de l'appli sait jouer.
$TYPES_ELEMENTS_OK = @(1, 2, 8, 14)
$ENTREES_OK = @(1, 30, 31, 32, 33, 34, 35)
$SORTIES_OK = @(3, 4, 5, 20, 21, 22, 23, 24)
$NOMS_MEDIAS = @{ "videos" = "vidéos"; "videos360" = "vidéos 360°"; "sounds" = "sons"; "3D" = "modèles 3D"; "composites" = "composites" }


function Analyser-Scenario([string]$chemin) {
    $sphere = Trouver-Sphere $chemin
    if (-not $sphere) { throw "Aucun fichier simulation.sphere dans ce dossier : ce n'est pas un export Sphere." }
    $data = $sphere.Directory.FullName
    $json = Lire-Json $sphere
    # Nom affiché : titre Sphere + dossier de l'export (plusieurs versions ont souvent le même titre).
    $export = if ((Split-Path $data -Leaf) -eq "data") { Split-Path $data -Parent } else { $data }
    $morceaux = $export.TrimEnd('\') -split '\\'
    $dossierNom = ($morceaux | Select-Object -Last 2) -join '\'
    $titre = "$($json['header']['title'])"
    $titre = if ($titre) { "$titre ($dossierNom)" } else { $dossierNom }
    $scenes = @($json['scenes'])

    # Fichiers à envoyer : panoramas en hd (sinon std, sinon uhd), sprites en uhd (sinon hd, std).
    $fichiers = New-Object System.Collections.Generic.List[string]
    $manquants = 0
    $autres = @{}
    foreach ($m in $json['media'].Values) {
        $prefixe = "$($m['prefix'])"
        $nom = "$(@($m['paths'])[0])"
        if ($prefixe -eq "panoramas") { $qualites = @("hd", "std", "uhd") }
        elseif ($prefixe -eq "sprites") { $qualites = @("uhd", "hd", "std") }
        else { $autres[$prefixe] = $true; continue }
        $trouve = $null
        foreach ($q in $qualites) {
            $rel = "$q\$prefixe\$nom"
            if (Test-Path (Join-Path $data $rel)) { $trouve = $rel; break }
        }
        if ($trouve) { if (-not $fichiers.Contains($trouve)) { $fichiers.Add($trouve) } } else { $manquants++ }
    }
    $taille = (Get-Item $sphere.FullName).Length
    foreach ($f in $fichiers) { $taille += (Get-Item (Join-Path $data $f)).Length }

    # Ce que l'appli ne jouera pas.
    $typesInconnus = @{}
    $pile = New-Object System.Collections.Stack
    foreach ($s in $scenes) { foreach ($e in @($s['elements'])) { if ($e) { $pile.Push($e) } } }
    while ($pile.Count -gt 0) {
        $e = $pile.Pop()
        if ($null -ne $e['type'] -and $TYPES_ELEMENTS_OK -notcontains [int]$e['type']) { $typesInconnus[[int]$e['type']] = $true }
        foreach ($sous in @($e['items'])) { if ($sous) { $pile.Push($sous) } }
    }
    $reglesIgnorees = 0
    if ($json['implications']) {
        foreach ($liste in $json['implications'].Values) {
            foreach ($r in @($liste)) {
                $ok = $true
                foreach ($i in @($r['inputStatement'])) { if ($i -and $ENTREES_OK -notcontains [int]$i['triggerType']) { $ok = $false } }
                foreach ($o in @($r['outputStatement'])) { if ($o -and $SORTIES_OK -notcontains [int]$o['triggerType']) { $ok = $false } }
                if (-not $ok) { $reglesIgnorees++ }
            }
        }
    }
    $avert = New-Object System.Collections.Generic.List[string]
    foreach ($p in $autres.Keys) {
        $n = $NOMS_MEDIAS[$p]; if (-not $n) { $n = $p }
        $avert.Add("contient des $n : pas joués")
    }
    if ($typesInconnus.Count -gt 0) { $avert.Add("$($typesInconnus.Count) type(s) d'objet non pris en charge (n° $((@($typesInconnus.Keys) | Sort-Object) -join ', ')) : ignorés") }
    if ($reglesIgnorees -gt 0) { $avert.Add("$reglesIgnorees règle(s) d'un type non pris en charge (quiz, son, vidéo, minuteur…) : ignorées") }
    if ($manquants -gt 0) { $avert.Add("$manquants image(s) introuvable(s) dans l'export") }

    return [pscustomobject]@{
        Titre = $titre; DataDir = $data; Sphere = $sphere.FullName; Scenes = $scenes.Count
        Fichiers = $fichiers.ToArray(); Taille = $taille; Avertissements = $avert.ToArray()
    }
}
