# texte_toml

Lecture et écriture TOML en texte, inspiré de `tomllib` et `tomli`.

## Installation

```bash
fryfri --installer texte_toml
```

Puis, dans un programme Frython :

```python
importer texte_toml
```

## API

- `analyser(texte)` : renvoie un dictionnaire imbriqué. Gère tables `[a.b]`, tableaux de tables `[[a]]`, clés pointées, chaînes de base, littérales et multilignes, échappements Unicode, entiers décimaux, hexadécimaux, octaux et binaires, flottants, booléens, tableaux, tables inline et commentaires. Les dates et heures restent des chaînes.
- `formater(donnees, trier_cles=Vrai)` : produit un texte TOML trié et relisible.

Les erreurs indiquent la ligne et la colonne. Aucun accès disque n'est effectué.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
