<#
.SYNOPSIS
    Liste les lots de tri actifs ou annule les déplacements enregistrés dans historique_tri.log.
.EXAMPLE
    .\Annuler-TriTelechargements.ps1 -ListerLots
    Affiche la liste chronologique des lots actifs présents dans historique_tri.log sans modifier les fichiers.
.EXAMPLE
    .\Annuler-TriTelechargements.ps1 -WhatIf
    Simule l'annulation du dernier lot uniquement.
.EXAMPLE
    .\Annuler-TriTelechargements.ps1 -DepuisDate "2026-11-29 14:30:00" -WhatIf
    Simule l'annulation de tous les tris effectués depuis la date et l'heure indiquées.
#>

[CmdletBinding(SupportsShouldProcess = $true, DefaultParameterSetName = "Rollback")]
param(
    [Parameter(ParameterSetName = "Rollback")]
    [Parameter(ParameterSetName = "Lister")]
    [string]$DossierCible = (Join-Path -Path $env:USERPROFILE -ChildPath "Downloads"),

    [Parameter(ParameterSetName = "Rollback")]
    [string]$DepuisDate,

    [Parameter(ParameterSetName = "Lister", Mandatory = $true)]
    [switch]$ListerLots,

    [Parameter(ParameterSetName = "Rollback")]
    [Parameter(ParameterSetName = "Lister")]
    [int]$FenetreLotSecondes = 60
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$FichierLog = Join-Path -Path $DossierCible -ChildPath "historique_tri.log"

if (-not (Test-Path -LiteralPath $FichierLog)) {
    Write-Warning "Aucun fichier historique_tri.log trouvé dans : $DossierCible"
    exit 0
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
        $nouveauNom = "{0}_restaure_{1}{2}" -f $nomSansExt, $compteur, $ext
        $candidat = [System.IO.Path]::Combine($dossier, $nouveauNom)
        $compteur++
    } while (Test-Path -LiteralPath $candidat)

    return $candidat
}

# Parse les entrées actives (non encore annulées) du journal
$toutesLignes = Get-Content -LiteralPath $FichierLog -Encoding UTF8
$regex = '^\[(?<Date>\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})\] DEPLACE : "(?<NomOriginal>[^"]+)" -> "(?<CheminActuel>[^"]+)"$'

$entreesActives = @()
for ($i = 0; $i -lt $toutesLignes.Count; $i++) {
    if ($toutesLignes[$i] -match $regex) {
        $entreesActives += [PSCustomObject]@{
            IndexLigne   = $i
            Horodatage   = [datetime]::ParseExact($Matches['Date'], "yyyy-MM-dd HH:mm:ss", $null)
            NomOriginal  = $Matches['NomOriginal']
            CheminActuel = $Matches['CheminActuel']
        }
    }
}

if ($entreesActives.Count -eq 0) {
    Write-Output "Aucune opération de tri active dans historique_tri.log."
    exit 0
}

# --- Mode -ListerLots (lecture seule) ---
if ($ListerLots) {
    $lots = @()
    $lotCourant = @($entreesActives[0])

    for ($k = 1; $k -lt $entreesActives.Count; $k++) {
        $ecart = ($entreesActives[$k].Horodatage - $entreesActives[$k - 1].Horodatage).TotalSeconds
        if ($ecart -le $FenetreLotSecondes) {
            $lotCourant += $entreesActives[$k]
        }
        else {
            $lots += ,$lotCourant
            $lotCourant = @($entreesActives[$k])
        }
    }
    $lots += ,$lotCourant

    $resumeLots = for ($idx = 0; $idx -lt $lots.Count; $idx++) {
        $groupe = $lots[$idx]
        $debut = $groupe[0].Horodatage
        $fin = $groupe[-1].Horodatage
        $apercu = ($groupe | Select-Object -First 2 | ForEach-Object { $_.NomOriginal }) -join ", "
        if ($groupe.Count -gt 2) {
            $apercu += " (+$($groupe.Count - 2))"
        }

        [PSCustomObject]@{
            Lot            = $idx + 1
            Date           = $debut.ToString("yyyy-MM-dd")
            HeureDebut     = $debut.ToString("HH:mm:ss")
            HeureFin       = $fin.ToString("HH:mm:ss")
            Fichiers       = $groupe.Count
            Apercu         = $apercu
            ParametreCible = "-DepuisDate `"$($debut.ToString('yyyy-MM-dd HH:mm:ss'))`""
        }
    }

    Write-Output "Lots de tri actifs disponibles dans historique_tri.log ($($entreesActives.Count) fichier(s) au total) :"
    $resumeLots | Format-Table -AutoSize
    exit 0
}

# --- Mode Rollback ---
$dateLimite = $null
if (-not [string]::IsNullOrWhiteSpace($DepuisDate)) {
    $formatsAcceptes = @(
        "yyyy-MM-dd",
        "yyyy-MM-dd HH:mm",
        "yyyy-MM-dd HH:mm:ss",
        "dd/MM/yyyy",
        "dd/MM/yyyy HH:mm",
        "dd/MM/yyyy HH:mm:ss"
    )
    try {
        $dateLimite = [datetime]::ParseExact(
            $DepuisDate.Trim(),
            $formatsAcceptes,
            [System.Globalization.CultureInfo]::InvariantCulture,
            [System.Globalization.DateTimeStyles]::None
        )
    }
    catch {
        Write-Error "Format de date invalide : '$DepuisDate'. Utilisez 'AAAA-MM-JJ' ou 'JJ/MM/AAAA' (avec optionnellement 'HH:mm' ou 'HH:mm:ss')."
        exit 1
    }
}

$operationsAAnnuler = @()

if ($null -ne $dateLimite) {
    for ($j = $entreesActives.Count - 1; $j -ge 0; $j--) {
        if ($entreesActives[$j].Horodatage -ge $dateLimite) {
            $operationsAAnnuler += $entreesActives[$j]
        }
        else {
            break
        }
    }
}
else {
    $referenceTemps = $entreesActives[-1].Horodatage
    for ($j = $entreesActives.Count - 1; $j -ge 0; $j--) {
        $entree = $entreesActives[$j]
        $ecart = ($referenceTemps - $entree.Horodatage).TotalSeconds
        if ($ecart -le $FenetreLotSecondes) {
            $operationsAAnnuler += $entree
            $referenceTemps = $entree.Horodatage
        }
        else {
            break
        }
    }
}

if ($operationsAAnnuler.Count -eq 0) {
    Write-Output "Aucun déplacement actif trouvé depuis le $($dateLimite.ToString('yyyy-MM-dd HH:mm:ss'))."
    exit 0
}

$compteurRestaures = 0
$dossiersInspecter = New-Object System.Collections.Generic.HashSet[string]

foreach ($item in $operationsAAnnuler) {
    if (-not (Test-Path -LiteralPath $item.CheminActuel)) {
        Write-Warning "Fichier introuvable (déjà déplacé ou supprimé manuellement) : $($item.CheminActuel)"
        continue
    }

    $destinationRacine = [System.IO.Path]::Combine($DossierCible, $item.NomOriginal)
    $destinationFinale = Obtenir-CheminUnique -CheminDestination $destinationRacine
    $dossierParent = [System.IO.Path]::GetDirectoryName($item.CheminActuel)

    if ($PSCmdlet.ShouldProcess($item.CheminActuel, "Restaurer vers $destinationFinale")) {
        Move-Item -LiteralPath $item.CheminActuel -Destination $destinationFinale
        $null = $dossiersInspecter.Add($dossierParent)

        $toutesLignes[$item.IndexLigne] = "[ANNULE] " + $toutesLignes[$item.IndexLigne]
        $compteurRestaures++
    }
}

if (-not $WhatIfPreference) {
    Set-Content -LiteralPath $FichierLog -Value $toutesLignes -Encoding UTF8
    $horodatage = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $mentionDate = if ($null -ne $dateLimite) { " (depuis $($dateLimite.ToString('yyyy-MM-dd HH:mm:ss')))" } else { " (dernier lot)" }
    Add-Content -LiteralPath $FichierLog -Value "[$horodatage] ROLLBACK$mentionDate : $compteurRestaures fichier(s) restauré(s) à la racine." -Encoding UTF8

    foreach ($dossier in $dossiersInspecter) {
        $courant = $dossier
        while ($courant -and ($courant -ne $DossierCible) -and (Test-Path -LiteralPath $courant)) {
            $contenu = Get-ChildItem -LiteralPath $courant -Force
            if ($contenu.Count -eq 0) {
                Remove-Item -LiteralPath $courant -Force
                $courant = [System.IO.Path]::GetDirectoryName($courant)
            }
            else {
                break
            }
        }
    }

    Write-Output "Annulation terminée : $compteurRestaures fichier(s) remis à la racine."
}