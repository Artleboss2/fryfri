# frython-packages

Dépôt communautaire des paquets **Frython** (`.fy`).

Tout le monde peut **forker** ce dépôt, ajouter un paquet dans une branche et ouvrir une **pull request**. Les contrôles GitHub Actions vérifient automatiquement que le code ne contient rien de dangereux avant toute fusion.

## Ajouter un paquet

1. Forkez ce dépôt.
2. Créez une branche : `git switch -c paquet/mon-paquet`.
3. Créez un dossier `paquets/mon_paquet/` contenant au minimum :
   - `__init__.fy` : point d'entrée du paquet ;
   - `README.md` : description, fonctions, exemples et licence ;
   - `exemple.fy` : exemple exécutable avec Frython.
4. Écrivez du code Frython lisible. Pas de code obfusqué, pas d'exécution dynamique, pas d'accès réseau, pas de commandes système.
5. Lancez le contrôle local :

   ```bash
   python outils/verifier_paquet.py --tous
   python outils/verifier_structure.py
   ```

   Le module `fichiers` (et ses alias `fs`, `fichier`, `systeme_fichiers`) est interdit, tout comme `ouvrir`/`open`, les appels de lecture, d'écriture ou de suppression de fichiers et les imports système ou réseau. Les workflows GitHub Actions relancent ces contrôles sur chaque pull request.

6. Commitez, poussez votre branche et ouvrez une pull request.

Un paquet peut contenir des sous-modules `.fy` et des fichiers Markdown. Il ne doit contenir aucun exécutable, script shell, bibliothèque binaire ou fichier caché.

## Structure

```text
paquets/
  exemple/
    __init__.fy
    README.md
    exemple.fy
outils/
  verifier_paquet.py
securite/
  regles.yml
.github/workflows/
  verifier-code.yml
  valider-contribution.yml
```

## Sécurité

Les contributions sont analysées par `outils/verifier_paquet.py` avec les règles de `securite/regles.yml` :

- imports de modules système, réseau, processus ou accès aux fichiers sensibles ;
- fonctions d'exécution dynamique (`eval`, `exec`, `compile`, `__import__`) ;
- suppression et écriture de fichiers ;
- chaînes très longues ou obfusquées, encodages suspects, chemins sensibles ;
- fichiers binaires ou exécutables ;
- structure de paquet invalide.

Le workflow GitHub Actions `.github/workflows/verifier-code.yml` bloque la pull request si une règle est violée. Le workflow `.github/workflows/valider-contribution.yml` vérifie la structure et les fichiers autorisés.

Un contrôle automatique ne remplace pas une relecture humaine. Les mainteneurs peuvent refuser ou retirer un paquet.

## Signaler un problème

Pour signaler du code dangereux ou une vulnérabilité, ne créez pas d'issue publique. Écrivez à **security@frython.dev** ou utilisez un signalement privé GitHub (onglet **Security**). Voir [SECURITY.md](SECURITY.md).

## Licence

Les contributions sont publiées sous licence MIT, sauf mention contraire dans le paquet.
