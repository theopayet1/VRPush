<div align="center">

<img src="ressources/logo.png" alt="VRPush" width="128" />

# VRPush

**Injectez vos scénarios 360° dans des casques VR, en un clic et sans internet.**

<sub>Push SpeedernetSphere 360° VR scenarios to HTC Vive Focus Plus headsets over USB, offline, in one click (Windows, no install).</sub>

![Plateforme](https://img.shields.io/badge/plateforme-Windows%2010%20%7C%2011-5B3FD6)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1-3DDBB4)
![Casque](https://img.shields.io/badge/casque-HTC%20Vive%20Focus%20Plus-5B3FD6)
![Installation](https://img.shields.io/badge/installation-aucune-3DDBB4)
![Licence](https://img.shields.io/badge/licence-MIT-5B3FD6)

[Démarrage rapide](#-démarrage-rapide) •
[Utilisation](#-utilisation) •
[Compatibilité](#-compatibilité-des-scénarios) •
[Lecteur VR](#-à-propos-du-lecteur-vr) •
[Architecture](#%EF%B8%8F-architecture) •
[Dépannage](#%EF%B8%8F-dépannage) •
[FAQ](#-faq) •
[Licence](#-licence)

<img src="ressources/apercu.png" alt="Fenêtre de VRPush" width="720" />

</div>

---

## Pourquoi VRPush ?

Un export SpeedernetSphere est fait pour le web. Il faut une plateforme en ligne, un code à
taper et le navigateur du casque, souvent capricieux. **VRPush** installe un lecteur VR natif
dans le casque et y dépose le scénario. Le visiteur met le casque, l'appli démarre, il est
dans l'expérience.

- **Hors ligne** : tout est stocké dans le casque, aucune connexion n'est nécessaire.
- **Vraie VR** : suivi de la tête et de la manette, rendu stéréo natif.
- **Pensé pour l'accueil du public** : bouton *Redémarrer* entre deux visiteurs, reprise
  automatique quand on remet le casque.
- **Portable** : copiez le dossier sur n'importe quel PC Windows, il n'y a rien à installer.

## ✨ Fonctionnalités

| | |
|---|---|
| 🔌 **Détection automatique** | Les casques branchés en USB apparaissent dans la fenêtre, avec leur état et le scénario qu'ils contiennent. |
| 📦 **Dossier ou .zip** | Choisissez un export Sphere tel quel : VRPush trouve et analyse `simulation.sphere`. |
| 🔍 **Analyse avant envoi** | Nombre de scènes, taille, et ce que le lecteur ne sait pas jouer. |
| ⚡ **Envoi minimal** | Seuls les fichiers utiles partent dans le casque (environ 28 Mo au lieu de 127 Mo pour un export complet). |
| 🛡️ **Remplacement atomique** | Le scénario est copié à part puis basculé d'un coup : jamais de scénario à moitié copié. |
| ✅ **Vérification** | Le lecteur est ouvert à la fin et son journal confirme le scénario chargé. |
| 🖥️ **Multi-casques** | Plusieurs casques injectés à la suite, en une seule opération. |
| 🏭 **Mode chaîne** | Préparation en série : on branche, on attend « PRÊT », on passe au suivant. |
| 📝 **Traçabilité** | Chaque casque traité est noté dans `journal.csv`. |

## 🚀 Démarrage rapide

> **Prérequis**
> - un PC Windows 10 ou 11 ;
> - un câble USB-C **de données** (un câble de charge seule ne suffit pas) ;
> - un HTC Vive Focus Plus préparé [une seule fois](#préparer-un-casque-neuf) ;
> - sur certains PC, le pilote **Google USB Driver** : si Windows ne voit pas le casque,
>   installez-le ([page officielle](https://developer.android.com/studio/run/win-usb)).

1. Double-cliquez sur **`VRPush.bat`**.
2. Branchez un ou plusieurs casques allumés en USB.
3. Choisissez le scénario.
4. Cliquez sur **Injecter dans les casques cochés**.
5. Attendez **PRÊT** dans le journal (1 à 2 minutes par casque), puis débranchez.

## 📖 Utilisation

### Installation

```powershell
git clone https://github.com/theopayet1/VRPush.git
```

Tout est fourni : le lecteur VR (`app/lecteur-vr.apk`) et `adb` (Android Platform Tools,
dans `outils/`). Il n'y a rien d'autre à installer.

### Préparer un casque neuf

À faire une seule fois, dans le casque :

1. **Settings › More Settings** : appuyez 7 fois sur **Build Version**, jusqu'au message
   « You Are a Developer ».
2. **More Settings › Developer Options** : activez **USB Debugging**.
3. Au premier branchement, choisissez **Transfer Files**, puis acceptez **Allow USB debugging?**
   en cochant *Always allow*.

### Choisir le scénario

| Option | Effet |
|---|---|
| **Aucun scénario** | Le lecteur affiche son écran d'accueil « VR Experience ». Un scénario injecté auparavant est retiré. |
| **Dossier…** | Export Sphere décompressé : le dossier qui contient `index.html` et `data/`. |
| **Fichier .zip…** | Export Sphere zippé. |

### Options

| Option | Par défaut | Rôle |
|---|:---:|---|
| Repartir de l'accueil | ✅ | Efface la progression : le prochain visiteur commence au début. |
| Ouvrir l'appli à la fin | ✅ | Lance le lecteur et vérifie que le scénario est chargé. |

### Dans le casque

| Action | Geste |
|---|---|
| Lancer | Ouvrir **VR Experience** dans la bibliothèque du casque |
| Cliquer | Viser avec la manette, puis gâchette ou pavé tactile |
| Redémarrer | Maintenir **Menu** 1,5 s, ou baisser la tête › **Redémarrer** › **Confirmer ?** |
| Reprendre | Retirer puis remettre le casque : l'expérience reprend où elle en était |

### Mode chaîne

Pour installer le lecteur sur une série de casques (écran d'accueil, sans scénario), sans fenêtre :

```text
VRPush - chaine.bat
```

Branchez un casque, attendez **PRÊT** et le bip, débranchez, branchez le suivant.

| Option | Rôle |
|---|---|
| `-SansLancer` | N'ouvre pas l'appli après l'installation. |
| `-UneFois` | Un seul passage, sans attendre d'autres casques (test). |

## 🧩 Compatibilité des scénarios

| Élément Sphere | Pris en charge |
|---|:---:|
| Panoramas 360° | ✅ |
| Images, flèches, hotspots cliquables | ✅ |
| Bulles de texte | ✅ |
| Changement de scène, affichage et masquage | ✅ |
| Variables et conditions | ✅ |
| Vidéos, vidéos 360° | ❌ |
| Sons | ❌ |
| Modèles 3D | ❌ |
| Quiz, suivi SCORM | ❌ |

Les éléments non pris en charge sont signalés avant l'envoi, puis ignorés par le lecteur.

## 🥽 À propos du lecteur VR

`app/lecteur-vr.apk` est le lecteur **VR Experience** (identifiant `com.vrpush.player`),
installé par VRPush dans chaque casque.

- Il est fourni **déjà compilé** : son code source n'est pas dans ce dépôt. VRPush
  l'installe tel quel et n'a pas besoin de le modifier.
- Il cible le **HTC Vive Focus Plus** (Android, SDK HTC Wave 3.2, arm64). Il ne fonctionne
  pas sur Meta Quest, Pico ou autres casques.
- Sans scénario injecté, il affiche un écran d'accueil « VR Experience ». Un scénario
  envoyé par VRPush est copié dans `/sdcard/Android/data/com.vrpush.player/files/scenario/`
  et joué au démarrage.
- Il écrit dans le journal Android sous le tag `VRPush` : c'est ce que VRPush lit pour
  confirmer qu'un scénario est bien chargé (`adb logcat -s VRPush`).

## 🏗️ Architecture

```mermaid
flowchart LR
    A[Export Sphere<br/>dossier ou .zip] --> B[export/<br/>lecture et analyse]
    B --> C[interface/<br/>fenêtre]
    C --> D[injection/<br/>arrière-plan]
    D --> E[adb<br/>USB]
    E --> F[Casque<br/>lecteur VR]
```

```text
VRPush/
├── VRPush.bat              Fenêtre principale
├── VRPush - chaine.bat     Préparation à la chaîne
├── README.md
├── LICENSE                 Licence MIT
├── app/
│   └── lecteur-vr.apk      Lecteur VR installé dans les casques
├── src/
│   ├── VRPush.ps1          Point d'entrée de la fenêtre
│   ├── Chaine.ps1          Point d'entrée du mode chaîne
│   ├── Config.ps1          Réglages communs (chemins, identifiants, journal)
│   ├── adb/
│   │   └── Casques.ps1     Accès adb et état des casques branchés
│   ├── export/
│   │   ├── Lecture.ps1     Trouve et décompresse simulation.sphere
│   │   └── Analyse.ps1     Scènes, images à envoyer, éléments non pris en charge
│   ├── injection/
│   │   └── Travail.ps1     Étapes d'injection, en arrière-plan (runspace)
│   ├── interface/
│   │   ├── Fenetre.ps1     Assemble et affiche la fenêtre
│   │   ├── Formulaire.ps1  Fenêtre, icône, en-tête
│   │   ├── Panneaux.ps1    Panneaux Casques, Scénario, Options, journal
│   │   ├── Scenario.ps1    Choix et analyse du scénario
│   │   ├── ListeCasques.ps1 Liste des casques rafraîchie
│   │   └── Lancement.ps1   Lancement et suivi d'une injection
│   └── chaine/
│       └── Deploiement.ps1 Installation sur un casque en mode chaîne
├── outils/                 Android Platform Tools (adb)
└── ressources/             Logo (SVG + PNG), icône, capture
```

### Déroulé d'une injection

```mermaid
sequenceDiagram
    participant PC as VRPush
    participant C as Casque
    PC->>C: Installe le lecteur (s'il est absent ou différent)
    PC->>C: Efface la progression
    PC->>C: Copie le scénario dans scenario.tmp
    PC->>C: Bascule scenario.tmp vers scenario
    PC->>C: Ouvre le lecteur
    C-->>PC: Journal : « Scénario chargé … »
    PC->>PC: PRÊT + ligne dans journal.csv
```

### Réglages

Tout est dans [`src/Config.ps1`](src/Config.ps1) :

| Réglage | Rôle |
|---|---|
| `$PAQUET`, `$ACTIVITE` | Identifiant Android et activité du lecteur VR |
| `$SCENARIO_INTEGRE` | Nom affiché quand le casque n'a pas de scénario (écran d'accueil) |
| `$ANCIENNES_APPLIS` | Applis retirées des casques à l'installation |
| `$APK`, `$ADB`, `$JOURNAL` | Emplacements des fichiers |

### Stack

| Composant | Technologie |
|---|---|
| Interface | Windows Forms (.NET Framework) |
| Logique | PowerShell 5.1 |
| Communication casque | adb (Android Platform Tools) |
| Lecteur VR | Android natif, Kotlin + C++, OpenGL ES, SDK HTC Wave |

## 🛠️ Dépannage

| Symptôme | Solution |
|---|---|
| « Appli introuvable » ou « Lecteur VR introuvable » | L'APK du lecteur a été déplacé ou renommé : il doit être dans `app/lecteur-vr.apk`. |
| Le casque n'apparaît pas | Vérifiez qu'il est allumé, que le câble transmet les données et que *USB Debugging* est actif. Sur un nouveau PC, installez le *Google USB Driver* si Windows le demande. |
| « À autoriser dans le casque » | Mettez le casque et acceptez *Allow USB debugging?* |
| « ÉCHEC » | Débranchez, rebranchez, relancez l'injection. |
| « l'appli a ignoré le scénario envoyé » | L'export n'a pas pu être lu : le lecteur affiche son écran d'accueil. |

Analyser un export en ligne de commande, sans fenêtre :

```powershell
powershell -ExecutionPolicy Bypass -File src\VRPush.ps1 -Analyser "C:\chemin\vers\export"
```

## ❓ FAQ

<details>
<summary><b>Faut-il internet dans le casque ?</b></summary>

Non. Le lecteur et le scénario sont stockés dans le casque.
</details>

<details>
<summary><b>Peut-on utiliser VRPush sur un autre PC ?</b></summary>

Oui : copiez tout le dossier, APK compris. PowerShell et Windows Forms sont fournis avec Windows.
</details>

<details>
<summary><b>Que se passe-t-il si on débranche pendant l'envoi ?</b></summary>

Le scénario en place n'est remplacé qu'à la toute fin. Rebranchez et relancez l'injection.
</details>

<details>
<summary><b>Comment retirer un scénario d'un casque ?</b></summary>

Choisissez **Aucun scénario** puis **Injecter** : le scénario est retiré et le lecteur revient à son écran d'accueil.
</details>

<details>
<summary><b>Où est le journal des injections ?</b></summary>

Dans `journal.csv`, à la racine du dossier (date, numéro de série, modèle, scénario, résultat).
Il contient les numéros de série des casques : il reste sur le PC et n'est pas versionné.
</details>

<details>
<summary><b>D'autres casques sont-ils compatibles ?</b></summary>

Le lecteur **VR Experience** cible le HTC Vive Focus Plus (SDK HTC Wave). D'autres casques demanderaient une adaptation du lecteur.
</details>

## 📄 Licence

Le code de VRPush est distribué sous licence **MIT** : voir [`LICENSE`](LICENSE).

Composants tiers inclus, qui gardent leur propre licence :

- `outils/` : adb (Android Platform Tools), distribué par Google, voir `outils/NOTICE.txt` ;
- `app/lecteur-vr.apk` : contient le runtime du SDK HTC Wave, soumis à la licence HTC.

SpeedernetSphere est une marque de son éditeur. VRPush lit les exports de ce logiciel mais
n'en contient aucun code.

---

<div align="center">

**VRPush** · by Brain Bean Studio

</div>
