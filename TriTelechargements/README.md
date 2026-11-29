# Tri des téléchargements

## Objectif

Trier les fichiers présents à la racine du dossier Téléchargements par catégorie et, par défaut, par mois. Le journal permet de retrouver et d'annuler des déplacements effectués par le script.

## Fonctionnalités

- Classement dans `Documents`, `Images`, `Archives`, `Installateurs`, `Audio_Video` ou `Autres`.
- Création de sous-dossiers `AAAA-MM` à partir de la date de modification du fichier, sauf avec `-SansSousDossierMois`.
- Ignorance des fichiers temporaires, cachés et système.
- Préservation des fichiers en cas de collision de noms par ajout d'un suffixe.
- Mode de simulation `-WhatIf` avant tout déplacement.
- Journalisation des déplacements dans `historique_tri.log`.
- Annulation du dernier lot ou des déplacements depuis une date, et affichage des lots actifs.

## Utilisation

Depuis PowerShell, dans le dossier contenant les scripts :

```powershell
# Simuler le tri du dossier Téléchargements par défaut
.\Trier-Telechargements.ps1 -WhatIf

# Exécuter le tri réel après avoir vérifié la simulation
.\Trier-Telechargements.ps1

# Simuler le tri dans un autre dossier, sans sous-dossiers mensuels
.\Trier-Telechargements.ps1 -DossierCible 'C:\Chemin\Vers\DossierTest' -SansSousDossierMois -WhatIf

# Lister les lots encore annulables
.\Annuler-TriTelechargements.ps1 -ListerLots

# Simuler l'annulation du dernier lot
.\Annuler-TriTelechargements.ps1 -WhatIf

# Simuler l'annulation des déplacements effectués depuis une date
.\Annuler-TriTelechargements.ps1 -DepuisDate '2026-11-29 14:30:00' -WhatIf
```

Le paramètre `-DossierCible` permet de viser un autre dossier. `-FenetreLotSecondes` ajuste la fenêtre de regroupement des opérations en lots.

## Fichiers principaux

- `Trier-Telechargements.ps1` : trie les fichiers et consigne les déplacements.
- `Annuler-TriTelechargements.ps1` : liste les lots et restaure les fichiers à la racine.
- `Register-ScheduledTask.txt` : exemple d'enregistrement d'une tâche planifiée hebdomadaire.

## Prérequis

- Windows PowerShell avec les cmdlets du Planificateur de tâches pour l'enregistrement de la tâche planifiée.
- Les scripts peuvent être lancés manuellement avec PowerShell.
- Le chemin de script indiqué dans `Register-ScheduledTask.txt` est actuellement `C:\Scripts\Trier-Telechargements.ps1`; l'adapter à l'emplacement réel avant d'enregistrer la tâche.

## Limites et vérifications

- Le tri réel déplace les fichiers. Toujours examiner d'abord le résultat de `-WhatIf`.
- Ne pas tester sur le vrai dossier Téléchargements : utiliser un dossier temporaire contenant uniquement des fichiers factices.
- L'annulation dépend de la présence du journal `historique_tri.log` et des fichiers déplacés qu'il référence.
- En cas de collision lors de la restauration, un suffixe `_restaure_N` est utilisé plutôt que d'écraser un fichier.
- `Register-ScheduledTask.txt` utilise `-ExecutionPolicy Bypass` et masque la fenêtre PowerShell; comprendre et adapter ses paramètres avant exécution.
- Le script de tri inspecte uniquement les fichiers directement à la racine du dossier cible, sans récursivité.
