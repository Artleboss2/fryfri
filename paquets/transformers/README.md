# transformers

Tokenizers, attention et petits encodeurs de textes en **Frython pur**, inspiré de `Hugging Face Transformers`.

> **Projet non officiel.** Ce paquet a été écrit par Arthur Godart (@Artleboss2). Il n'est ni publié, ni approuvé par Hugging Face ou par le projet Transformers officiel, et il ne provient pas de son dépôt. « Hugging Face » et « Transformers » appartiennent à leurs propriétaires respectifs. C'est une réimplémentation pédagogique en Frython, sans dépendance externe, sans téléchargement de modèles pré-entraînés et prévue pour de petits exemples.

## Fonctions

| Élément | Rôle |
|---|---|
| `Tokenizer(taille_vocab, minuscules)` | Tokenizer BPE au niveau des mots ; jetons spéciaux `<pad>`, `<unk>`, `<bos>`, `<eos>` (identifiants 0 à 3). |
| `tokenizer.entrainer(textes)` | Apprend le vocabulaire et les fusions de paires les plus fréquentes. |
| `tokenizer.tokeniser(texte)`, `encoder(texte, ajouter_speciaux)`, `decoder(identifiants, retirer_speciaux)` | Découpe en jetons, conversion en identifiants et retour au texte. |
| `tokenizer.taille()`, `vocabulaire()`, `fusions_apprises()` | Taille du vocabulaire, jetons triés par identifiant, fusions apprises. |
| `entrainer_tokenizer(textes, taille_vocab, minuscules)` | Crée et entraîne un tokenizer en un appel. |
| `encodage_positionnel(longueur_max, dimension)` | Encodage sinusoïdal des positions. |
| `softmax_lignes(scores)`, `masque_causal(longueur_max)` | Softmax par ligne et masque triangulaire des positions futures. |
| `poids_attention(q, k, masque)`, `attention(q, k, v, masque)` | Attention à produit scalaire `softmax(q·kᵀ / √d) × v`. |
| `normalisation_couche(x, epsilon, gamma, beta)` | Normalisation de couche par ligne (moyenne 0, variance 1). |
| `poids_bloc(dimension, graine, facteur)` | Matrices de poids d'un bloc d'encodeur (attention, réseau avant, biais). |
| `attention_multi_tetes(x, poids, tetes, masque)` | Attention à plusieurs têtes avec projections `q`, `k`, `v`, `o`. |
| `bloc_encodeur(x, poids, tetes, masque)` | Attention résiduelle, normalisation, réseau avant ReLU, normalisation. |
| `ModeleTexte(tokenizer, dimension, tetes, blocs, graine)` | Plongements, positions et blocs ; `vecteurs(texte)`, `representer(texte)`, `similarite(a, b)`, `proches(texte, candidats, nombre)`. |
| `ClasseurTexte(modele, classes, graine)` | Tête linéaire entraînable sur les vecteurs du modèle ; `entrainer(textes, etiquettes, iterations, taux)`, `probabilites(texte)`, `predire(texte)`, `exactitude(textes, etiquettes)`. |

## Exemple

```frython
importer transformers

tokenizer = transformers.Tokenizer(80)
tokenizer.entrainer(["le chat dort", "le chien dort", "la pomme est rouge"])
identifiants = tokenizer.encoder("le chat dort", Vrai)
afficher(identifiants, tokenizer.decoder(identifiants))

modele = transformers.ModeleTexte(tokenizer, 8, 2, 1, 42)
afficher(modele.similarite("le chat dort", "le chat dort"))
```

Les représentations du `ModeleTexte` viennent de poids pseudo-aléatoires reproductibles (aucun modèle pré-entraîné) ; `ClasseurTexte` n'entraîne que sa tête linéaire sur ces représentations.

## Licence

MIT.
