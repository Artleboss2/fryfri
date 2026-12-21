importer probabilites

affirmer(probabilites.factorielle(5) == 120)
affirmer(probabilites.combinaisons(5, 2) == 10)
affirmer(probabilites.mediane([3, 1, 2]) == 2)
affirmer(absolu(probabilites.esperance([1, 2, 3], [0.2, 0.5, 0.3]) - 2.1) < 0.0001)
afficher("probabilites :", probabilites.combinaisons(5, 2))
