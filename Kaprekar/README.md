# Constante de Kaprekar

## Objectif

Illustrer le processus de Kaprekar : trier les chiffres d'un nombre dans les deux ordres, soustraire le plus petit arrangement du plus grand, puis répéter l'opération.

## Fonctionnalités

- Choix d'une longueur de 2 à 10 chiffres.
- Ajout de zéros initiaux pour conserver la longueur sélectionnée.
- Vérification de l'entrée et refus des nombres dont tous les chiffres sont identiques.
- Affichage des opérations successives et mise en évidence d'une constante reconnue.
- Limite de 100 itérations pour éviter une boucle sans fin.

## Utilisation

1. Ouvrir `index.html` dans un navigateur.
2. Choisir le nombre de chiffres.
3. Saisir un nombre et sélectionner **Calculer**.
4. Lire les étapes affichées.

Exemples de constantes reconnues par l'application : 495 pour 3 chiffres, 6174 pour 4 chiffres et 53955 ou 59994 pour 5 chiffres.

## Fichiers principaux

- `index.html` : interface et choix du nombre de chiffres.
- `script.js` : validation, calcul des itérations et affichage des résultats.
- `styles.css` : présentation de la page.

## Prérequis

Un navigateur web récent avec JavaScript activé. Aucun serveur ni dépendance externe n'est requis; la page peut être ouverte directement depuis le système de fichiers.

## Tests

Les tests de non-régression utilisent le runner intégré à Node.js 20 ou plus récent et ne nécessitent aucune dépendance supplémentaire. Node.js est requis uniquement pour lancer les tests; l'application web reste ouvrable directement. Depuis la racine du dépôt, exécuter :

```powershell
node --test Kaprekar/tests/kaprekar.test.js
```

Ils couvrent des constantes représentatives, les zéros initiaux, la validation des entrées, la limite d'itérations et l'affichage d'une constante fournie dès le départ.

## Limites et vérifications

- L'application prend en charge les longueurs proposées dans l'interface, de 2 à 10 chiffres.
- Les nombres formés uniquement de chiffres identiques sont refusés.
- Si aucune constante répertoriée n'est atteinte en 100 itérations, l'application affiche un message d'erreur.
- Les tests automatisés couvrent quelques cas fixes; ils ne remplacent pas une vérification navigateur de l'interface.
