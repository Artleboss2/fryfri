# xml_simple

Arbre XML, recherche par chemin et sérialisation, inspiré de `xml.etree.ElementTree`.

## Installation

```bash
fryfri --installer xml_simple
```

Puis, dans un programme Frython :

```python
importer xml_simple
```

## API

- `analyser(texte)` : renvoie un `Noeud` racine. Gère attributs, texte, CDATA, commentaires, instructions XML et entités prédéfinies ou numériques. Refuse `DOCTYPE` et `ENTITY`.
- `Noeud(nom, attributs=Rien, texte="")` :
  - `ajouter(enfant)`, `creer_enfant(nom, attributs=Rien, texte="")`, `attribut(nom, defaut=Rien)`.
  - `trouver(chemin)`, `trouver_tout(chemin)` : `titre`, `*`, `a/b`, `//titre`, `.//titre`, `..`.
  - `texte_complet()`, `vers_texte(joli=Faux)`.
- `formater(noeud, joli=Vrai)`, `decoder_entites(texte)`, `encoder_entites(texte)`.

La profondeur d'imbrication est limitée à 128 niveaux ; `DOCTYPE` et `ENTITY` sont refusés.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
