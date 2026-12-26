# arbre_prefixes

Arbre de préfixes (trie) pour recherche, autocomplétion et plus long préfixe, inspiré de `pygtrie`.

## Installation

```bash
fryfri --installer arbre_prefixes
```

Puis, dans un programme Frython :

```python
importer arbre_prefixes
```

## API

- `ArbrePrefixes(entrees=Rien)` : dictionnaire clé -> valeur pour un trie, ou liste de clés.
  - `ranger(cle, valeur=Rien)`, `obtenir(cle, defaut=Rien)`, `contient(cle)`, `retirer(cle)`.
  - `plus_long_prefixe(cle)` : renvoie `(prefixe, valeur)` ou `Rien`.
  - `cles_prefixe(prefixe="", limite=Rien)`, `completer(prefixe, limite=Rien)` : clés triées qui commencent par le préfixe.
  - `cles()`, `elements()`, `compter_prefixe(prefixe)`, `taille()`, `est_vide()`, `vider()`.

`ranger`, `obtenir` et `retirer` coûtent O(longueur de la clé). La complétion ne parcourt que la branche utile, avec une pile itérative sans reconstruire les préfixes. Sur un petit ensemble et un préfixe très large, un filtrage linéaire de liste peut être concurrentiel ; l'arbre est surtout avantageux pour les préfixes sélectifs et les grands volumes.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
