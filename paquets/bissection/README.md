# bissection

Recherche dichotomique, insertion et extraction par plage dans une liste triée, inspiré de `bisect`.

## Installation

```bash
fryfri --installer bissection
```

Puis, dans un programme Frython :

```python
importer bissection
```

## API

- `indice_gauche(liste, valeur, debut=0, fin=Rien)`, `indice_droite(...)`.
- `recherche(liste, valeur)` : indice ou -1 ; `contient(liste, valeur)` : booléen en O(log n).
- `inserer(liste, valeur)`, `inserer_gauche`, `inserer_droite`.
- `plage(liste, bas, haut, bas_inclus=Vrai, haut_inclus=Faux)`, `extraire_plage`, `compter_plage`.
- `premier_superieur(liste, valeur)`, `dernier_inferieur(liste, valeur)`.
- `fusionner(liste_a, liste_b)` : fusion linéaire de deux listes triées.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
