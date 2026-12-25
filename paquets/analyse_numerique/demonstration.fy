importer analyse_numerique

"""Démonstration du paquet analyse_numerique."""

carre = lambda x: x * x
cube = lambda x: x * x * x
afficher("Intégrale de x² sur [0, 3] (trapèzes) :", arrondir(analyse_numerique.trapezes(carre, 0, 3, 1000), 6))
afficher("Intégrale de x² sur [0, 3] (Simpson) :", arrondir(analyse_numerique.simpson(carre, 0, 3, 1000), 6))
afficher("Dérivée de x³ en 2 :", arrondir(analyse_numerique.derivee(cube, 2), 4))
afficher("Dérivée seconde de x³ en 2 :", arrondir(analyse_numerique.derivee_seconde(cube, 2), 4))
afficher("Racine de x² − 2 (dichotomie) :", arrondir(analyse_numerique.dichotomie(lambda x: x * x - 2, 1, 2), 6))
afficher("Racine de x² − 2 (Newton) :", arrondir(analyse_numerique.newton(lambda x: x * x - 2, lambda x: 2 * x, 1.0), 6))
babylonien = lambda x: (x + 2 / x) / 2
afficher("Racine de 2 (point fixe) :", arrondir(analyse_numerique.point_fixe(babylonien, 1.0), 6))

xs = [1, 2, 3, 4]
ys = [3, 5, 7, 9]
afficher("Interpolation en 2.5 :", analyse_numerique.interpolation_lineaire(xs, ys, 2.5))
afficher("Intégrale de la table :", analyse_numerique.integrale_table(xs, ys))
droite = analyse_numerique.moindres_carres(xs, ys)
afficher("Moindres carrés : pente =", droite["pente"], ", ordonnée =", droite["ordonnee"])
afficher("Polynôme 2x² + 3x + 1 en 2 :", analyse_numerique.polynome_evaluer([2, 3, 1], 2))
afficher("Dérivée de 2x² + 3x + 1 :", analyse_numerique.polynome_derivee([2, 3, 1]))
afficher("Moyenne mobile (fenêtre 3) :", analyse_numerique.moyenne_mobile([1, 2, 3, 4, 5], 3))
afficher("Écart-type de [2, 4, 4, 4, 5, 5, 7, 9] :", analyse_numerique.ecart_type([2, 4, 4, 4, 5, 5, 7, 9]))

affirmer(absolu(analyse_numerique.simpson(carre, 0, 3, 200) - 9) < 1e-6)
affirmer(absolu(analyse_numerique.trapezes(carre, 0, 3, 2000) - 9) < 1e-4)
affirmer(absolu(analyse_numerique.derivee(cube, 2) - 12) < 1e-4)
affirmer(absolu(analyse_numerique.dichotomie(lambda x: x * x - 2, 1, 2) - 2 ** 0.5) < 1e-6)
affirmer(absolu(analyse_numerique.newton(lambda x: x * x - 2, lambda x: 2 * x, 1.0) - 2 ** 0.5) < 1e-6)
affirmer(analyse_numerique.interpolation_lineaire([0, 10], [0, 100], 5) == 50.0)
affirmer(absolu(analyse_numerique.integrale_table([0, 1, 2], [0, 1, 2]) - 2.0) < 1e-9)
affirmer(absolu(analyse_numerique.moindres_carres([1, 2, 3], [3, 5, 7])["pente"] - 2) < 1e-9)
affirmer(analyse_numerique.polynome_evaluer([2, 3, 1], 2) == 15)
affirmer(analyse_numerique.polynome_derivee([2, 3, 1]) == [4, 3])
affirmer(analyse_numerique.moyenne_mobile([1, 2, 3, 4], 2) == [1.5, 2.5, 3.5])
affirmer(absolu(analyse_numerique.ecart_type([2, 4, 4, 4, 5, 5, 7, 9]) - 2) < 1e-9)
afficher("analyse_numerique : démonstration OK")
