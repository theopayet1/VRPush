# Réglages communs de VRPush (fenêtre et mode chaîne).

$RACINE = Split-Path $PSScriptRoot -Parent
$ADB = Join-Path $RACINE "outils\adb.exe"
$APK = Join-Path $RACINE "app\lecteur-vr.apk"
$JOURNAL = Join-Path $RACINE "journal.csv"
$TEMP_INJ = Join-Path $env:TEMP "vrpush"

# Lecteur VR installé dans les casques.
$PAQUET = "com.vrpush.player"
$ACTIVITE = "$PAQUET/com.vrpush.player.VrActivity"
$TAG_LOG = "VRPush"
$DOSSIER_CASQUE = "/sdcard/Android/data/$PAQUET/files"

# Nom affiché quand le casque n'a pas de scénario injecté : le lecteur montre son écran d'accueil.
$SCENARIO_INTEGRE = "Écran d'accueil"

# Identifiants d'anciennes applis à désinstaller des casques à chaque injection, pour ne
# laisser que le lecteur aux visiteurs. Exemple : @("com.exemple.ancienne")
$ANCIENNES_APPLIS = @()

# Journal des injections (journal.csv) : une ligne par casque traité.
$ENTETE_JOURNAL = "Date;Numero de serie;Modele;Scenario;Resultat"
