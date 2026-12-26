# fryfri

Le dépôt officiel des paquets **Frython** (`.fy`).

`frython --install NOM` (ou `fryfri --installer NOM`) installe un paquet depuis ce dépôt, comme PyPI pour Python : chaque paquet est un fichier autonome `paquets/<nom>/<nom>.fy` qui contient son script d'installation Frython et son code. Le nom se donne sans extension `.fy`.

Tout le monde peut **forker** ce dépôt, ajouter un paquet dans une branche et ouvrir une **pull request**. Les contrôles GitHub Actions vérifient automatiquement que le code ne contient rien de dangereux avant toute fusion, puis le fichier `<nom>.fy` est généré automatiquement.

## Installer un paquet

```bash
frython --install geometrie
frython --install geometrie dates
frython --paquets
frython --retirer-paquet geometrie

# Alias historiques
fryfri --installer geometrie
fryfri --paquets
fryfri --desinstaller geometrie
```

`frython --install geometrie` (ou `fryfri --installer geometrie`) :

1. télécharge `https://github.com/Artleboss2/fryfri/tree/main/paquets/geometrie/geometrie.fy` (via son adresse brute) ;
2. vérifie la structure du fichier ;
3. lance le script d'installation Frython situé dans le fichier ;
4. installe le paquet dans `~/.frython/paquets/geometrie/`.

Le paquet s'utilise ensuite normalement :

```python
importer geometrie

afficher(geometrie.aire_cercle(3))
```

## Paquets disponibles

| Paquet | Contenu |
|---|---|
| `algorithmes` | Tris, recherches, PGCD/PPCM, primalité, crible, diviseurs, Fibonacci |
| `analyse_numerique` | Intégration, dérivées, racines, interpolation, moindres carrés, polynômes (inspiré de scipy) |
| `analyse_reseau` | Validation IP/CIDR, ports, commande nmap et lecture des sorties XML ou grepable (inspiré de python-nmap) |
| `analyseur_html` | Analyse HTML simple : balises, attributs, liens, images, tableau, texte brut, entités |
| `apprentissage` | k plus proches voisins, k-moyennes, régression linéaire, matrice de confusion, précision/rappel (inspiré de scikit-learn) |
| `arguments_cli` | Analyse d'arguments, options, alias, valeurs par défaut et texte d'aide (inspiré de argparse et click) |
| `barre_progression` | Barres de progression, durées, débits et temps restant (inspiré de tqdm) |
| `cache_lru` | Cache en mémoire LRU : éviction, statistiques et mémorisation de fonctions |
| `chaines` | Analyse et transformation de textes (accents, slug, camel/snake case) |
| `chemins` | Chemins de fichiers en texte : joindre, normaliser, parent, extension (inspiré de pathlib) |
| `chiffrement` | Base64, hexadécimal, César, Vigenère, XOR, SHA-256, signature et dérivation de clé (inspiré de cryptography) |
| `configuration` | Fichiers INI en texte : sections, clés typées, fusion (inspiré de configparser) |
| `couleurs_terminal` | Couleurs et styles ANSI pour le terminal (inspiré de colorama) |
| `csv_simple` | Analyse et génération de CSV en texte (sans accès aux fichiers) |
| `dates` | Calendrier grégorien, jour de semaine, formatage, ajout de jours, âge |
| `diff_texte` | Différences par lignes, mots ou caractères, similarité et diff unifié |
| `donnees_fictives` | Générateur reproductible de noms, adresses, courriels, sociétés, phrases et dates en français (inspiré de Faker) |
| `donnees_json` | Analyse et génération JSON avec erreurs détaillées (inspiré de json) |
| `etats` | Machines à états finies : transitions, gardes, actions, historique, diagramme Mermaid |
| `exemple` | Paquet d'exemple : `saluer`, `moyenne` |
| `fractions` | Arithmétique exacte sur des fractions `(numérateur, dénominateur)` |
| `gabarits` | Moteur de gabarits texte : variables, conditions, boucles et filtres (inspiré de Jinja2) |
| `geometrie` | Aires et périmètres, volumes, angles et conversions |
| `graphes` | Graphes pondérés : parcours, chemins courts, composantes, tri topologique (inspiré de networkx) |
| `graphiques_texte` | Barres, histogrammes, courbes, sparklines et nuages de points en texte (inspiré de matplotlib) |
| `liens_web` | Analyse et construction d'adresses, paramètres et en-têtes (inspiré de requests et urllib) |
| `markdown_simple` | Markdown simple vers HTML avec échappement |
| `matrices` | Calcul matriciel : produit, transposée, déterminant, inverse, résolution (inspiré de numpy) |
| `planificateur` | Expressions cron à 5 champs : analyse, description en français, prochaines dates |
| `pourcentages` | Remises, augmentations, variations, taxes, intérêts et prêts |
| `probabilites` | Combinatoire, statistiques descriptives, espérance |
| `processeur` | Émulateur de processeur à registres : instructions, mémoire, pile, appels (inspiré d'Unicorn) |
| `requetes_sql` | Construction et analyse de requêtes SQL en texte : SELECT, INSERT, UPDATE, DELETE, paramètres (inspiré de sqlite3 et SQLAlchemy) |
| `schemas` | Validation de dictionnaires par schéma : types, bornes, choix, listes, erreurs détaillées (inspiré de pydantic) |
| `statistiques` | `moyenne`, `maximum`, `minimum`, `etendue`, `normaliser` |
| `structures` | `Pile`, `File`, `ListeChainee` |
| `suggestions` | Distance de Levenshtein, termes proches et suggestions de correction |
| `tableau_texte` | Tableaux alignés en texte : unicode, simple, Markdown, compact (inspiré de tabulate) |
| `tableaux_donnees` | Tableaux de données : colonnes, filtres, tri, regroupement, jointure, pivot (inspiré de pandas) |
| `texte_emballage` | Emballage, indentation, colonnes, cadres et troncature de texte (inspiré de textwrap) |
| `texte_yaml` | Lecture et écriture YAML simple : objets, listes, scalaires (inspiré de PyYAML) |
| `unites` | Températures, longueurs, masses, volumes et vitesses |
| `validation` | E-mails, entiers, décimaux, identifiants, codes postaux, mots de passe |
| `version_semantique` | Versions sémantiques : analyse, comparaison, plages, tri et incréments |
| `videos` | Analyse d'adresses vidéo, manifestes M3U8, qualités, durées et noms de fichiers (inspiré de yt-dlp) |

## Ajouter un paquet

1. Forkez ce dépôt.
2. Créez une branche : `git switch -c paquet/mon_paquet`.
3. Créez le dossier `paquets/mon_paquet/` :

   ```text
   paquets/
     mon_paquet/
       mon_paquet.fy        # généré automatiquement, ne pas modifier à la main
       README.md
       demonstration.fy
       source/
         __init__.fy
   ```

   - `source/__init__.fy` : point d'entrée du paquet (le script d'installation le renomme en `mon_paquet.fy` lors de l'installation) ;
   - `source/*.fy` : sous-modules `.fy` éventuels ;
   - `README.md` : description, fonctions, exemple et licence ;
   - `demonstration.fy` : court exemple exécutable avec Frython après installation.
4. Écrivez du code Frython lisible. Pas de code obfusqué, pas d'exécution dynamique, pas d'accès réseau, pas de commandes système, pas d'accès aux fichiers.
5. Lancez les contrôles locaux :

   ```bash
   python outils/verifier_paquet.py --tous
   python outils/verifier_structure.py
   python outils/generer_paquets.py
   ```

   Le module `fichiers` (et ses alias `fs`, `fichier`, `systeme_fichiers`) est interdit, tout comme `ouvrir`/`open`, les appels de lecture, d'écriture ou de suppression de fichiers et les imports système ou réseau.

6. Commitez, poussez votre branche et ouvrez une pull request. Le workflow **Générer les fichiers de paquets** crée ou met à jour `paquets/mon_paquet/mon_paquet.fy` automatiquement après la fusion sur `main`.

Le fichier `<nom>.fy` est généré par `outils/generer_paquets.py` à partir de `source/` :

- il commence par `#@@FRYFRI:PAQUET <nom>@@` ;
- il contient le script d'installation Frython entre `#@@FRYFRI:INSTALLATION:DEBUT@@` et `#@@FRYFRI:INSTALLATION:FIN@@` ;
- il contient le code du paquet, encodé en commentaires `#|`, entre `#@@FRYFRI:PAQUET:DEBUT@@` et `#@@FRYFRI:PAQUET:FIN@@`.

## Structure

```text
paquets/
  <nom>/
    <nom>.fy            # fichier autonome généré (script d'installation + paquet)
    README.md
    demonstration.fy
    source/
      __init__.fy
outils/
  generer_paquets.py    # génère paquets/<nom>/<nom>.fy
  verifier_paquet.py    # analyse statique de sécurité
  verifier_structure.py # structure et fichiers autorisés
securite/
  regles.yml
.github/workflows/
  generer-paquets.yml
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
