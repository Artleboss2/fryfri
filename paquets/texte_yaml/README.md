# texte_yaml

Lecture et écriture d'un sous-ensemble courant de **YAML** en **Frython pur**, inspiré de PyYAML.
Aucun appel Python, aucun module externe, aucun accès fichier ou réseau.

## Fonctions

| Fonction | Rôle |
|---|---|
| `analyser(texte)` | Transforme un document YAML en listes, dictionnaires et valeurs Frython. |
| `vers_yaml(valeur, indentation=2)` | Produit un texte YAML lisible. |
| `valider(texte)` | Renvoie `Vrai` si le document est valide, `Faux` sinon. |

## Prise en charge

- Objets et listes imbriqués par indentation (espaces uniquement)
- Commentaires `#`, lignes vides, texte simple `cle: valeur`
- Listes `- element`, listes d'objets `- nom: Alice` avec clés suivantes alignées
- Collections en ligne `[1, 2, 3]` et `{nom: Alice, age: 30}`
- Chaînes entre guillemets simples ou doubles, nombres, `true`/`false`, `null` et `~`
- Erreurs explicites avec le numéro de ligne (`ErreurValeur`)

## Exemple

```frython
importer texte_yaml

configuration = texte_yaml.analyser("""
serveur:
  hote: localhost
  port: 8080
sauvegardes:
  - quotidienne
  - hebdomadaire
""")
afficher(configuration["serveur"]["port"])
afficher(texte_yaml.vers_yaml(configuration))
```
