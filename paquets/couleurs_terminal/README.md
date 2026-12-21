# couleurs_terminal

Coloration ANSI pour le terminal en **Frython pur**, inspirée de `colorama`.
Aucun appel Python, aucun module externe, aucune écriture directe : les fonctions renvoient des chaînes.

## Fonctions

| Fonction | Rôle |
|---|---|
| `colorer(texte, couleur=Rien, fond=Rien, styles=Rien, actif=Vrai)` | Applique couleur, fond et styles ANSI. |
| `couleur(texte, nom, actif=Vrai)` | Couleur de texte (rouge, vert, jaune, bleu, cyan, magenta, blanc, gris...). |
| `fond(texte, nom, actif=Vrai)` | Couleur de fond. |
| `gras`, `attenue`, `italique`, `souligne`, `inverse`, `barre` | Styles simples. |
| `code_couleur(nom)`, `code_fond(nom)`, `code_style(nom)` | Séquences ANSI brutes. |
| `retablir()` | Remet le terminal à zéro. |
| `depouiller(texte)` | Retire toutes les séquences ANSI d'un texte. |
| `bandeau(texte, couleur, fond, largeur)` | Bandeau coloré et centré. |
| `nuances()`, `styles_disponibles()` | Listes des noms acceptés. |

Couleurs : `noir`, `rouge`, `vert`, `jaune`, `bleu`, `magenta`, `cyan`, `blanc`, `gris` et les variantes `_vif`.
Styles : `gras`, `attenue`, `italique`, `souligne`, `clignotant`, `inverse`, `cache`, `barre`.
Avec `actif=Faux`, le texte est renvoyé sans code ANSI.

## Exemple

```frython
importer couleurs_terminal

afficher(couleurs_terminal.couleur("Succès", "vert"))
afficher(couleurs_terminal.gras(couleurs_terminal.couleur("Important", "rouge")))
afficher(couleurs_terminal.bandeau("Frython", largeur=20))
```
