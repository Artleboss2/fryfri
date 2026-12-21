# analyseur_html

Analyse et génération de **HTML** en **Frython pur**, inspiré de BeautifulSoup.
Aucun appel Python, aucun module externe, aucun accès réseau ou fichier.

## Fonctions

| Fonction | Rôle |
|---|---|
| `extraire_balises(html, nom=Rien, avec_contenu=Faux)` | Liste des balises ouvrantes avec nom, attributs, contenu et position. |
| `extraire_attributs(balise)` | Dictionnaire des attributs d'une balise ou d'une chaîne d'attributs. |
| `extraire_liens(html)` | Liste des liens `href`, texte et titre. |
| `extraire_images(html)` | Liste des images `source`, `alt`, `titre`, `largeur`, `hauteur`. |
| `extraire_tableau(html)` | Premier tableau HTML sous forme de lignes de cellules texte. |
| `extraire_titre(html)` | Texte de la balise `title`. |
| `texte_brut(html, normaliser_espaces=Vrai)` | Texte visible, sans balises, commentaires, scripts ni styles. |
| `extraire_texte(html, normaliser_espaces=Vrai)` | Alias de `texte_brut`. |
| `decoder_entites(texte)` / `echapper(texte)` | Entités HTML (`&amp;`, `&#233;`, `&#x41;`...). |
| `retirer_commentaires(html)` | Supprime les commentaires `<!-- ... -->`. |
| `composer_balise(nom, contenu, attributs, auto_fermante)` | Fabrique une balise HTML échappée. |

## Exemple

```frython
importer analyseur_html

html = '<p>Bonjour <strong>Frython</strong></p><a href="/guide">Guide</a>'
afficher(analyseur_html.texte_brut(html))
afficher(analyseur_html.extraire_liens(html))
afficher(analyseur_html.composer_balise("p", "Texte & suite", {"class": "intro"}))
```
