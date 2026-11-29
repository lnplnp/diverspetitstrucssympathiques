<#
.SYNOPSIS
    Trie automatiquement les fichiers à la racine du dossier Téléchargements par catégorie et par mois.
.EXAMPLE
    .\Trier-Telechargements.ps1 -WhatIf
    Simule le tri et affiche les déplacements prévus sans toucher aux fichiers.
.EXAMPLE
    .\Trier-Telechargements.ps1
    Exécute le tri réel et consigne chaque déplacement dans historique_tri.log.
#>

[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$DossierCible = (Join-Path -Path $env:USERPROFILE -ChildPath "Downloads"),
    [switch]$SansSousDossierMois
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# --- Configuration des règles ---
$Categories = @{
    "Documents"     = @(".pdf", ".doc", ".docx", ".xls", ".xlsx", ".ppt", ".pptx", ".odt", ".ods", ".csv", ".txt", ".md", ".rtf")
    "Images"        = @(".jpg", ".jpeg", ".png", ".gif", ".webp", ".svg", ".bmp", ".heic", ".ico")
    "Archives"      = @(".zip", ".7z", ".rar", ".tar", ".gz", ".xz", ".iso")
    "Installateurs" = @(".exe", ".msi", ".msix", ".bat", ".ps1")
    "Audio_Video"   = @(".mp3", ".wav", ".flac", ".m4a", ".mp4", ".mkv", ".avi", ".mov", ".webm")
}

# Extensions temporaires et fichiers système à ignorer strictement
$ExtensionsIgnorees = @(".crdownload", ".part", ".tmp", ".download", ".ini", ".lnk")
$FichierLog = Join-Path -Path $DossierCible -ChildPath "historique_tri.log"

if (-not (Test-Path -LiteralPath $DossierCible)) {
    Write-Error "Le dossier cible est introuvable : $DossierCible"
    exit 1
}

function Obtenir-Categorie {
    param([string]$Extension)
    $extMin = $Extension.ToLowerInvariant()
    foreach ($cat in $Categories.Keys) {
        if ($Categories[$cat] -contains $extMin) {
            return $cat
        }
    }
    return "Autres"
}

function Obtenir-CheminUnique {
    param([string]$CheminDestination)
    if (-not (Test-Path -LiteralPath $CheminDestination)) {
        return $CheminDestination
    }

    $dossier = [System.IO.Path]::GetDirectoryName($CheminDestination)
    $nomSansExt = [System.IO.Path]::GetFileNameWithoutExtension($CheminDestination)
    $ext = [System.IO.Path]::GetExtension($CheminDestination)
    $compteur = 1

    do {
        $nouveauNom = "{0}_{1}{2}" -f $nomSansExt, $compteur, $ext
        $candidat = [System.IO.Path]::Combine($dossier, $nouveauNom)
        $compteur++
    } while (Test-Path -LiteralPath $candidat)

    return $candidat
}

# Récupère uniquement les fichiers non cachés à la racine (sans récursivité)
$fichiers = Get-ChildItem -LiteralPath $DossierCible -File | Where-Object {
    ($_.Name -ne "historique_tri.log") -and
    ($ExtensionsIgnorees -notcontains $_.Extension.ToLowerInvariant()) -and
    (-not ($_.Attributes -band [System.IO.FileAttributes]::Hidden)) -and
    (-not ($_.Attributes -band [System.IO.FileAttributes]::System))
}

$compteurDeplaces = 0

foreach ($fichier in $fichiers) {
    if (-not (Test-Path -LiteralPath $fichier.FullName)) {
        continue
    }

    $categorie = Obtenir-Categorie -Extension $fichier.Extension
    $dossierDest = Join-Path -Path $DossierCible -ChildPath $categorie

    if (-not $SansSousDossierMois) {
        $mois = $fichier.LastWriteTime.ToString("yyyy-MM")
        $dossierDest = Join-Path -Path $dossierDest -ChildPath $mois
    }

    $cheminCibleInitial = [System.IO.Path]::Combine($dossierDest, $fichier.Name)
    $cheminCibleFinal = Obtenir-CheminUnique -CheminDestination $cheminCibleInitial

    # SupportsShouldProcess gère automatiquement -WhatIf et -Confirm
    if ($PSCmdlet.ShouldProcess($fichier.FullName, "Déplacer vers $cheminCibleFinal")) {
        if (-not (Test-Path -LiteralPath $dossierDest)) {
            New-Item -ItemType Directory -Path $dossierDest -Force | Out-Null
        }

        Move-Item -LiteralPath $fichier.FullName -Destination $cheminCibleFinal

        $horodatage = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $ligneLog = "[$horodatage] DEPLACE : `"$($fichier.Name)`" -> `"$cheminCibleFinal`""
        Add-Content -LiteralPath $FichierLog -Value $ligneLog -Encoding UTF8
        $compteurDeplaces++
    }
}

if (-not $WhatIfPreference) {
    Write-Output "Tri terminé : $compteurDeplaces fichier(s) déplacé(s)."
}