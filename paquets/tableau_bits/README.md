# tableau_bits

Tableaux de bits compacts par mots de 32 bits, pour ensembles d'entiers ou drapeaux, inspiré de `bitarray` et `bitset`.

## Installation

```bash
fryfri --installer tableau_bits
```

Puis, dans un programme Frython :

```python
importer tableau_bits
```

## API

- `TableauBits(taille=0, initial=Rien)` : crée un tableau de `taille` bits (zéro par défaut) ; `initial` accepte un texte de `0`/`1` ou une liste de booléens.
- `t.taille()`, `t.obtenir(i)`, `t.definir(i, valeur=Vrai)`, `t.basculer(i)`, `t.vider()`, `t.copier()`.
- `t.compter()` : nombre de bits à 1, par mots de 32 bits et une table de 256 entrées (8 bits par étape).
- `t.intersection(a)`, `t.union(a)`, `t.difference_symetrique(a)`, `t.difference(a)`, `t.inverser()` : opérations bit à bit vectorisées (32 bits par étape).
- `t.positions(valeur=Vrai)`, `t.premier(valeur=Vrai)`, `t.vers_chaine()`.
- `depuis_chaine(texte)` : construit un tableau depuis un texte de `0` et de `1`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
