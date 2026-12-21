# structures

Structures de données classiques : pile, file et liste chaînée.

## Installation

```bash
fryfri --installer structures
```

Puis, dans un programme Frython :

```python
importer structures
```

## API

Sous-modules : `pile`, `file`, `liste_chainee`.

- `Pile` : `empiler`, `depiler`, `sommet`, `est_vide`, `taille`, `vider`, `vers_liste`
- `File` : `enfiler`, `defiler`, `tete`, `est_vide`, `taille`, `vider`, `vers_liste`
- `ListeChainee` : `ajouter`, `ajouter_fin`, `retirer`, `contient`, `longueur`, `inverser`, `vers_liste`

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
