importer texte_emballage

"""Démonstration du paquet texte_emballage."""

texte = "Frython est un langage de programmation natif écrit en français. Il s'exécute sans Python et propose des paquets autonomes faciles à installer."

afficher("--- Emballé sur 32 caractères ---")
afficher(texte_emballage.emballer(texte, 32))

afficher("--- Indenté ---")
afficher(texte_emballage.indenter("Première ligne\nDeuxième ligne\n\nQuatrième ligne", "> "))

afficher("--- Tronqué ---")
afficher(texte_emballage.tronquer(texte, 40))
afficher(texte_emballage.tronquer("Court", 40))

afficher("--- Centré ---")
afficher("|" + texte_emballage.centrer("Frython", 30) + "|")
afficher("|" + texte_emballage.centrer("Frython", 30, "-") + "|")

afficher("--- Deux colonnes ---")
afficher(texte_emballage.colonnes(texte, 24, 2, 3))

afficher("--- Encadré ---")
afficher(texte_emballage.encadrer("Un message important dans un cadre.", 28))

afficher("--- Paragraphes ---")
paragraphes = texte_emballage.decouper_paragraphes("Premier paragraphe.\nToujours le premier.\n\nSecond paragraphe.\n")
afficher("Nombre de paragraphes :", longueur(paragraphes))
afficher("Mots :", texte_emballage.compter_mots(texte))

long_mot = texte_emballage.emballer("anticonstitutionnellement", 8, Vrai)
afficher("Mot long coupé :", long_mot.diviser("\n"))
