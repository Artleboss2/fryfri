importer analyseur_html

"""Démonstration du paquet analyseur_html."""

html = """
<!DOCTYPE html>
<html>
<head><title>Page de démonstration</title></head>
<body>
  <!-- commentaire ignoré -->
  <article class="carte" data-id="42">
    <h2>Bonjour &amp; bienvenue</h2>
    <p>Découvrir <strong>Frython</strong> &lt;2.4&gt;.</p>
    <a href="/guide/installer" title="Guide">Voir le guide</a>
    <a href="/paquets">Parcourir les paquets</a>
    <img src="/images/logo.png" alt="Logo Frython" width="120" height="60">
    <table>
      <tr><th>Nom</th><th>Âge</th></tr>
      <tr><td>Alice</td><td>30</td></tr>
      <tr><td>Bob</td><td>25</td></tr>
    </table>
    <script>var secret = 1 < 2;</script>
    <style>p { color: red; }</style>
  </article>
</body>
</html>
"""

afficher("Titre :", analyseur_html.extraire_titre(html))
afficher("Texte :", analyseur_html.texte_brut(html))
afficher("Commentaire retiré :", non ("commentaire ignoré" dans analyseur_html.extraire_texte(html)))

liens = analyseur_html.extraire_liens(html)
afficher("Nombre de liens :", longueur(liens))
pour lien dans liens:
    afficher("  -", lien["texte"], "->", lien["href"], "|", lien["titre"])

images = analyseur_html.extraire_images(html)
afficher("Image :", images[0]["source"], "|", images[0]["alt"], "|", images[0]["largeur"] + "x" + images[0]["hauteur"])

tableau = analyseur_html.extraire_tableau(html)
afficher("Tableau :", tableau)

balises_a = analyseur_html.extraire_balises(html, "a")
afficher("Attributs premier lien :", balises_a[0]["attributs"])

attributs = analyseur_html.extraire_attributs('<div class="boite" data-actif="oui" cache>')
afficher("Attributs analysés :", attributs)
afficher("Entités :", analyseur_html.decoder_entites("&lt;ok&gt; &amp; &#233; &#x41;"))
afficher("Échappé :", analyseur_html.echapper('<a href="x"> & '))
afficher("Balise composée :", analyseur_html.composer_balise("a", "Accueil", {"href": "/", "class": "lien actif"}))
afficher("Balise vide :", analyseur_html.composer_balise("img", "", {"src": "/logo.png", "alt": "Logo"}, Vrai))
