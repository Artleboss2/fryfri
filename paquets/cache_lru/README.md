# cache_lru

Cache en mémoire à éviction LRU (least recently used) et mémorisation de fonctions.

## Installation

```bash
fryfri --installer cache_lru
```

Puis, dans un programme Frython :

```python
importer cache_lru
```

## API

- `CacheLRU(capacite=128)` : cache de capacité strictement positive.
  - `ranger(cle, valeur)` : range une valeur ; la clé devient la plus récemment utilisée.
  - `obtenir(cle)` : renvoie la valeur ou lève `ErreurValeur` si la clé est absente.
  - `obtenir_ou(cle, defaut=Rien)` : renvoie la valeur ou `defaut`.
  - `contient(cle)`, `taille()`, `est_vide()`, `cles()`, `instantane()`.
  - `retirer(cle)` : renvoie `Vrai` si la clé existait, sinon `Faux`.
  - `vider()` : efface les entrées sans remettre les compteurs à zéro.
  - `statistiques()` : `capacite`, `taille`, `succes`, `manques`, `evictions`, `rangements`, `taux_succes`.
- `memoise(fonction, capacite=128)` : renvoie une fonction qui mémorise ses résultats.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
