# motifs_noms

Correspondance de noms avec jokers `*`, `?`, `[abc]`, `[a-z]`, `[!abc]`, inspiré de `fnmatch` et `wcmatch`.

## Installation

```bash
fryfri --installer motifs_noms
```

Puis, dans un programme Frython :

```python
importer motifs_noms
```

## API

- `correspond(nom, motif, insensible_casse=Faux)` : Vrai si le nom correspond au motif (accepte aussi un `Motif` préparé).
- `preparer(motif, insensible_casse=Faux)` : renvoie un `Motif` réutilisable ; `.correspond(nom)`, `.filtrer(noms)`, `.compter(noms)`.
- `filtrer(noms, motif, insensible_casse=Faux)`, `compter(...)`, `premier(...)`.
- `valide(motif)` / `est_valide(motif)` : vérifie la syntaxe des classes `[...]`.
- Jokers : `*` (suite quelconque), `?` (un caractère), `[abc]`, `[a-z]`, `[!abc]` ou `[^abc]` (classe inversée).
- Optimisation : un motif simple `prefixe*` ou `*suffixe` (hors casse ignorée) utilise directement `commencer_par` ou `finir_par`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
