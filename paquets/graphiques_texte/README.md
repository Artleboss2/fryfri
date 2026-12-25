# graphiques_texte

Graphiques en texte pour le terminal, en **Frython pur**, inspirés de `matplotlib`.
Aucune dépendance externe : toutes les fonctions renvoient des chaînes prêtes à afficher.

## Fonctions

| Fonction | Rôle |
|---|---|
| `barres_horizontales(donnees, largeur, caractere)` | Barres horizontales alignées depuis un dictionnaire ou une liste de couples. |
| `barres_verticales(donnees, hauteur, caractere)` | Barres verticales avec étiquettes centrées. |
| `sparkline(valeurs, caracteres)` | Mini-courbe sur une ligne (`▁▂▃▄▅▆▇█` par défaut). |
| `courbe(valeurs, largeur, hauteur, caractere)` | Courbe sur grille avec axe vertical. |
| `nuage_points(points, largeur, hauteur, caractere)` | Nuage de points `(x, y)` normalisé. |
| `histogramme(valeurs, bacs, largeur, caractere)` | Histogramme par intervalles de valeurs. |
| `resume_serie(valeurs)` | Dictionnaire nombre, minimum, maximum, moyenne, total. |

Les valeurs négatives ne sont pas prises en charge par les barres et les histogrammes (erreur `ErreurValeur`).

## Exemple

```frython
importer graphiques_texte

afficher(graphiques_texte.barres_horizontales({"janvier": 120, "février": 80}, 24))
afficher(graphiques_texte.sparkline([1, 3, 2, 5, 4]))
afficher(graphiques_texte.histogramme([1, 2, 2, 3, 4, 5], 4))
```

## Licence

MIT.
