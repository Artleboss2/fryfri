# nombres_decimaux

Arithmétique décimale exacte (argent, mesures), arrondis contrôlés et partage équitable, inspiré de `decimal`.

## Installation

```bash
fryfri --installer nombres_decimaux
```

Puis, dans un programme Frython :

```python
importer nombres_decimaux
```

## API

- `NombreDecimal(valeur=0, echelle=0)` : accepte entier, flottant, chaîne ou `NombreDecimal`. Attributs `.entier` et `.echelle`.
- `analyser(texte)`, `convertir(valeur)`, `formater(valeur, decimales=Rien, separateur_milliers="")`.
- Méthodes : `vers_chaine(decimales=Rien, separateur_milliers="")`, `vers_flottant()`, `normaliser()`, `absolu()`, `negatif()`, `nul()`, `copier()`.
- `ajouter`, `soustraire`, `multiplier`, `diviser(autre, echelle=10, mode="demi_pair")`.
- `arrondir(echelle, mode="demi_pair")`, `quantizer(echelle, mode)` : modes `demi_pair`, `demi_superieur`, `plancher`, `plafond`, `troncature`.
- `comparer(autre)`, `egale`, `inferieur`, `superieur`, `minimum`, `maximum`.
- `partager(nombre, echelle=2, mode="demi_pair")` : parts dont la somme vaut exactement le total arrondi.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
