# apprentissage

Apprentissage automatique classique en **Frython pur**, inspiré de `scikit-learn`.
Aucune dépendance externe : k plus proches voisins, k-moyennes, régression linéaire, évaluation.

## Fonctions

| Fonction | Rôle |
|---|---|
| `distance_euclidienne(a, b)` / `distance_manhattan(a, b)` | Distances entre deux points. |
| `plus_proches_voisins(exemples, etiquettes, requete, k, metrique)` | k voisins triés par distance (`"euclidienne"` ou `"manhattan"`). |
| `classer_knn(exemples, etiquettes, requete, k, metrique)` | Classification par vote majoritaire. |
| `regression_knn(exemples, cibles, requete, k, metrique)` | Moyenne des cibles des k voisins. |
| `centroides(points, k, iterations_max)` | K-moyennes : `{"centroides", "affectations", "iterations"}`. |
| `entrainer_lineaire(xs, ys)` / `predire_lineaire(modele, x)` | Régression linéaire par moindres carrés. |
| `erreur_quadratique_moyenne(reelles, predites)` | Erreur quadratique moyenne. |
| `matrice_confusion(reelles, predites, etiquettes)` | Comptes `vraie → prédite → nombre`. |
| `exactitude(reelles, predites)` | Proportion de prédictions exactes. |
| `precision_rappel(reelles, predites, etiquette)` | `{"precision", "rappel", "f1"}`. |
| `normaliser_colonnes(points)` | Centre et réduit chaque colonne (moyenne 0, écart-type 1). |
| `diviser_train_test(exemples, etiquettes, proportion_test, graine)` | Partage reproductible entraînement / test. |

## Exemple

```frython
importer apprentissage

exemples = [[1, 1], [1, 2], [8, 8], [9, 8]]
etiquettes = ["A", "A", "B", "B"]
afficher(apprentissage.classer_knn(exemples, etiquettes, [2, 2], 3))
modele = apprentissage.entrainer_lineaire([1, 2, 3], [3, 5, 7])
afficher(apprentissage.predire_lineaire(modele, 4))
```

## Licence

MIT.
