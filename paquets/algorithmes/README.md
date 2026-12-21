# algorithmes

Tris, recherches, arithmétique (PGCD, PPCM, primalité, crible) et Fibonacci.

## Installation

```bash
fryfri --installer algorithmes
```

Puis, dans un programme Frython :

```python
importer algorithmes
```

## API

Sous-modules : `tris`, `recherche`, `nombres`.

- `tri_insertion`, `tri_bulles`, `tri_selection`, `tri_fusion`, `tri_rapide`
- `recherche_lineaire`, `recherche_dichotomique`, `compter_occurrences`, `indice_maximum`, `sous_tableau_maximum`, `indices_pairs`
- `pgcd`, `ppcm`, `est_premier`, `crible_eratosthene`, `decomposition_premiers`, `diviseurs`, `suite_fibonacci`

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
