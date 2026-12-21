# geometrie

Géométrie plane, volumes des solides, angles et conversions de degrés et radians.

## Installation

```bash
fryfri --installer geometrie
```

Puis, dans un programme Frython :

```python
importer geometrie
```

## API

Sous-modules : `plan`, `solides`, `angles`.

- `aire_rectangle`, `perimetre_rectangle`, `aire_carre`, `aire_triangle`, `aire_cercle`, `perimetre_cercle`, `aire_trapeze`, `distance`, `pythagore`
- `volume_cube`, `volume_pave`, `volume_sphere`, `volume_cylindre`, `volume_cone`, `aire_sphere`, `aire_cylindre`, `aire_totale_cylindre`
- `degres_vers_radians`, `radians_vers_degres`, `normaliser_angle`, `angle_complementaire`, `angle_supplementaire`, `est_angle_aigu`, `est_angle_obtus`, `est_angle_droit`

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
