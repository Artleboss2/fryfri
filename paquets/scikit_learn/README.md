# scikit_learn

Apprentissage automatique classique en **Frython pur**, inspiré de `scikit-learn`.

> **Projet non officiel.** Ce paquet a été écrit par Arthur Godart (@Artleboss2). Il n'est ni publié, ni approuvé par le projet scikit-learn officiel, et il ne provient pas de son dépôt. « scikit-learn » appartient à ses propriétaires respectifs. C'est une réimplémentation pédagogique en Frython, sans dépendance externe, prévue pour de petits jeux de données.

## Modèles

| Classe | Rôle |
|---|---|
| `Normaliseur()` | Centre et réduit chaque colonne ; `ajuster(x)`, `transformer(x)`, `ajuster_transformer(x)`. |
| `KPlusProchesVoisins(n_voisins, metrique)` | Vote majoritaire des k plus proches voisins (`euclidienne` ou `manhattan`) ; `ajuster`, `predire`, `score`. |
| `NaifBayesMultinomial(alpha)` | Bayes naïf multinomial pour valeurs positives ou nulles ; `ajuster`, `predire`, `score`. |
| `ArbreDecision(profondeur_max, min_elements, min_gain)` | Arbre CART de classification (indice de Gini) ; `ajuster`, `predire`, `score`, `profondeur`. |
| `ForetAleatoire(n_arbres, profondeur_max, graine, proportion)` | Forêt d'arbres sur tirages bootstrap reproductibles ; `ajuster`, `predire`, `score`. |
| `RegressionLineaire()` | Moindres carrés ordinaires par équations normales ; `ajuster`, `predire`, `score` (R²). |
| `RegressionLogistique(taux, iterations, graine)` | Régression logistique multiclasse par descente de gradient ; `ajuster`, `probabilites`, `predire`, `score`. |
| `KMeans(n_clusters, iterations_max, graine)` | K-moyennes à initialisation déterministe ; `ajuster`, `predire`, attributs `centres`, `etiquettes_`, `inertie`. |
| `Pipeline(etapes)` | Enchaîne des transformateurs (`ajuster_transformer`, `transformer`) puis un modèle final ; `ajuster`, `predire`, `score`. |

## Mesures et outils

| Fonction | Rôle |
|---|---|
| `exactitude_score(y_vrai, y_predit)` | Proportion de prédictions exactes. |
| `matrice_confusion(y_vrai, y_predit, etiquettes)` | Table `vrai → prédit → nombre`. |
| `precision_score`, `rappel_score`, `f1_score` | Précision, rappel et F1 ; `etiquette`, `moyenne="binaire"`, `"macro"` ou `"micro"`. |
| `erreur_quadratique_moyenne(y_vrai, y_predit)`, `r2_score(y_vrai, y_predit)` | Mesures de régression. |
| `diviser_apprentissage_test(x, y, proportion_test, graine, stratifier)` | Partage reproductible en apprentissage et test. |
| `valider_croisee(fabrique, x, y, plis, graine, metrique)` | Validation croisée k-plis ; `fabrique()` crée un modèle neuf ; `metrique` : `exactitude`, `r2` ou `eqm`. |

## Exemple

```frython
importer scikit_learn

x = [[0.0, 0.0], [0.2, 0.1], [0.9, 0.8], [1.0, 1.0]]
y = ["A", "A", "B", "B"]
arbre = scikit_learn.ArbreDecision(profondeur_max=3)
arbre.ajuster(x, y)
afficher(arbre.predire([[0.1, 0.1], [0.8, 0.9]]))

pipeline = scikit_learn.Pipeline([scikit_learn.Normaliseur(), scikit_learn.RegressionLogistique()])
pipeline.ajuster(x, y)
afficher(pipeline.score(x, y))
```

## Licence

MIT.
