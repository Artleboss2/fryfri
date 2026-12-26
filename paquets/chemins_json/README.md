# chemins_json

Interrogation et modification de données JSON par chemin, inspiré de `jsonpath-ng`.

## Installation

```bash
fryfri --installer chemins_json
```

Puis, dans un programme Frython :

```python
importer chemins_json
```

## API

- `analyser_chemin(chemin)` : découpe un chemin en étapes.
- `interroger(donnees, chemin)` : renvoie la liste des valeurs trouvées.
- `premier(donnees, chemin, defaut=Rien)`.
- `modifier(donnees, chemin, valeur)` : remplace les valeurs ciblées, renvoie le nombre de modifications.

Syntaxe : `$`, clés `.nom` et `['nom']`, indices `[0]` et `[-1]`, tranches `[debut:fin:pas]`, jokers `.*` et `[*]`, descente récursive `..nom` et `..*`, filtres `[?(@.champ >= valeur)]` avec `==`, `!=`, `<`, `<=`, `>`, `>=` et test d'existence `[?(@.champ)]`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
