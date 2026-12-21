# texte_emballage

Mise en forme de texte en **Frython pur**, inspirée de `textwrap`.
Aucune dépendance, aucun appel Python.

## Fonctions

| Fonction | Rôle |
|---|---|
| `emballer(texte, largeur=40, couper_mots=Vrai)` | Découpe le texte en lignes d'au plus `largeur` caractères. |
| `indenter(texte, prefixe="  ", premiere_ligne=Vrai)` | Ajoute un préfixe aux lignes non vides. |
| `tronquer(texte, largeur, suffixe="…")` | Tronque proprement un texte. |
| `centrer(texte, largeur, remplissage=" ")` | Centre un texte sur une largeur donnée. |
| `colonnes(texte, largeur=40, nombre=2, espace=2)` | Dispose le texte sur plusieurs colonnes. |
| `encadrer(texte, largeur=40, bord="─")` | Encadre un texte dans un cadre ASCII. |
| `decouper_paragraphes(texte)` | Sépare les paragraphes par lignes vides. |
| `compter_mots(texte)` | Compte les mots. |

## Exemple

```frython
importer texte_emballage

texte = "Frython est un langage natif en français, sans Python à l'exécution."
afficher(texte_emballage.emballer(texte, 28))
afficher(texte_emballage.encadrer(texte, 28))
afficher(texte_emballage.colonnes(texte, 20, 2))
```
