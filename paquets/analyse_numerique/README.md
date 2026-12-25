# analyse_numerique

Intégration, recherche de racines, interpolation et ajustement en **Frython pur**, inspiré de `scipy`.
Aucune dépendance externe : les fonctions acceptent des fonctions Frython (`def` ou `lambda`) et des listes de nombres.

## Fonctions

| Fonction | Rôle |
|---|---|
| `trapezes(fonction, a, b, n)` | Intégrale approchée par les trapèzes. |
| `simpson(fonction, a, b, n)` | Intégrale approchée par Simpson (`n` pair). |
| `derivee(fonction, x, pas)` / `derivee_seconde(fonction, x, pas)` | Dérivées approchées par différences centrées. |
| `dichotomie(fonction, a, b, tolerance, iterations_max)` / `bissection(...)` | Zéro sur `[a, b]` par dichotomie. |
| `newton(fonction, derivee_fonction, x0, tolerance, iterations_max)` | Zéro par Newton-Raphson. |
| `point_fixe(fonction, x0, tolerance, iterations_max)` | Point fixe `x = fonction(x)`. |
| `interpolation_lineaire(xs, ys, x)` | Interpolation linéaire entre points. |
| `integrale_table(xs, ys)` | Intégrale d'une table de points (trapèzes). |
| `moindres_carres(xs, ys)` | Droite d'ajustement `{"pente", "ordonnee"}`. |
| `polynome_evaluer(coefficients, x)` | Évalue un polynôme (degré décroissant). |
| `polynome_derivee(coefficients)` | Coefficients du polynôme dérivé. |
| `moyenne_mobile(valeurs, fenetre)` | Moyenne glissante. |
| `ecart_type(valeurs)` | Écart-type de population. |

## Exemple

```frython
importer analyse_numerique

afficher(analyse_numerique.simpson(lambda x: x * x, 0, 3, 1000))
afficher(analyse_numerique.newton(lambda x: x * x - 2, lambda x: 2 * x, 1.0))
afficher(analyse_numerique.moindres_carres([1, 2, 3], [3, 5, 7]))
```

## Licence

MIT.
