# suggestions

Distance d'édition de Levenshtein, similarité et propositions de correction.

## Installation

```bash
fryfri --installer suggestions
```

Puis, dans un programme Frython :

```python
importer suggestions
```

## API

- `distance(a, b)` : distance de Levenshtein entre deux chaînes.
- `ratio(a, b)` : similarité entre `0.0` et `1.0`.
- `proches(terme, candidats, nombre=3, seuil=50)` : liste de `{"terme", "score", "distance"}` triée par score décroissant.
- `meilleur(terme, candidats, seuil=0)` : meilleur candidat, ou `Rien`.
- `vouliez_vous_dire(terme, candidats, seuil=40)` : phrase « Vouliez-vous dire « ... » ? », ou chaîne vide.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
