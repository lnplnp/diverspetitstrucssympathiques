# Le tour des centaines

## Objectif

Apprendre à multiplier mentalement deux nombres proches de 100 en décomposant leurs écarts à 100.

## Fonctionnalités

- **Démonstrateur** : décompose le calcul en étapes et affiche les écarts, leur produit, l'opération croisée et l'assemblage du résultat.
- **Entraînement** : génère des questions, suit le score et la précision, et permet de consulter une solution détaillée.
- **Théorie** : présente l'identité algébrique et des explications sur les cas particuliers.
- Le démonstrateur accepte des facteurs de 50 à 150.

## Utilisation

1. Ouvrir `index.html` dans un navigateur.
2. Dans le démonstrateur, saisir deux nombres ou choisir un exemple.
3. Utiliser les onglets **Entraînement** et **Théorie** pour s'exercer ou consulter les explications.

Exemples de calculs : 88 × 96 = 8448, 107 × 108 = 11556 et 104 × 96 = 9984.

## Fichiers principaux

- `index.html` : contient l'interface, les styles et la logique JavaScript de l'application.

## Prérequis

Un navigateur web récent avec JavaScript activé. La page s'ouvre directement, sans compilation. Elle charge Tailwind CSS, Font Awesome et les polices depuis des CDN; une connexion Internet est donc nécessaire pour obtenir l'affichage complet avec ces ressources.

## Limites et vérifications

- Les facteurs du démonstrateur sont prévus entre 50 et 150.
- Vérifier les facteurs tous deux inférieurs à 100, tous deux supérieurs à 100 et situés de part et d'autre de 100.
- Vérifier notamment le remplissage de la partie droite sur deux chiffres, les retenues et les produits d'écarts négatifs.
- Aucun outil de test automatisé dédié n'est défini dans le projet à ce jour.
