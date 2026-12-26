# filtres_probabilistes

Filtre de Bloom, filtre compteur, Count-Min Sketch, HyperLogLog et MinHash, inspiré de `pybloom` et `datasketch`.

## Installation

```bash
fryfri --installer filtres_probabilistes
```

Puis, dans un programme Frython :

```python
importer filtres_probabilistes
```

## API

- `FiltreBloom(capacite=1000, taux=0.01)` : `ajouter`, `ajouter_tout`, `contient`, `probabilite_faux_positif()`, `remplissage()`, `union(autre)`, `intersection(autre)`, `copier()`, `vider()`. Attributs `taille_bits`, `nombre_hachages`, `ajoutes`.
- `FiltreBloomCompteur(capacite=1000, taux=0.01)` : `ajouter`, `retirer`, `contient`, `compter`, `vider`.
- `EsquisseCompteur(largeur=2048, profondeur=4)` : `ajouter(element, n=1)`, `estimer(element)`, `fusionner(autre)`, `vider()`, `total`.
- `HyperLogLog(precision=10)` : `ajouter(element)`, `estimer()`, `fusionner(autre)`, `vider()`. Précision entre 4 et 16.
- `MinHash(nombre=128)` : `ajouter(element)`, `similarite(autre)`, `vider()`.

Les hachages sont des FNV-1a 32 bits avec double hachage pour le filtre de Bloom. HyperLogLog fournit une estimation avec environ 3 % d'erreur pour `precision=10`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
