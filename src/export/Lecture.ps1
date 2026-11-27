# Lecture d'un export SpeedernetSphere : trouve simulation.sphere (dossier ou .zip) et
# le décompresse (JSON zlib).

function Trouver-Sphere([string]$chemin) {
    if ($chemin -match '\.zip$') {
        $cible = Join-Path $TEMP_INJ ("zip-" + [IO.Path]::GetFileNameWithoutExtension($chemin) + "-" + (Get-Item $chemin).Length)
        if (-not (Test-Path $cible)) {
            New-Item -ItemType Directory -Force $TEMP_INJ | Out-Null
            [IO.Compression.ZipFile]::ExtractToDirectory($chemin, $cible)
        }
        $chemin = $cible
    }
    foreach ($c in @((Join-Path $chemin "simulation.sphere"), (Join-Path $chemin "data\simulation.sphere"))) {
        if (Test-Path $c) { return Get-Item $c }
    }
    return Get-ChildItem $chemin -Recurse -Filter simulation.sphere -ErrorAction SilentlyContinue | Select-Object -First 1
}

function Lire-Json([IO.FileInfo]$fichier) {
    $octets = [IO.File]::ReadAllBytes($fichier.FullName)
    if ($octets.Length -gt 2 -and $octets[0] -eq 0x78) {
        $entree = [IO.MemoryStream]::new($octets, 2, ($octets.Length - 2))
        $inflate = [IO.Compression.DeflateStream]::new($entree, [IO.Compression.CompressionMode]::Decompress)
        $sortie = [IO.MemoryStream]::new()
        $inflate.CopyTo($sortie)
        $texte = [Text.Encoding]::UTF8.GetString($sortie.ToArray())
    } else {
        $texte = [Text.Encoding]::UTF8.GetString($octets)
    }
    $js = New-Object Web.Script.Serialization.JavaScriptSerializer
    $js.MaxJsonLength = [int]::MaxValue
    $js.RecursionLimit = 10000
    return $js.DeserializeObject($texte)
}
