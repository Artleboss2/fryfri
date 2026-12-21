# tableau_texte

Tableaux alignés en texte, inspirés de `tabulate`, écrits en **Frython pur**.
Aucune dépendance, aucun appel Python.

## Fonctions

| Fonction | Rôle |
|---|---|
| `formater(lignes, entetes=Rien, bordures="unicode", alignements=Rien)` | Formate une liste de listes ou de dictionnaires. |
| `formater_markdown(lignes, entetes=Rien, alignements=Rien)` | Tableau Markdown. |
| `formater_dictionnaire(donnees, bordures="unicode")` | Tableau à deux colonnes Clé/Valeur. |
| `largeurs_colonnes(lignes, entetes=Rien)` | Largeur maximale de chaque colonne. |
| `tronquer_texte(texte, largeur, suffixe="…")` | Tronque proprement une cellule. |
| `extraire_colonnes(lignes, entetes, colonnes)` | Extrait des colonnes par nom ou indice. |

## Options

- `entetes` : `Rien` (aucun en-tête), `Vrai` (la première ligne est l'en-tête), ou une liste de titres.
- `bordures` : `unicode` (par défaut), `simple` (ASCII), `markdown`, `compact`.
- `alignements` : `"gauche"`, `"droite"`, `"centre"`, ou une liste par colonne.

## Exemple

```frython
importer tableau_texte

lignes = [
    {"nom": "Alice", "age": 30, "ville": "Québec"},
    {"nom": "Bob", "age": 25, "ville": "Montréal"}
]
afficher(tableau_texte.formater(lignes, alignements=["gauche", "droite", "gauche"]))
afficher(tableau_texte.formater_markdown(lignes))
```
