# chaines

Analyse et transformation de textes : palindromes, accents, slug, camel et snake case.

## Installation

```bash
fryfri --installer chaines
```

Puis, dans un programme Frython :

```python
importer chaines
```

## API

Sous-modules : `analyse`, `transformation`.

- `inverser`, `est_palindrome`, `compter_mots`, `compter_voyelles`, `compter_consonnes`, `frequences_lettres`, `mot_le_plus_long`, `sigle`
- `normaliser_espaces`, `sans_accents`, `slugifier`, `camel_case`, `serpent_case`, `repeter`, `tronquer`, `censurer`, `encadrer`

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
