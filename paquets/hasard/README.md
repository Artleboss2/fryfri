# hasard

Générateur pseudo-aléatoire déterministe xorshift32, inspiré de `random`.

## Installation

```bash
fryfri --installer hasard
```

Puis, dans un programme Frython :

```python
importer hasard
```

## API

- `Generateur(graine=0)` : graine entière ou chaîne, reproductible.
  - `graine(valeur)`, `suivant()` (32 bits), `bits(n)` (0 à 32 bits), `flottant()` (53 bits), `uniforme(bas, haut)`.
  - `entier(bas, haut)` : bornes incluses, sans biais de modulo, écart maximal de 2^32 valeurs.
  - `probabilite(p)`, `choix(elements)`, `choix_poids(elements, poids)`.
  - `melanger(liste)` : Fisher-Yates sur place ; `echantillon(elements, k)` sans remise en O(n).
  - `gaussienne(moyenne=0.0, ecart=1.0)`, `octets(n)`.
- Fonctions globales : `graine`, `flottant`, `entier`, `choix`, `melanger`, `echantillon`, `gaussienne`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
