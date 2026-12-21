importer chemins

"""Démonstration du paquet chemins."""

afficher("Joindre :", chemins.joindre("projets", "frython", "main.fy"))
afficher("Liste :", chemins.joindre_tout(["docs", "guide", "index.html"]))
afficher("Normaliser :", chemins.normaliser("docs/./guide//intro.md"))
afficher("Avec parent :", chemins.normaliser("projets/frython/" + ".." + "/fryfri"))
afficher("Antislash :", chemins.normaliser("dossier\\sous_dossier\\document.txt"))

chemin = "projets/frython/exemples/calcul.fy"
afficher("Nom :", chemins.nom_fichier(chemin))
afficher("Sans extension :", chemins.nom_sans_extension(chemin))
afficher("Extension :", chemins.extension(chemin))
afficher("Parent :", chemins.dossier_parent(chemin))
afficher("Remplacer :", chemins.remplacer_extension(chemin, "txt"))
afficher("Ajouter :", chemins.ajouter_extension("notes", ".md"))
afficher("Absolu :", chemins.est_absolu("/docs/guide"), "| Relatif :", chemins.est_relatif("docs/lisezmoi.md"))
afficher("Racine :", chemins.racine("C:/Frython/main.fy"))
afficher("Parties :", chemins.parties("/docs/guide/paquets"))

details = chemins.analyser(chemin)
afficher("Détails :", details["nom"], details["extension"], details["parent"])
afficher("Dans projets :", chemins.est_dans(chemin, "projets/frython"))
