# diff_texte

Différences entre deux textes par lignes, mots ou caractères, similarité et diff unifié.

## Installation

```bash
fryfri --installer diff_texte
```

Puis, dans un programme Frython :

```python
importer diff_texte
```

## API

- `difference(a, b, mode="lignes")` : liste d'opérations `egal`, `supprimer`, `ajouter` (mode `lignes`, `mots` ou `caracteres`).
- `similarite(a, b, mode="lignes")` : score entre `0.0` et `1.0`.
- `plus_longue_sous_sequence(a, b)` : liste commune la plus longue (limite : 1 000 000 de cases).
- `format_unifie(a, b, contexte=3, nom_a="avant", nom_b="apres")` : diff unifié texte.
- `resume(a, b, mode="lignes")` : `ajouts`, `suppressions`, `identiques`, `similarite`, `modifie`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
