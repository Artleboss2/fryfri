# jours_feries

Jours fériés français, Alsace-Moselle, ponts et jours ouvrés, inspiré de `holidays` et `workalendar`.

## Installation

```bash
fryfri --installer jours_feries
```

Puis, dans un programme Frython :

```python
importer jours_feries
```

## API

- `paques(annee)` : date de Pâques `(annee, mois, jour)` par l'algorithme grégorien.
- `feries(annee, alsace_moselle=Faux)` : liste de dictionnaires `{date, nom, annee, mois, jour, jour_semaine}` triés.
- `nom_ferie(annee, mois, jour, alsace_moselle=Faux)`, `est_ferie(...)`, `est_weekend(...)`, `est_jour_ouvre(...)`.
- `jour_semaine(annee, mois, jour)` : 0 lundi à 6 dimanche ; `nom_jour(...)`.
- `ajouter_jours_ouvres(annee, mois, jour, nombre, alsace_moselle=Faux)` : renvoie `(annee, mois, jour)`.
- `jours_ouvres_entre(debut, fin, alsace_moselle=Faux)` : compte dans `[debut, fin[`.
- `prochain_ferie(annee, mois, jour, alsace_moselle=Faux)`, `ponts(annee, alsace_moselle=Faux)`.
- `jours_dans_mois(annee, mois)`, `est_bissextile(annee)`, `iso(annee, mois, jour)`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
