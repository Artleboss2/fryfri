# fonctionnels

Outils fonctionnels : réduction, composition, application partielle et regroupement, inspiré de `functools` et `toolz`.

## Installation

```bash
fryfri --installer fonctionnels
```

Puis, dans un programme Frython :

```python
importer fonctionnels
```

## API

- `reduire(fonction, elements, accumulateur=Rien)`.
- `partielle(fonction, *args_fixes, **kwargs_fixes)`.
- `composer(*fonctions)` et `pipe(valeur, *fonctions)`.
- `appliquer(fonction, elements)`, `filtre_map(fonction, predicat, elements)`.
- `grouper_par(cle, elements)`, `compter_par(cle, elements)`, `indexer_par(cle, elements)`, `uniques_par(cle, elements)`.
- `complement(predicat)`, `identite(valeur)`, `constant(valeur)`, `appliquer_paires(fonction, elements)`.

Les regroupements se font en un seul passage avec des dictionnaires.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
