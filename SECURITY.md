# Politique de sécurité

## Signaler une vulnérabilité

N'ouvrez pas d'issue publique pour du code malveillant ou une faille.

- Écrivez à **security@frython.dev**.
- Ou utilisez le signalement privé GitHub : onglet **Security** → **Report a vulnerability**.

Indiquez le paquet, le fichier, le comportement observé et, si possible, un exemple minimal.

## Contrôles automatiques

Chaque pull request exécute :

- `outils/verifier_paquet.py` : analyse statique des sources `.fy` (`source/` et `demonstration.fy`) avec `securite/regles.yml` ;
- `outils/verifier_structure.py` : structure des paquets, extensions autorisées, taille et encodage des fichiers.

Les workflows de contrôle des pull requests sont en lecture seule (`contents: read`) et n'exécutent jamais le code Frython des contributions. Le workflow de génération (`generer-paquets.yml`) s'exécute uniquement sur `main` (ou manuellement) : il transforme les sources validées en `paquets/<nom>/<nom>.fy`, relance les contrôles, puis publie le fichier généré.

Le fichier `paquets/<nom>/<nom>.fy` contient le script d'installation Frython généré par `outils/generer_paquets.py` ; son code de paquet est strictement issu de `source/`, déjà analysé.

## Périmètre

Les paquets sont fournis par la communauté, sans garantie. Les mainteneurs vérifient les contributions, mais chaque utilisateur reste responsable du code qu'il installe.
