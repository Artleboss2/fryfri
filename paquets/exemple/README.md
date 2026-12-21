# exemple

Paquet d'exemple officiel de fryfri : deux fonctions simples, sans dépendance.

## Installation

```bash
fryfri --installer exemple
```

Puis, dans un programme Frython :

```python
importer exemple
```

## API

- `saluer(nom="monde")` : renvoie un message de bienvenue.
- `moyenne(valeurs)` : renvoie la moyenne d'une liste, ou `0` si la liste est vide.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
