importer couleurs_terminal

"""Démonstration du paquet couleurs_terminal."""

afficher(couleurs_terminal.couleur("Succès", "vert"))
afficher(couleurs_terminal.couleur("Avertissement", "jaune"))
afficher(couleurs_terminal.couleur("Erreur", "rouge"))
afficher(couleurs_terminal.gras(couleurs_terminal.couleur("Important", "rouge")))
afficher(couleurs_terminal.colorer("Sélection", "noir", "cyan", ["gras", "souligne"]))
afficher(couleurs_terminal.bandeau("Frython", "blanc", "bleu", 24))

texte_colore = couleurs_terminal.couleur("Texte coloré", "magenta")
afficher("Texte sans codes :", couleurs_terminal.depouiller(texte_colore))
afficher("Code rouge :", couleurs_terminal.code_couleur("rouge") == caractere(27) + "[31m")
afficher("Désactivé :", couleurs_terminal.couleur("Sans couleur", "vert", Faux))
afficher("Couleurs :", couleurs_terminal.nuances())
afficher("Styles :", couleurs_terminal.styles_disponibles())
