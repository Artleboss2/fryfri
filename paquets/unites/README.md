# unites

Conversions de températures, longueurs, masses, volumes et vitesses.

## Installation

```bash
fryfri --installer unites
```

Puis, dans un programme Frython :

```python
importer unites
```

## API

Sous-modules : `conversions`, `vitesse`.

- `celsius_vers_fahrenheit`, `fahrenheit_vers_celsius`, `celsius_vers_kelvin`, `kelvin_vers_celsius`, `fahrenheit_vers_kelvin`, `kelvin_vers_fahrenheit`
- `km_vers_miles`, `miles_vers_km`, `metres_vers_pieds`, `pieds_vers_metres`, `centimetres_vers_pouces`, `pouces_vers_centimetres`, `kg_vers_livres`, `livres_vers_kg`, `litres_vers_gallons_us`
- `kmh_vers_ms`, `ms_vers_kmh`, `kmh_vers_mph`, `mph_vers_kmh`, `noeuds_vers_kmh`, `kmh_vers_noeuds`

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
