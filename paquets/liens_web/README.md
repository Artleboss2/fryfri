# liens_web

Analyse, construction et normalisation d'adresses web en **Frython pur**, inspiré de `requests` et `urllib.parse`.
Aucun accès réseau, aucun appel système, aucun module externe : tout travaille sur des chaînes de caractères.

## Fonctions

| Fonction | Rôle |
|---|---|
| `analyser(url)` | Découpe une adresse en schéma, identifiants, hôte, port, chemin, requête (dictionnaire) et fragment. |
| `construire(schema, hote, chemin, parametres, fragment, port, identifiants)` | Assemble une adresse à partir de ses composants. |
| `normaliser(url)` | Schéma et hôte minuscules, port par défaut retiré, chemin nettoyé, paramètres triés. |
| `normaliser_chemin(chemin)` | Nettoie les segments vides, `.` et `..`. |
| `encoder_champ(texte, espaces_plus)` / `decoder_champ(texte, plus_espace)` | Encodage pourcentage UTF-8 (`%C3%A9`, `+`). |
| `encoder_parametres(parametres)` / `decoder_parametres(texte)` | Chaîne de requête vers dictionnaire et inversement. |
| `resoudre(base, relatif)` | Résout une adresse relative par rapport à une adresse de base. |
| `parametre(url, nom, defaut)` / `ajouter_parametre(url, nom, valeur)` | Lire ou modifier un paramètre de requête. |
| `sans_parametres(url)` / `sans_fragment(url)` | Retire la requête ou le fragment. |
| `hote(url)`, `resume(url)` | Hôte seul ou résumé court `hôte/chemin?requête`. |
| `est_valide(url)` / `est_https(url)` | Vérifie une adresse `http`/`https` ou le schéma `https`. |

## Exemple

```frython
importer liens_web

lien = liens_web.construire("https", "exemple.fr", "/guide", {"page": 2}, "intro")
afficher(liens_web.analyser(lien)["hote"])
afficher(liens_web.normaliser("HTTPS://Exemple.FR:443/docs/../guide"))
afficher(liens_web.resoudre("https://exemple.fr/docs/guide.html", "paquets/"))
```

## Licence

MIT.
