# gabarits

Moteur de modèles texte en **Frython pur**, inspiré de `Jinja2`.
Aucun code n'est évalué dynamiquement : seuls des chemins de variables, des littéraux et des filtres connus sont acceptés.

## Syntaxe

| Balise | Rôle |
|---|---|
| `{{ nom }}` | Affiche une variable (chemin avec points : `utilisateur.prenom`). |
| `{{ nom \| majuscule }}` | Applique un filtre ; les filtres se chaînent avec `\|`. |
| `{% si condition %}...{% sinonsi condition %}...{% sinon %}...{% finsi %}` | Condition. |
| `{% pour element dans liste %}...{% finpour %}` | Boucle ; `boucle.index` (1 à n), `boucle.rang` (0 à n−1), `boucle.premier`, `boucle.dernier`, `boucle.longueur`. |
| `{# commentaire #}` | Commentaire ignoré. |

Conditions : variable ou littéral, `non`, `et`, `ou`, comparaisons `==`, `!=`, `<`, `<=`, `>`, `>=`.

Filtres : `majuscule`, `minuscule`, `capitaliser`, `supprimer_espaces`, `longueur`, `arrondi(n)`, `defaut(valeur)`, `joindre(séparateur)`, `tronquer(n)`, `remplacer(a, b)`, `echapper`.

## Fonctions

| Fonction | Rôle |
|---|---|
| `rendre(modele, donnees)` | Rend le modèle avec un dictionnaire ; lève `ErreurValeur` pour une variable ou une balise invalide. |
| `valider(modele)` | Vérifie la syntaxe (balises équilibrées et connues). |
| `echapper_html(texte)` | Échappe `&`, `<`, `>`, `"` et `'`. |

## Exemple

```frython
importer gabarits

modele = "Bonjour {{ nom | capitaliser }} !{% si vip %} Membre VIP{% finsi %}"
afficher(gabarits.rendre(modele, {"nom": "alice", "vip": Vrai}))
```

## Licence

MIT.
