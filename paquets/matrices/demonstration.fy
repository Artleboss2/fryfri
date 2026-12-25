importer matrices

"""Démonstration du paquet matrices."""

a = [[2, 1], [1, 3]]
b = [[1, 0], [4, 2]]
afficher("A :")
afficher(matrices.formater(a))
afficher("Somme :")
afficher(matrices.formater(matrices.additionner(a, b)))
afficher("Produit :")
afficher(matrices.formater(matrices.multiplier(a, b)))
afficher("Transposée :")
afficher(matrices.formater(matrices.transposer(a)))
afficher("Déterminant de A :", matrices.determinant(a), "| Trace :", matrices.trace(a))
afficher("Inverse de A :")
afficher(matrices.formater(matrices.inverse(a), 4))
afficher("Identité :")
afficher(matrices.formater(matrices.puissance(a, 0)))
afficher("A au carré :")
afficher(matrices.formater(matrices.puissance(a, 2)))
solution = matrices.resoudre(a, [5, 10])
afficher("Solution de A·x = (5, 10) :", solution)
afficher("Norme de (3, 4) :", matrices.norme([3, 4]))
afficher("Symétrique :", matrices.est_symetrique(a), "| Carrée :", matrices.est_carree(a))

affirmer(matrices.est_egale(matrices.multiplier(a, matrices.inverse(a)), matrices.identite(2)))
affirmer(matrices.presque_egal(matrices.determinant(a), 5))
affirmer(matrices.presque_egal(solution[0], 1) et matrices.presque_egal(solution[1], 3))
affirmer(matrices.est_egale(matrices.transposer(matrices.transposer(a)), a))
affirmer(matrices.est_symetrique(a))
afficher("matrices : démonstration OK")
