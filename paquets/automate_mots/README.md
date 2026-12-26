# automate_mots

Recherche et remplacement simultanés de plusieurs mots par automate Aho-Corasick, inspiré de `pyahocorasick`.

## Installation

```bash
fryfri --installer automate_mots
```

Puis, dans un programme Frython :

```python
importer automate_mots
```

## API

- `Automate(motifs=Rien)` : liste de motifs ou dictionnaire motif -> valeur.
  - `ajouter(motif, valeur=Rien)`, `construire()`, `motifs()`, `taille()`, `vider()`.
  - `chercher(texte, chevauchement=Vrai)` : liste de `(debut, fin_exclue, motif, valeur)`.
  - `compter(texte, chevauchement=Vrai)`, `contient(texte)`, `premier(texte)`.
  - `remplacer(texte, remplacement)` : remplacement texte ou fonction `(motif, valeur)`, sans chevauchement et en préférant le motif le plus long à chaque position.
- `rechercher(texte, motifs, chevauchement=Vrai)`, `compter_occurrences(texte, motifs, chevauchement=Vrai)`.

La construction est en O(somme des longueurs des motifs) et chaque recherche en O(longueur du texte + nombre de correspondances).

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
