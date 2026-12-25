# tableaux_donnees

Manipulation de tableaux de données en **Frython pur**, inspirée de `pandas`.
Aucune dépendance externe : un tableau est une liste de dictionnaires (une ligne = un dictionnaire, les clés sont les colonnes).

## Fonctions

| Fonction | Rôle |
|---|---|
| `colonnes(table)` | Noms de colonnes dans leur ordre d'apparition. |
| `tete(table, n)` / `queue(table, n)` | Premières ou dernières lignes. |
| `selectionner(table, noms)` / `retirer_colonnes(table, noms)` | Choisir ou retirer des colonnes. |
| `renommer_colonne(table, ancien, nouveau)` | Renomme une colonne. |
| `ajouter_colonne(table, nom, valeur)` | Ajoute une colonne constante ou calculée par une fonction. |
| `filtrer(table, colonne, valeur)` | Garde les lignes égales à `valeur`, ou validant une fonction. |
| `filtrer_fonction(table, fonction)` | Garde les lignes pour lesquelles la fonction renvoie vrai. |
| `trier_par(table, colonne, inverse)` | Trie les lignes selon une colonne. |
| `grouper_par(table, colonne)` | Dictionnaire valeur → lignes. |
| `compter_valeurs(table, colonne)` / `unique(table, colonne)` | Comptages et valeurs distinctes. |
| `somme_colonne`, `moyenne_colonne`, `minimum_colonne`, `maximum_colonne` | Agrégats numériques. |
| `resumer(table, colonne, operation)` | Agrégat : `somme`, `moyenne`, `minimum`, `maximum`, `nombre`. |
| `resumer_groupe(table, cle, colonne, operation)` | Agrégat par groupe. |
| `statistiques(table, colonne)` | Dictionnaire nombre, somme, moyenne, minimum, maximum. |
| `joindre(gauche, droite, cle, suffixe)` | Jointure interne sur une colonne commune. |
| `pivoter(table, cle_ligne, cle_colonne, cle_valeur, operation)` | Tableau croisé. |
| `formater(table, colonnes_choisies)` | Texte aligné avec en-tête. |

## Exemple

```frython
importer tableaux_donnees

ventes = [
    {"ville": "Paris", "mois": "janvier", "montant": 120},
    {"ville": "Lyon", "mois": "janvier", "montant": 80}
]
afficher(tableaux_donnees.resumer_groupe(ventes, "ville", "montant", "somme"))
afficher(tableaux_donnees.formater(ventes))
```

## Licence

MIT.
