# diff_donnees

Différences profondes entre dictionnaires, listes et valeurs, similarité et correctifs, inspiré de `deepdiff`.

## Installation

```bash
fryfri --installer diff_donnees
```

Puis, dans un programme Frython :

```python
importer diff_donnees
```

## API

- `comparer(ancien, nouveau)` : renvoie `ajoutes`, `retires`, `changes` (chemin -> `{ancien, nouveau}`), `identique`, `nombre`. Les chemins utilisent `a.b[2]`.
- `similarite(ancien, nouveau)` : proportion de feuilles communes entre 0.0 et 1.0.
- `appliquer_correctif(donnees, rapport)` : applique un rapport à une copie profonde et la renvoie.

Les structures comparées sont les dictionnaires, listes, tuples et valeurs simples. Les ensembles sont comparés par égalité globale.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
