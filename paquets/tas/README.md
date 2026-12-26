# tas

Files de priorité binaires et sélections des k plus grands ou plus petits éléments, inspiré de `heapq`.

## Installation

```bash
fryfri --installer tas
```

Puis, dans un programme Frython :

```python
importer tas
```

## API

- `Tas(elements=Rien, maximum=Faux)` : tas min (ou max avec `maximum=Vrai`).
  - `ajouter(valeur)`, `extraire()`, `sommet()`, `taille()`, `est_vide()`, `vider()`.
  - `remplacer(valeur)` : remplace le sommet en O(log n).
  - `ajouter_extraire(valeur)` : ajoute puis extrait le sommet en une opération.
  - `tasifier()`, `copier()`, `elements_tries()`.
- `tasifier(elements)`, `tri_tas(elements, inverse=Faux)`.
- `n_plus_grands(elements, n)`, `n_plus_petits(elements, n)` : tas de taille n, O(N log n).
- `fusionner(listes)` : fusion k listes triées en O(N log k).

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
