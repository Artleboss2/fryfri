# dates

Calendrier grégorien, jour de semaine, formatage, ajout de jours et calcul d'âge.

## Installation

```bash
fryfri --installer dates
```

Puis, dans un programme Frython :

```python
importer dates
```

## API

Sous-modules : `calendrier`, `formatage`.

- `est_bissextile`, `jours_dans_mois`, `valider_date`, `nom_mois`, `jour_semaine`, `nom_jour`, `est_weekend`, `jour_de_l_annee`
- `formater_date`, `formater_iso`, `analyser_iso`, `ajouter_jours`, `difference_jours`, `age`

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
