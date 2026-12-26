# iterateurs

Combinaisons, permutations, fenêtres glissantes, chaînage et groupement, inspiré de `itertools` et `more-itertools`.

## Installation

```bash
fryfri --installer iterateurs
```

Puis, dans un programme Frython :

```python
importer iterateurs
```

## API

- `enchainer(listes)`, `generer_chaines(listes)`, `zipper_long(listes, valeur_defaut=Rien)`.
- `grouper(elements, taille)`, `fenetre(elements, taille, pas=1)`, `paires(elements)`.
- `accumuler(elements, fonction=Rien, initial=Rien)`.
- `produit_cartesien(*listes)`, `combinaisons(elements, k)`, `permutations(elements, k=Rien)`.
- `groupes_consecutifs(elements, cle=Rien)`, `partitionner(elements, predicat)`, `uniques(elements)`.
- `aplatir(elements)`, `aplatir_profond(elements)`, `cycle(elements, repetitions)`.
- `compter(elements)`, `premier(elements, defaut=Rien)`.

Les combinaisons et permutations utilisent un parcours par indices, sans allocation intermédiaire inutile.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
