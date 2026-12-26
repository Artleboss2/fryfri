# formats_humains

Tailles, durées, nombres, prix et listes lisibles en français, inspiré de `humanize`.

## Installation

```bash
fryfri --installer formats_humains
```

Puis, dans un programme Frython :

```python
importer formats_humains
```

## API

- `taille_octets(nombre, binaire=Faux, decimales=1)` : « 1,5 Ko » ou « 1,5 Kio ».
- `duree(secondes, long=Vrai)` : « 2 heures 5 minutes 3 secondes » ou format court « 2 h 05 min ».
- `date_relative(secondes)` : « il y a 5 minutes », « dans 2 heures », « à l'instant ».
- `nombre_compact(nombre, decimales=1)` : « 1,5 k », « 1,2 M », « 2 Md ».
- `separateur_milliers(nombre, separateur=" ")`, `prix(montant, symbole="€")`, `pourcentage(valeur, decimales=1)`.
- `ordinal(nombre)`, `pluriel(mot, nombre, pluriel=Rien)`, `liste_francaise(elements, conjonction="et")`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
