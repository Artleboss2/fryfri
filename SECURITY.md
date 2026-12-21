# Politique de sécurité

## Signaler une vulnérabilité

N'ouvrez pas d'issue publique pour du code malveillant ou une faille.

- Écrivez à **security@frython.dev**.
- Ou utilisez le signalement privé GitHub : onglet **Security** → **Report a vulnerability**.

Indiquez le paquet, le fichier, le comportement observé et, si possible, un exemple minimal.

## Contrôles automatiques

Chaque pull request exécute :

- `outils/verifier_paquet.py` : analyse statique des fichiers `.fy` avec `securite/regles.yml` ;
- `outils/verifier_structure.py` : structure des paquets, extensions autorisées, taille et encodage des fichiers.

Les workflows GitHub Actions sont en lecture seule (`contents: read`) et n'exécutent jamais le code Frython des contributions.

## Périmètre

Les paquets sont fournis par la communauté, sans garantie. Les mainteneurs vérifient les contributions, mais chaque utilisateur reste responsable du code qu'il installe.
