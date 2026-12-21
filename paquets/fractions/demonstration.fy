importer fractions

affirmer(fractions.simplifier(6, 8) == (3, 4))
affirmer(fractions.additionner((1, 2), (1, 3)) == (5, 6))
affirmer(fractions.vers_chaine((3, 4)) == "3/4")
afficher("fractions :", fractions.vers_chaine(fractions.additionner((1, 2), (1, 3))))
