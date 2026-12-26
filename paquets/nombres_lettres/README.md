# nombres_lettres

Nombres entiers, ordinaux et montants écrits en toutes lettres en français, inspiré de `num2words`.

## Installation

```bash
fryfri --installer nombres_lettres
```

Puis, dans un programme Frython :

```python
importer nombres_lettres
```

## API

- `en_lettres(nombre)` : entier de 0 à 999 999 999 999 999, négatifs acceptés.
- `ordinal(nombre, feminin=Faux)` : « premier », « première », « deuxième », « vingt et unième ».
- `montant_en_lettres(valeur, devise="euro", devise_pluriel="euros", sous_unite="centime", sous_unite_pluriel="centimes")`.

Règles respectées : `21` → « vingt et un », `71` → « soixante et onze », `80` → « quatre-vingts », `81` → « quatre-vingt-un », `100` → « cent », `200` → « deux cents », `201` → « deux cent un », `1000` → « mille », `80 000` → « quatre-vingt mille », `1 000 000` → « un million », `2 000 000` → « deux millions ».

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
