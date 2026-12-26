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
| `affichage_joli` | Affichage indenté et largeur contrôlée des listes, dictionnaires et ensembles (inspiré de pprint) |
| `agents` | Agents à outils, mémoire de conversation et boucle raisonner-agir sur `langgraph` (**non officiel**, écrit par Artleboss2, pas le dépôt LangChain officiel ; inspiré des agents de LangChain et du schéma ReAct) |
| `algorithmes` | Tris, recherches, PGCD/PPCM, primalité, crible, diviseurs, Fibonacci |
| `analyse_numerique` | Intégration, dérivées, racines, interpolation, moindres carrés, polynômes (inspiré de scipy) |
| `analyse_reseau` | Validation IP/CIDR, ports, commande nmap et lecture des sorties XML ou grepable (inspiré de python-nmap) |
| `analyseur_html` | Analyse HTML simple : balises, attributs, liens, images, tableau, texte brut, entités |
| `apprentissage` | k plus proches voisins, k-moyennes, régression linéaire, matrice de confusion, précision/rappel (inspiré de scikit-learn) |
| `arbre_prefixes` | Arbre de préfixes (trie) : insertion, recherche, autocomplétion, plus long préfixe (inspiré de pygtrie) |
| `arguments_cli` | Analyse d'arguments, options, alias, valeurs par défaut et texte d'aide (inspiré de argparse et click) |
| `automate_mots` | Recherche et remplacement simultanés de plusieurs mots par automate Aho-Corasick (inspiré de pyahocorasick) |
| `barre_progression` | Barres de progression, durées, débits et temps restant (inspiré de tqdm) |
| `bissection` | Recherche dichotomique, insertion et extraction par plage dans une liste triée (inspiré de bisect) |
| `cache_lru` | Cache en mémoire LRU : éviction, statistiques et mémorisation de fonctions |
| `chaines` | Analyse et transformation de textes (accents, slug, camel/snake case) |
| `chemins` | Chemins de fichiers en texte : joindre, normaliser, parent, extension (inspiré de pathlib) |
| `chemins_json` | Interrogation et modification de données JSON par chemin (inspiré de jsonpath-ng) |
| `chiffrement` | Base64, hexadécimal, César, Vigenère, XOR, SHA-256, signature et dérivation de clé (inspiré de cryptography) |
| `collections_triees` | Listes, ensembles et dictionnaires triés par blocs (inspiré de sortedcontainers) |
| `compression` | Compression de texte sans perte par LZ77 et RLE (inspiré de zlib) |
| `compteurs` | Multiensembles, fréquences et classements (inspiré de collections.Counter) |
| `configuration` | Fichiers INI en texte : sections, clés typées, fusion (inspiré de configparser) |
| `couleurs_terminal` | Couleurs et styles ANSI pour le terminal (inspiré de colorama) |
| `csv_simple` | Analyse et génération de CSV en texte (sans accès aux fichiers) |
| `dates` | Calendrier grégorien, jour de semaine, formatage, ajout de jours, âge |
| `diff_donnees` | Différences profondes entre dictionnaires, listes et valeurs, similarité et correctifs (inspiré de deepdiff) |
| `diff_texte` | Différences par lignes, mots ou caractères, similarité et diff unifié |
| `donnees_fictives` | Générateur reproductible de noms, adresses, courriels, sociétés, phrases et dates en français (inspiré de Faker) |
| `donnees_json` | Analyse et génération JSON avec erreurs détaillées (inspiré de json) |
| `encodage_texte` | Décodage, encodage, détection et réparation de texte (UTF-8, UTF-16, ASCII, Latin-1, Windows-1252) (inspiré de chardet et ftfy) |
| `etats` | Machines à états finies : transitions, gardes, actions, historique, diagramme Mermaid |
| `exemple` | Paquet d'exemple : `saluer`, `moyenne` |
| `file_double` | File à deux extrémités (deque) à tampon circulaire, opérations en O(1) (inspiré de collections.deque) |
| `filtres_probabilistes` | Filtre de Bloom, filtre compteur, Count-Min Sketch, HyperLogLog et MinHash (inspiré de pybloom et datasketch) |
| `fonctionnels` | Réduction, composition, application partielle et regroupement (inspiré de functools et toolz) |
| `formats_humains` | Tailles, durées, nombres, prix et listes lisibles en français (inspiré de humanize) |
| `formules` | Calcul sûr d'expressions mathématiques préparées en RPN (inspiré de asteval, simpleeval et numexpr) |
| `fractions` | Arithmétique exacte sur des fractions `(numérateur, dénominateur)` |
| `gabarits` | Moteur de gabarits texte : variables, conditions, boucles et filtres (inspiré de Jinja2) |
| `geometrie` | Aires et périmètres, volumes, angles et conversions |
| `graphes` | Graphes pondérés : parcours, chemins courts, composantes, tri topologique (inspiré de networkx) |
| `graphiques_texte` | Barres, histogrammes, courbes, sparklines et nuages de points en texte (inspiré de matplotlib) |
| `hasard` | Générateur pseudo-aléatoire déterministe xorshift32 (inspiré de random) |
| `iterateurs` | Combinaisons, permutations, fenêtres glissantes, chaînage et groupement (inspiré de itertools et more-itertools) |
| `jetons` | Jetons JWT signés en HS256 et vérifiés sans dépendance (inspiré de PyJWT et jose) |
| `journal` | Journalisation structurée à niveaux, gestionnaires mémoire, rappels et hiérarchie (inspiré de logging) |
| `jours_feries` | Jours fériés français, Alsace-Moselle, ponts et jours ouvrés (inspiré de holidays et workalendar) |
| `langgraph` | Graphes d'états, routage conditionnel, branches parallèles, points de contrôle et reprise (**non officiel**, écrit par Artleboss2, pas le dépôt LangGraph officiel ; inspiré de LangGraph) |
| `liens_web` | Analyse et construction d'adresses, paramètres et en-têtes (inspiré de requests et urllib) |
| `markdown_simple` | Markdown simple vers HTML avec échappement |
| `matrices` | Calcul matriciel : produit, transposée, déterminant, inverse, résolution (inspiré de numpy) |
| `motifs_noms` | Correspondance de noms avec jokers `*`, `?`, `[abc]`, `[a-z]`, `[!abc]`, classe inversée (inspiré de fnmatch et wcmatch) |
| `nombres_decimaux` | Arithmétique décimale exacte, arrondis contrôlés et partage équitable (inspiré de decimal) |
| `nombres_lettres` | Nombres entiers, ordinaux et montants écrits en toutes lettres en français (inspiré de num2words) |
| `planificateur` | Expressions cron à 5 champs : analyse, description en français, prochaines dates |
| `pourcentages` | Remises, augmentations, variations, taxes, intérêts et prêts |
| `probabilites` | Combinatoire, statistiques descriptives, espérance |
| `processeur` | Émulateur de processeur à registres : instructions, mémoire, pile, appels (inspiré d'Unicorn) |
| `pytorch` | Tenseurs, différentiation automatique, couches, softmax et SGD (**non officiel**, écrit par Artleboss2, pas le dépôt PyTorch officiel ; inspiré de PyTorch) |
| `requetes_sql` | Construction et analyse de requêtes SQL en texte : SELECT, INSERT, UPDATE, DELETE, paramètres (inspiré de sqlite3 et SQLAlchemy) |
| `schemas` | Validation de dictionnaires par schéma : types, bornes, choix, listes, erreurs détaillées (inspiré de pydantic) |
| `scikit_learn` | Arbre CART, forêt aléatoire, Bayes, régressions, KMeans, Pipeline et validation croisée (**non officiel**, écrit par Artleboss2, pas le dépôt scikit-learn officiel ; inspiré de scikit-learn) |
| `similarite` | Distances et similarités entre chaînes : Levenshtein bit-parallèle, Damerau-Levenshtein, Jaro-Winkler, n-grammes, Soundex (inspiré de rapidfuzz, textdistance et jellyfish) |
| `statistiques` | `moyenne`, `maximum`, `minimum`, `etendue`, `normaliser` |
| `structure_binaire` | Encodage et décodage binaire : entiers, varints, zigzag, flottants IEEE 754 et hexadécimal (inspiré de struct) |
| `structures` | `Pile`, `File`, `ListeChainee` |
| `suggestions` | Distance de Levenshtein, termes proches et suggestions de correction |
| `tableau_bits` | Tableaux de bits compacts par mots de 32 bits pour ensembles d'entiers ou drapeaux (inspiré de bitarray et bitset) |
| `tableau_texte` | Tableaux alignés en texte : unicode, simple, Markdown, compact (inspiré de tabulate) |
| `tableaux_donnees` | Tableaux de données : colonnes, filtres, tri, regroupement, jointure, pivot (inspiré de pandas) |
| `tas` | Files de priorité binaires et sélection des k plus grands ou plus petits éléments (inspiré de heapq) |
| `telephones` | Analyse, validation et formatage de numéros de téléphone (inspiré de phonenumbers) |
| `texte_emballage` | Emballage, indentation, colonnes, cadres et troncature de texte (inspiré de textwrap) |
| `texte_toml` | Lecture et écriture TOML en texte (inspiré de tomllib et tomli) |
| `texte_yaml` | Lecture et écriture YAML simple : objets, listes, scalaires (inspiré de PyYAML) |
| `transformers` | Tokenizer BPE, attention masquée, blocs transformeurs et classeur de texte (**non officiel**, écrit par Artleboss2, pas le dépôt Hugging Face officiel ; inspiré de transformers) |
| `unites` | Températures, longueurs, masses, volumes et vitesses |
| `validation` | E-mails, entiers, décimaux, identifiants, codes postaux, mots de passe |
| `version_semantique` | Versions sémantiques : analyse, comparaison, plages, tri et incréments |
| `videos` | Analyse d'adresses vidéo, manifestes M3U8, qualités, durées et noms de fichiers (inspiré de yt-dlp) |
| `xml_simple` | Arbre XML, recherche par chemin et sérialisation (inspiré de xml.etree.ElementTree) |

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
