# Contribuer à fryfri

Merci de vouloir partager un paquet Frython.

## Avant de proposer un paquet

- Le paquet doit être autonome et écrit en Frython (`.fy`).
- Le nom du dossier est en minuscules, avec lettres, chiffres et tirets bas uniquement (`mon_paquet`).
- `paquets/<nom>/source/__init__.fy` est obligatoire.
- Ajoutez `paquets/<nom>/README.md` : rôle, API, exemple minimal, licence.
- Ajoutez `paquets/<nom>/demonstration.fy` : exemple court qui s'exécute sans accès réseau ni fichiers système.
- Ne créez pas `paquets/<nom>/<nom>.fy` à la main : il est généré par `python outils/generer_paquets.py` et par GitHub Actions après la fusion.
- Les fonctions publiques sont en français et commentées brièvement.
- Indiquez la licence dans le README du paquet (MIT recommandée).

## Interdits

Le contrôle automatique refuse notamment :

- `eval`, `exec`, `compile`, `__import__`, `evaluer`, `executer`, `importer_module` ;
- `os`, `sous_processus`, `subprocess`, `socket`, `urllib`, `http`, `requests`, `ctypes`, `shutil` ;
- le module `fichiers`, `ouvrir`/`open`, et toute lecture, écriture, suppression ou déplacement de fichiers ;
- accès à des chemins sensibles (`..`, `/etc`, `C:\Windows`, `.ssh`, variables d'environnement) ;
- introspection dangereuse (`__builtins__`, `__globals__`, `__subclasses__`, `__class__`, `__mro__`) ;
- code obfusqué, longues chaînes encodées, Unicode de contrôle ;
- fichiers binaires, exécutables, scripts shell ou fichiers cachés.

## Pull request

1. Fourchez le dépôt.
2. Créez une branche `paquet/<nom>`.
3. Ajoutez uniquement les fichiers de votre paquet et, si besoin, sa documentation.
4. Lancez `python outils/verifier_paquet.py --tous`, `python outils/verifier_structure.py` puis `python outils/generer_paquets.py`, et corrigez les erreurs.
5. Ouvrez une pull request avec le modèle fourni.
6. Répondez aux retours des mainteneurs. Une fusion n'est jamais automatique.

Après la fusion, le workflow **Générer les fichiers de paquets** crée ou met à jour `paquets/<nom>/<nom>.fy`. Ce fichier est ensuite téléchargé par `fryfri --installer <nom>`.

## Licence des contributions

En ouvrant une pull request, vous acceptez que votre contribution soit distribuée sous licence MIT.
