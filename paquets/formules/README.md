# formules

Calcul sûr d'expressions mathématiques préparées en RPN, inspiré de `asteval`, `simpleeval` et `numexpr`.

## Installation

```bash
fryfri --installer formules
```

Puis, dans un programme Frython :

```python
importer formules
```

## API

- `preparer(texte)` : renvoie une `Formule` préparée en notation polonaise inversée, avec pliage des constantes. Attributs `.texte`, `.variables`, `.rpn`.
- `Formule.calculer(variables=Rien)` : calcule avec un dictionnaire de variables.
- `calculer(texte, variables=Rien)` : prépare et calcule en une fois.

Opérateurs : `+ - * / % ^ **`, comparaisons `< > <= >= == !=`, `et`, `ou`, `non`. Fonctions : `sin`, `cos`, `tan`, `sqrt`/`racine`, `abs`, `floor`/`plancher`, `ceil`/`plafond`, `log`/`ln`, `log10`, `exp`, `round`/`arrondir`, `min`/`minimum`, `max`/`maximum`, `pow`/`puissance`, `hypot`. Constantes : `pi`, `e`, `tau`, `Vrai`, `Faux`.

Aucune fonction dynamique : seuls les nombres, variables fournies, opérateurs et fonctions de la liste sont acceptés.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
