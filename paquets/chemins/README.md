# chemins

Manipulation de chemins de fichiers en **Frython pur**, inspirée de `pathlib` et `os.path`.
Aucun accès disque, aucun appel système, aucun module externe : tout travaille sur des chaînes.

## Fonctions

| Fonction | Rôle |
|---|---|
| `normaliser(chemin)` | Nettoie séparateurs, segments vides, `.` et `..`. |
| `joindre(*morceaux)` | Assemble plusieurs morceaux de chemin. |
| `joindre_tout(liste)` | Assemble une liste de morceaux. |
| `dossier_parent(chemin)` | Renvoie le dossier parent. |
| `nom_fichier(chemin)` | Renvoie le dernier segment. |
| `nom_sans_extension(chemin)` | Renvoie le nom sans son extension. |
| `extension(chemin)` | Renvoie l'extension avec son point, ou une chaîne vide. |
| `remplacer_extension(chemin, extension)` | Remplace l'extension. |
| `ajouter_extension(chemin, extension)` | Ajoute une extension si absente. |
| `est_absolu(chemin)` / `est_relatif(chemin)` | Teste le type de chemin. |
| `racine(chemin)` | Renvoie `/`, `C:/` ou une chaîne vide. |
| `parties(chemin)` | Renvoie la liste des segments. |
| `analyser(chemin)` | Renvoie un dictionnaire détaillé (nom, parent, extension...). |
| `est_dans(chemin, dossier)` | Indique si un chemin est situé dans un dossier. |

Les séparateurs `/` et `\` sont acceptés en entrée et normalisés en `/`.
