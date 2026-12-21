importer barre_progression

"""Démonstration du paquet barre_progression."""

afficher(barre_progression.formater_barre(0, 10))
afficher(barre_progression.formater_barre(3, 10))
afficher(barre_progression.formater_barre(7, 10, 20))
afficher(barre_progression.formater_barre(10, 10))

afficher("Pourcentage :", barre_progression.pourcentage(3, 8), "%")
afficher("Compte :", barre_progression.formater_compte(42, 100))
afficher("Durée 45 s :", barre_progression.formater_duree(45))
afficher("Durée 125 s :", barre_progression.formater_duree(125))
afficher("Durée 3725 s :", barre_progression.formater_duree(3725))

afficher("Débit :", barre_progression.formater_debit(50, 10, "fichiers/s"))
afficher("Reste :", barre_progression.formater_duree(barre_progression.temps_restant(25, 100, 10)))
afficher(barre_progression.formater_progression(25, 100, 24, "Téléchargement", "terminé", 10))
afficher(barre_progression.resume(75, 100, 30, 24, "tâches"))

afficher("Phases de 4 :")
pour etape dans barre_progression.phases(4, 16):
    afficher(" ", etape)
