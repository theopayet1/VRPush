# Accès aux casques branchés en USB (adb), depuis le fil de la fenêtre.

function Adb-Texte {
    $sortie = & $ADB @args 2>&1
    return (($sortie | ForEach-Object { "$_" }) -join "`n").Trim()
}

$cacheCasques = @{}   # série -> @{ Modele; Appli; Scenario }

function Infos-Casque([string]$serie) {
    $cmd = "getprop ro.product.model; echo '#'; pm path $PAQUET; echo '#'; head -n 1 $DOSSIER_CASQUE/scenario/vrpush-info.txt 2>/dev/null"
    $parts = (Adb-Texte -s $serie shell $cmd) -split "#"
    $modele = if ($parts.Count -gt 0) { $parts[0].Trim() } else { "" }
    $installee = $parts.Count -gt 1 -and $parts[1] -match "package:"
    $scen = if ($parts.Count -gt 2) { $parts[2].Trim() } else { "" }
    if (-not $installee) { $scen = "—" } elseif (-not $scen) { $scen = $SCENARIO_INTEGRE }
    return @{ Modele = $modele; Appli = $(if ($installee) { "installée" } else { "absente" }); Scenario = $scen }
}
