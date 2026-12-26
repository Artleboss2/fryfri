# structure_binaire

Encodage et décodage binaire : entiers, varints, zigzag, flottants IEEE 754 et hexadécimal, inspiré de `struct`.

## Installation

```bash
fryfri --installer structure_binaire
```

Puis, dans un programme Frython :

```python
importer structure_binaire
```

## API

- `encoder_entier(valeur, taille=4, ordre="grand", signe=Vrai)`, `decoder_entier(donnees, ordre="grand", signe=Faux)`.
- `encoder_entiers(valeurs, taille=4, ordre="grand", signe=Vrai)`, `decoder_entiers(donnees, taille=4, ordre="grand", signe=Faux)`.
- `encoder_varint(valeur)`, `decoder_varint(donnees, position=0)` : LEB128 non signé.
- `encoder_zigzag(valeur)`, `decoder_zigzag(valeur)`.
- `encoder_flottant32(x)`, `decoder_flottant32(donnees)`, `encoder_flottant64(x)`, `decoder_flottant64(donnees)` : IEEE 754.
- `hexadecimal(donnees, separateur="")`, `depuis_hexadecimal(texte)`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
