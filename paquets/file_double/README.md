# file_double

File à deux extrémités (deque) à tampon circulaire, ajouts et retraits en O(1), inspiré de `collections.deque`.

## Installation

```bash
fryfri --installer file_double
```

Puis, dans un programme Frython :

```python
importer file_double
```

## API

- `FileDouble(elements=Rien, maxlen=Rien)` : file doublement terminée.
  - `ajouter(valeur)`, `ajouter_gauche(valeur)`, `retirer()`, `retirer_gauche()`.
  - `sommet_droite()`, `sommet_gauche()`, `obtenir(indice)`, `modifier(indice, valeur)`.
  - `rotationner(pas=1)` : rotation en place en O(n) par triple inversion, positive vers la droite.
  - `etendre(elements)`, `etendre_gauche(elements)`, `inverser()`, `contient(valeur)`, `compter(valeur)`.
  - `liste()`, `taille()`, `est_vide()`, `vider()`, `copier()`.

Avec `maxlen`, les éléments les plus anciens sont retirés automatiquement quand la file est pleine. Le tampon circulaire s'agrandit par doublement.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
