# compteurs

Multiensembles, fréquences et classements, inspiré de `collections.Counter`.

## Installation

```bash
fryfri --installer compteurs
```

Puis, dans un programme Frython :

```python
importer compteurs
```

## API

- `Compteur(elements=Rien)` : multiensemble.
  - `ajouter(element, quantite=1)`, `retirer(element, quantite=1)`, `compter(element)`, `obtenir(element, defaut=0)`.
  - `mettre_a_jour(elements)`, `soustraire(autre)`, `total()`, `taille()`, `est_vide()`, `copier()`, `vider()`.
  - `plus_communs(n=Rien)`, `moins_communs(n=1)`, `elements()`, `cles()`, `valeurs()`, `paires()`.
  - `union(autre)`, `intersection(autre)`, `addition(autre)`, `soustraction(autre)`.
- `compter(elements)`, `plus_communs(elements, n=3)`, `frequences(elements)`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
