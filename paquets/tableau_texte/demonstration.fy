importer tableau_texte

"""Démonstration du paquet tableau_texte."""

personnes = [
    {"nom": "Alice", "age": 30, "ville": "Québec", "score": 95.5},
    {"nom": "Bob", "age": 25, "ville": "Montréal", "score": 88.0},
    {"nom": "Chloé", "age": 34, "ville": "Laval", "score": 91.25}
]

afficher("--- Style unicode ---")
afficher(tableau_texte.formater(personnes, alignements=["gauche", "droite", "gauche", "droite"]))

afficher("--- Style simple ---")
afficher(tableau_texte.formater(personnes, alignements=["gauche", "droite", "gauche", "droite"], bordures="simple"))

afficher("--- Style compact ---")
afficher(tableau_texte.formater(personnes, bordures="compact"))

afficher("--- Markdown ---")
afficher(tableau_texte.formater_markdown(personnes, alignements=["gauche", "centre", "gauche", "droite"]))

afficher("--- Sans en-têtes ---")
afficher(tableau_texte.formater([["a", "b"], ["c", "d"]], bordures="unicode"))

afficher("--- En-têtes première ligne ---")
afficher(tableau_texte.formater([["Produit", "Prix"], ["Café", 5], ["Thé", 4]], entetes=Vrai, bordures="simple"))

afficher("--- Dictionnaire ---")
afficher(tableau_texte.formater_dictionnaire({"langage": "Frython", "version": "2.4.0", "auteur": "Artleboss2"}))

lignes, entetes = tableau_texte.extraire_colonnes(personnes, Rien, ["nom", "score"])
afficher("Colonnes extraites :", entetes, lignes)
afficher("Largeurs :", tableau_texte.largeurs_colonnes(personnes))
afficher("Tronqué :", tableau_texte.tronquer_texte("Un texte beaucoup trop long", 14))
