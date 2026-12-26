# collections_triees

Listes, ensembles et dictionnaires triés par blocs, inspiré de `sortedcontainers`.

## Installation

```bash
fryfri --installer collections_triees
```

Puis, dans un programme Frython :

```python
importer collections_triees
```

## API

- `ListeTriee(elements=Rien, taille_bloc=512)` : liste triée avec doublons.
  - `ajouter(valeur)`, `etendre(elements)`, `retirer(valeur)`, `extraire(indice)`, `obtenir(indice)`.
  - `indice(valeur)`, `indice_gauche(valeur)`, `indice_droite(valeur)`, `compter(valeur)`, `contient(valeur)`.
  - `tranche(debut, fin)`, `plage(bas, haut, bas_inclus=Vrai, haut_inclus=Faux)`, `elements()`.
  - `taille()`, `est_vide()`, `vider()`, `construire(elements)`, `copier()`.
- `EnsembleTrie(elements=Rien)` : `ajouter`, `retirer`, `contient`, `elements`, `plage`, `union`, `intersection`, `taille`.
- `DictionnaireTrie(donnees=Rien)` : `ranger`, `obtenir`, `contient`, `retirer`, `cles`, `elements`, `plage_cles`, `taille`.

Les blocs évitent de décaler toute la liste à chaque insertion. Le découpage garde des blocs de taille proche de `taille_bloc`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
