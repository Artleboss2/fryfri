# encodage_texte

Décodage, encodage, détection et réparation de texte (UTF-8, UTF-16, ASCII, Latin-1, Windows-1252), inspiré de `chardet` et `ftfy`.

## Installation

```bash
fryfri --installer encodage_texte
```

Puis, dans un programme Frython :

```python
importer encodage_texte
```

## API

- `decoder_octets(donnees, encodage=Rien)` : décode une liste d'octets ; sans encodage, utilise la détection.
- `encoder_texte(texte, encodage="utf-8")` : renvoie une liste d'octets.
- `decoder_utf8(donnees)`, `decoder_utf16(donnees, petit_boutisme=Vrai)`, `decoder_cp1252`, `decoder_latin1`, `decoder_ascii`.
- `valider_utf8(donnees)`, `detecter_encodage(donnees)`, `analyser_octets(donnees)`.
- `reparer_mojibake(texte, essais=3)` : répare un texte mal décodé comme « FranÃ§ais ».
- `nettoyer_texte(texte, remplacement=" ")` : remplace les caractères de contrôle, retire le BOM.

Le décodeur UTF-8 vérifie les séquences trop longues, les substitutions isolées et la troncature, avec la position exacte de l'erreur.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
