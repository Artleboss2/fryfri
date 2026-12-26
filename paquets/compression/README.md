# compression

Compression de texte sans perte par LZ77 et RLE, inspiré de `zlib`.

## Installation

```bash
fryfri --installer compression
```

Puis, dans un programme Frython :

```python
importer compression
```

## API

- `compresser(texte, longueur_min=4, longueur_max=258, fenetre=65535)` : renvoie une liste de jetons (caractère seul ou paire `(distance, longueur)`).
- `decompresser(jetons)` : reconstruit le texte d'origine.
- `compresser_rle(texte)` / `decompresser_rle(jetons)` : plages de caractères répétés.
- `taux_compression(texte, jetons)`, `compter_jetons(jetons)`.

Le compresseur utilise une table de hachage des sous-chaînes pour trouver les répétitions sans parcourir toute la fenêtre. La décompression est linéaire en taille de sortie.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
