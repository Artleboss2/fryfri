# journal

Journalisation structurée à niveaux, gestionnaires mémoire et rappels, hiérarchie de journaux, inspiré de `logging`.

## Installation

```bash
fryfri --installer journal
```

Puis, dans un programme Frython :

```python
importer journal
```

## API

- Niveaux : `DEBUG` (10), `INFORMATION` (20), `AVERTISSEMENT` (30), `ERREUR` (40), `CRITIQUE` (50), `nom_niveau(niveau)`.
- `Enregistrement(nom_journal, niveau, message, champs=Rien, horodatage=Rien)` : `.niveau`, `.nom_niveau`, `.message`, `.champs`, `.horodatage`, `.texte_champs()`.
- `Formateur(modele="{niveau} {nom} : {message}")` : variables `{niveau}`, `{nom}`, `{message}`, `{champs}`, `{temps}`.
- `GestionnaireMemoire(formateur=Rien, niveau=DEBUG)` : `lignes()`, `vider()`, `emettre`.
- `GestionnaireRappel(rappel, niveau=DEBUG)` : appelle `rappel(enregistrement)`.
- `Journal(nom="", niveau=AVERTISSEMENT)` : `noter(niveau, message, **champs)`, `debug`, `information`/`info`, `avertissement`, `erreur`, `critique`, `enfant(suffixe)`, `definir_niveau`, `niveau_effectif`, `ajouter_gestionnaire`, `retirer_gestionnaire`.
- `obtenir(nom="", niveau=Rien)`, `reinitialiser()` : registre global de journaux.

Un journal enfant propage ses enregistrements à son parent (`propager=Vrai` par défaut). Aucun accès disque ni réseau.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
