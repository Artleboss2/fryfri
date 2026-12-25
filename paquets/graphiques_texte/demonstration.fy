importer graphiques_texte

"""Démonstration du paquet graphiques_texte."""

ventes = {"janvier": 120, "février": 80, "mars": 150, "avril": 95}
afficher("Barres horizontales :")
afficher(graphiques_texte.barres_horizontales(ventes, 24))
afficher("\nBarres verticales :")
afficher(graphiques_texte.barres_verticales(ventes, 6))
afficher("\nSparkline :", graphiques_texte.sparkline([1, 3, 2, 5, 4, 6, 3, 7]))
afficher("\nCourbe :")
afficher(graphiques_texte.courbe([1, 3, 2, 5, 4, 6, 3, 7], 32, 8))
afficher("\nNuage de points :")
afficher(graphiques_texte.nuage_points([(1, 2), (2, 4), (3, 3), (4, 5), (5, 4)], 24, 8))
afficher("\nHistogramme :")
afficher(graphiques_texte.histogramme([1, 2, 2, 3, 3, 3, 4, 5], 4, 20))
afficher("\nRésumé :", graphiques_texte.resume_serie([2, 4, 6]))

affirmer(graphiques_texte.sparkline([1, 2, 3]) == "▁▅█")
affirmer(longueur(graphiques_texte.sparkline([5, 5, 5])) == 3)
affirmer(longueur(graphiques_texte.courbe([1, 2, 3], 20, 10).diviser("\n")) == 10)
affirmer(longueur(graphiques_texte.histogramme([1, 2, 3, 4], 4).diviser("\n")) == 4)
affirmer(longueur(graphiques_texte.barres_verticales({"a": 2, "b": 4}, 5).diviser("\n")) == 6)
affirmer(graphiques_texte.resume_serie([2, 4, 6])["moyenne"] == 4)
affirmer(graphiques_texte.resume_serie([2, 4, 6])["maximum"] == 6)
afficher("graphiques_texte : démonstration OK")
