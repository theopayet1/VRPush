# La fenêtre VRPush (Windows Forms) : assemble les morceaux de interface/ puis l'affiche.

. (Join-Path $PSScriptRoot "Formulaire.ps1")
. (Join-Path $PSScriptRoot "Panneaux.ps1")

# État partagé par les gestionnaires d'événements.
$script:analyse = $null
$script:occupe = $false
$script:tache = $null

. (Join-Path $PSScriptRoot "Scenario.ps1")
. (Join-Path $PSScriptRoot "ListeCasques.ps1")
. (Join-Path $PSScriptRoot "Lancement.ps1")

[void]$form.ShowDialog()
