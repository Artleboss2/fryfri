importer statistiques

affirmer(statistiques.moyenne([2, 4, 6]) == 4)
affirmer(statistiques.maximum([2, 4, 6]) == 6)
affirmer(statistiques.minimum([2, 4, 6]) == 2)
affirmer(statistiques.etendue([2, 4, 6]) == 4)
affirmer(statistiques.normaliser([0, 5, 10]) == [0.0, 0.5, 1.0])
afficher("statistiques :", statistiques.moyenne([2, 4, 6]))
