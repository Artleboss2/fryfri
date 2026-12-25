# matrices

Calcul matriciel et algèbre linéaire en **Frython pur**, inspiré de `numpy`.
Aucune dépendance externe : les matrices sont des listes de listes de nombres.

## Fonctions

| Fonction | Rôle |
|---|---|
| `dimensions(m)` | Couple `(lignes, colonnes)` avec contrôle de régularité. |
| `zeros(l, c)`, `uns(l, c)`, `identite(n)`, `diagonale(valeurs)` | Constructions courantes. |
| `copier(m)` | Copie indépendante. |
| `additionner(a, b)`, `soustraire(a, b)`, `multiplier_scalaire(a, k)` | Opérations élémentaires. |
| `multiplier(a, b)` | Produit matriciel. |
| `transposer(m)`, `trace(m)` | Transposée et trace. |
| `determinant(m)` | Déterminant par élimination de Gauss avec pivot partiel. |
| `mineur(m, i, j)`, `cofacteur(m, i, j)` | Mineur et cofacteur. |
| `inverse(m)` | Inverse par Gauss-Jordan (erreur si matrice singulière). |
| `resoudre(a, b)` | Résout le système linéaire `a·x = b`. |
| `puissance(m, n)` | Puissance entière d'une matrice carrée. |
| `appliquer(a, v)` | Produit matrice par vecteur colonne. |
| `produit_scalaire(u, v)`, `norme(v)` | Produits scalaires et norme euclidienne. |
| `somme_ligne(m, i)`, `somme_colonne(m, j)` | Sommes de ligne ou de colonne. |
| `est_carree(m)`, `est_symetrique(m)`, `est_egale(a, b, tolerance)` | Tests. |
| `presque_egal(a, b, tolerance)` | Comparaison de nombres avec tolérance. |
| `arrondir_matrice(m, decimales)`, `formater(m, decimales, largeur)` | Arrondi et texte aligné. |

## Exemple

```frython
importer matrices

a = [[2, 1], [1, 3]]
afficher(matrices.determinant(a))
afficher(matrices.formater(matrices.inverse(a), 3))
afficher(matrices.resoudre(a, [5, 10]))
```

## Licence

MIT.
