# telephones

Analyse, validation et formatage de numéros de téléphone, inspiré de `phonenumbers`.

Pays pris en charge : FR, BE, CH, CA, US, GB, DE, ES, IT, LU, MC.

## Installation

```bash
fryfri --installer telephones
```

Puis, dans un programme Frython :

```python
importer telephones
```

## API

- `analyser(texte, region_defaut="FR")` : renvoie un `Numero` (`region`, `indicatif`, `nsn`, `.e164()`, `.national()`, `.international()`, `.valide()`).
- `normaliser(texte, region_defaut="FR")` : renvoie le format E.164 (`+33612345678`).
- `formater(texte, style="international", region_defaut="FR")` : styles `international`, `national` ou `e164`.
- `est_valide(texte, region_defaut="FR")`, `indicatif(region)`, `regions()`.
- Séparateurs acceptés : espaces, points, tirets, parenthèses, barres obliques ; préfixe `00` converti en `+`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
