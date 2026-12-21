# csv_simple

Lecture et écriture CSV en texte, avec guillemets et séparateur personnalisé. Les fonctions d'accès aux fichiers ne sont pas incluses pour respecter la politique de sécurité de fryfri.

## Installation

```bash
fryfri --installer csv_simple
```

Puis, dans un programme Frython :

```python
importer csv_simple
```

## API

- `echapper_champ(valeur, separateur=",")`
- `decouper_ligne(ligne, separateur=",")`
- `analyser_texte(texte, separateur=",", entetes=Vrai)`
- `vers_csv(lignes, separateur=",")`
- `dicts_vers_csv(dictionnaires, colonnes=Rien, separateur=",")`

Pour lire ou écrire un fichier, utilisez `ouvrir` ou le module `fichiers` dans votre propre programme, puis passez le texte à `analyser_texte` ou `vers_csv`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
