# affichage_joli

Affichage indenté et largeur contrôlée des listes, tuples, dictionnaires et ensembles, inspiré de `pprint`.

## Installation

```bash
fryfri --installer affichage_joli
```

Puis, dans un programme Frython :

```python
importer affichage_joli
```

## API

- `joli(valeur, largeur=80, retrait=2, profondeur=Rien, trier_cles=Faux, compact=Faux)`.
- `formater(valeur, **options)` : alias avec options nommées.

Une structure qui tient dans la largeur reste sur une ligne. Sinon, chaque élément ou clé passe sur sa propre ligne indentée. `profondeur` remplace les niveaux trop profonds par `...`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
