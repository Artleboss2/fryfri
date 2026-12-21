importer pourcentages

affirmer(pourcentages.pourcentage(25, 200) == 12.5)
affirmer(pourcentages.remise(100, 20) == 80)
affirmer(pourcentages.montant_ttc(100, 15) == 115)
affirmer(absolu(pourcentages.interet_compose(1000, 10, 2) - 1210) < 0.0001)
afficher("pourcentages :", pourcentages.appliquer(200, 15))
