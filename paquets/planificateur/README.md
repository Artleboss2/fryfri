# planificateur

Expressions cron à 5 champs, description en français et calcul des prochaines dates.

## Installation

```bash
fryfri --installer planificateur
```

Puis, dans un programme Frython :

```python
importer planificateur
```

## API

- `analyser(expression)` : dictionnaire `minutes`, `heures`, `jours`, `mois`, `semaines`, `jours_libres`, `semaines_libres`, `mois_libres`, `expression`.
- `decrire(expression)` : description lisible (ex. `du lundi au vendredi à 08:30`).
- `correspond(expression, date)` : `Vrai` si `AAAA-MM-JJ HH:MM` correspond.
- `prochaines(expression, depart="2026-01-01 00:00", nombre=5)` : liste de dates `AAAA-MM-JJ HH:MM`.
- `prochaine(expression, depart="2026-01-01 00:00")` : première date, ou `ErreurValeur`.

Champs : minute (0-59), heure (0-23), jour du mois (1-31), mois (1-12), jour de la semaine (0-6, 0 = dimanche, 7 accepté). Syntaxe : `*`, listes `a,b`, plages `a-b`, pas `*/n`, `a-b/n`, `a/n`. Alias : `@quotidien`, `@horaire`, `@hebdomadaire`, `@mensuel`, `@annuel`.

Quand le jour du mois et le jour de la semaine sont tous deux restreints, la date correspond si l'un ou l'autre correspond (règle cron classique).

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
