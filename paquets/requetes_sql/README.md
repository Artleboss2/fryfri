# requetes_sql

Construction et paramétrage de requêtes SQL en **Frython pur**, inspiré de `sqlite3` et `SQLAlchemy`.
Aucune base de données, aucun accès disque : toutes les fonctions produisent des chaînes SQL avec identifiants et valeurs échappés.

## Fonctions

| Fonction | Rôle |
|---|---|
| `entourer_identifiant(nom)` | Guillemets doubles autour d'un identifiant (points et `*` gérés), erreur si invalide. |
| `echapper_chaine(texte)`, `formater_valeur(valeur)` | Littéraux SQL : `NULL`, `TRUE`/`FALSE`, nombres, chaînes avec apostrophes doublées. |
| `conditions_sql(conditions)` | Clause WHERE depuis un dictionnaire (`=`, `IS NULL`, `IN`), une liste ou une chaîne. |
| `tri_sql(tri)` | Clause ORDER BY depuis `"nom DESC"`, `("nom", "ASC")` ou une liste. |
| `construire_select(table, colonnes, conditions, tri, limite, decalage, distinct)` | Requête SELECT complète avec WHERE, ORDER BY, LIMIT et OFFSET. |
| `construire_insertion(table, valeurs, colonnes)` | INSERT depuis un dictionnaire ou une liste de dictionnaires ou de listes. |
| `construire_mise_a_jour(table, valeurs, conditions, autoriser_tout)` | UPDATE ; WHERE obligatoire sauf `autoriser_tout=Vrai`. |
| `construire_suppression(table, conditions, autoriser_tout)` | DELETE ; WHERE obligatoire sauf `autoriser_tout=Vrai`. |
| `construire_creation(table, colonnes, si_absent)` | CREATE TABLE depuis un dictionnaire `nom → définition`. |
| `parametrer(requete, valeurs)` | Remplace les marqueurs `?` hors chaînes. |
| `parametrer_nomme(requete, valeurs)` | Remplace les marqueurs `:nom` hors chaînes. |

## Exemple

```frython
importer requetes_sql

afficher(requetes_sql.construire_select("clients", ["nom"], {"ville": "Lyon"}, "nom ASC", 10))
afficher(requetes_sql.parametrer("SELECT * FROM clients WHERE id = ?", [42]))
afficher(requetes_sql.construire_insertion("clients", {"nom": "O'Neil", "ville": "Lyon"}))
```

## Licence

MIT.
