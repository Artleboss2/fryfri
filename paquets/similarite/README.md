# similarite

Distances et similarités entre chaînes : Levenshtein bit-parallèle, Damerau-Levenshtein, Jaro-Winkler, n-grammes, Soundex, inspiré de `rapidfuzz`, `textdistance` et `jellyfish`.

## Installation

```bash
fryfri --installer similarite
```

Puis, dans un programme Frython :

```python
importer similarite
```

## API

- `levenshtein(a, b)` : distance d'édition par l'algorithme bit-parallèle de Myers, en O(longueur du texte).
- `damerau_levenshtein(a, b)` : distance avec transpositions voisines.
- `hamming(a, b)`, `ratio(a, b)`.
- `jaro(a, b)`, `jaro_winkler(a, b, prefixe_max=4, facteur=0.1)`.
- `dice(a, b, taille=2)`, `jaccard(a, b, taille=2)`, `cosine(a, b, taille=2)` : n-grammes.
- `soundex(texte)` : code phonétique 4 caractères.
- `proches(terme, candidats, nombre=5, seuil=0.6)` : classement par similarité.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
