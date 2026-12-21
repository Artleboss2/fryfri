# configuration

Lecture et écriture de fichiers de configuration **INI** en **Frython pur**, inspiré de `configparser`.
Aucun appel Python, aucun module externe, aucun accès fichier : tout travaille sur des chaînes.

## Fonctions principales

| Fonction | Rôle |
|---|---|
| `analyser(texte)` | Transforme un texte INI en dictionnaire de sections. |
| `vers_ini(donnees, espace=" = ")` | Produit un texte INI à partir d'un dictionnaire. |
| `formater(donnees)` | Alias de `vers_ini`. |
| `valider(texte)` | Vérifie la syntaxe INI. |
| `sections(donnees)` | Liste les sections nommées. |
| `obtenir(donnees, section, cle, defaut=Rien)` | Lit une valeur brute. |
| `obtenir_entier`, `obtenir_decimal`, `obtenir_booleen`, `obtenir_liste` | Conversions typées. |
| `fusionner(base, autre)` | Fusion récursive sans modifier les originaux. |

## Syntaxe prise en charge

- Sections `[nom]`, clés `cle = valeur` ou `cle : valeur`
- Commentaires sur une ligne entière (`#` ou `;`) et en fin de ligne après un espace
- Valeurs entre guillemets doubles (avec échappements `\n`, `\t`, `\"`, `\\`) ou simples
- Clés globales avant la première section, rangées dans la section `""`
- Erreurs explicites avec le numéro de ligne (`ErreurValeur`)

## Exemple

```frython
importer configuration

donnees = configuration.analyser("""
# Réglages
[serveur]
hote = localhost
port = 8080
tls = oui
""")
afficher(configuration.obtenir(donnees, "serveur", "hote"))
afficher(configuration.obtenir_entier(donnees, "serveur", "port"))
afficher(configuration.obtenir_booleen(donnees, "serveur", "tls"))
afficher(configuration.vers_ini(donnees))
```
