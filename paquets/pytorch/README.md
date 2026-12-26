# pytorch

Tenseurs, différentiation automatique et petits réseaux de neurones en **Frython pur**, inspiré de `PyTorch`.

> **Projet non officiel.** Ce paquet a été écrit par Arthur Godart (@Artleboss2). Il n'est ni publié, ni approuvé par le projet PyTorch officiel, et il ne provient pas de son dépôt. « PyTorch » appartient à ses propriétaires respectifs. C'est une réimplémentation pédagogique en Frython, sans dépendance externe, prévue pour de petits exemples et non pour de grands modèles.

## Fonctions

| Fonction | Rôle |
|---|---|
| `Tenseur(donnees, requires_grad)` / `tenseur(...)` | Crée un tenseur : matrice de nombres (liste de lignes) avec gradient optionnel. |
| `zeros(lignes, colonnes, requires_grad)`, `uns(...)`, `aleatoire(lignes, colonnes, graine, echelle, requires_grad)` | Création de tenseurs, aléatoire reproductible. |
| `forme(tenseur)`, `vers_liste(tenseur)`, `detacher(tenseur)`, `effacer_grad(tenseur)` | Forme, copie des nombres, copie sans gradient, remise à zéro du gradient. |
| `ajouter(a, b)`, `soustraire(a, b)`, `multiplier(a, b)` | Opérations élément par élément, avec diffusion des formes et nombres acceptés. |
| `produit_matriciel(a, b)`, `transposee(a)` | Produit matriciel et transposée. |
| `somme(a)`, `moyenne(a)`, `relu(a)` | Réduction en tenseur 1 × 1 et activation ReLU. |
| `softmax(a)`, `log_softmax(a)` | Softmax et logarithme de softmax stables sur chaque ligne. |
| `entropie_croisee(logits, cibles, reduction)` | Perte d'entropie croisée pour une classification (moyenne ou somme). |
| `retropropager(tenseur)` | Calcule les gradients de tous les tenseurs avec `requires_grad=Vrai`. |
| `Lineaire(entrees, sorties, graine, biais, initialisation)` | Couche affine `entrée × poids + biais`, initialisation `he` ou `xavier`. |
| `ReLU()`, `Sequence(couches)` | Activation ReLU et enchaînement de couches. |
| `SGD(parametres, taux, momentum, poids_nul)` | Descente de gradient avec momentum et pénalité L2 ; méthodes `zero_grad()` et `pas()`. |
| `entrainer(modele, entrees, cibles, epochs, taux, momentum, poids_nul)` | Boucle d'entraînement par entropie croisée ; renvoie `{"pertes", "optimiseur"}`. |
| `probabilites(modele, entrees)`, `predire(modele, entrees)`, `exactitude(modele, entrees, cibles)` | Probabilités par classe, classes prédites et exactitude. |
| `encoder_etiquettes(etiquettes)` | Convertit des étiquettes en indices triés : `{"indices", "classes"}`. |

## Exemple

```frython
importer pytorch

x = pytorch.Tenseur([[2.0, -1.0], [4.0, 3.0]], Vrai)
perte = pytorch.moyenne(pytorch.multiplier(x, x))
pytorch.retropropager(perte)
afficher(x["grad"])   # [[1.0, -0.5], [2.0, 1.5]]

reseau = pytorch.Sequence([
    pytorch.Lineaire(2, 8, graine=3),
    pytorch.ReLU(),
    pytorch.Lineaire(8, 2, graine=17),
])
pytorch.entrainer(reseau, [[0.0, 0.0], [0.0, 1.0], [1.0, 0.0], [1.0, 1.0]], [0, 1, 1, 0], 600, 0.4, 0.9)
afficher(pytorch.predire(reseau, [[0.0, 0.0], [1.0, 1.0]]))
```

Un tenseur est une matrice : `requires_grad=Vrai` active le calcul des gradients, stockés dans `tenseur["grad"]` (liste de lignes). Les gradients des tenseurs feuilles s'accumulent jusqu'à `effacer_grad` ou `optimiseur.zero_grad()` ; ceux des tenseurs intermédiaires sont recalculés à chaque appel de `retropropager`.

## Licence

MIT.
