importer gabarits

"""Démonstration du paquet gabarits."""

modele = """Bonjour {{ utilisateur.prenom | capitaliser }} {{ utilisateur.nom | majuscule }} !
{% si abonne %}Merci pour votre abonnement {{ formule | majuscule }}.{% sinon %}Découvrez nos offres.{% finsi %}
Panier :
{% pour article dans articles %}- {{ boucle.index }}. {{ article.nom | capitaliser }} : {{ article.prix | arrondi(2) }} €{% si article.promotion %} (promotion){% finsi %}
{% finpour %}Total : {{ total | arrondi(2) }} €"""

donnees = {
    "utilisateur": {"prenom": "alice", "nom": "durand"},
    "abonne": Vrai,
    "formule": "premium",
    "articles": [
        {"nom": "clavier", "prix": 49.9, "promotion": Faux},
        {"nom": "souris", "prix": 19.95, "promotion": Vrai}
    ],
    "total": 69.85
}
afficher(gabarits.rendre(modele, donnees))

afficher(gabarits.rendre("Bonjour {{ nom | majuscule }} !", {"nom": "frython"}))
afficher(gabarits.rendre("{% si x > 2 %}grand{% sinonsi x == 2 %}égal{% sinon %}petit{% finsi %}", {"x": 2}))
afficher(gabarits.rendre("{% pour n dans liste %}{{ n }}{% si non boucle.dernier %}, {% finsi %}{% finpour %}", {"liste": [1, 2, 3]}))
afficher(gabarits.rendre("{{ valeur | defaut('aucune') }}", {"valeur": Rien}))
afficher(gabarits.rendre("{{ page | tronquer(12) }}", {"page": "Frython, le langage français"}))
afficher(gabarits.rendre("{{ html | echapper }}", {"html": "<strong>ok</strong>"}))

affirmer(gabarits.rendre("Bonjour {{ nom | majuscule }} !", {"nom": "frython"}) == "Bonjour FRYTHON !")
affirmer(gabarits.rendre("{% si x > 2 %}grand{% sinonsi x == 2 %}égal{% sinon %}petit{% finsi %}", {"x": 3}) == "grand")
affirmer(gabarits.rendre("{% pour n dans liste %}{{ n }}{% si non boucle.dernier %}, {% finsi %}{% finpour %}", {"liste": [1, 2, 3]}) == "1, 2, 3")
affirmer(gabarits.rendre("{{ valeur | defaut('aucune') }}", {"valeur": Rien}) == "aucune")
affirmer(gabarits.rendre("{{ liste | joindre(' - ') }}", {"liste": ["a", "b"]}) == "a - b")
affirmer(gabarits.rendre("{{ nom }}", {"nom": "Frython"}) == "Frython")
affirmer(gabarits.valider(modele))
affirmer(gabarits.echapper_html("<a>") == "&lt;a&gt;")
afficher("gabarits : démonstration OK")
