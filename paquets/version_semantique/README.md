# version_semantique

Analyse, comparaison, tri et plages de versions sémantiques (`majeur.mineur.correction`).

## Installation

```bash
fryfri --installer version_semantique
```

Puis, dans un programme Frython :

```python
importer version_semantique
```

## API

- `analyser(version)` : dictionnaire `majeur`, `mineur`, `correction`, `preversion`, `meta`, `texte`.
- `formater(version)` : texte à partir d'un dictionnaire analysé.
- `comparer(a, b)` : `-1`, `0` ou `1` (la métadonnée après `+` est ignorée).
- `comparer_texte(a, b)` : même comparaison avec deux chaînes strictes.
- `est_stable(version)` : `Vrai` sans préversion, `Faux` sinon.
- `satisfait(version, plage)` : plages avec `,` (ET), `||` (OU), `=`, `!=`, `>`, `>=`, `<`, `<=`, `^`, `~`, `*`, `x`, `X`.
- `augmenter(version, niveau="correction")` : `majeur`, `mineur` ou `correction`.
- `trier(versions)` : liste du plus récent au plus ancien.
- `derniere(versions)` : version la plus récente.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
