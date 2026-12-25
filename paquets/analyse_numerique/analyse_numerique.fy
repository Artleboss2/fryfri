#@@FRYFRI:PAQUET analyse_numerique@@
# ==========================================================================
# FRYFRI — paquet « analyse_numerique »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/analyse_numerique/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer analyse_numerique » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_analyse_numerique():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "analyse_numerique")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "analyse_numerique.fy")
    si fichiers.existe(ancien):
        fichiers.effacer(ancien)
    si fichiers.existe(dossier):
        fichiers.effacer(dossier)
    fichiers.creer_dossier(dossier)
    courant = Rien
    contenu = []
    pour ligne dans lignes:
        ligne = ligne.remplacer("\r", "")
        si ligne.commencer_par("#@@FRYFRI:FICHIER "):
            morceau = ligne[18:]
            courant = morceau[0:longueur(morceau) - 2]
            contenu = []
        sinonsi ligne == "#@@FRYFRI:FIN_FICHIER@@":
            si courant != Rien:
                cible = fichiers.joindre(dossier, courant)
                parent = fichiers.dossier_parent(cible)
                si non fichiers.existe(parent):
                    fichiers.creer_dossier(parent)
                fichiers.ecrire_texte(cible, "\n".joindre(contenu) + "\n")
                courant = Rien
                contenu = []
        sinonsi courant != Rien:
            si ligne.commencer_par("#| "):
                contenu.append(ligne[3:])
            sinonsi ligne == "#|":
                contenu.append("")
            sinon:
                contenu.append(ligne)

installer_analyse_numerique()
afficher("Paquet « analyse_numerique » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER analyse_numerique.fy@@
#| """Paquet analyse_numerique : intégration, racines et interpolation.
#|
#| Inspiré de scipy, écrit en Frython pur. Les fonctions acceptent des fonctions
#| Frython (définies avec def ou lambda) et des listes de nombres.
#|
#| Utilisation :
#|     importer analyse_numerique
#|     afficher(analyse_numerique.trapezes(lambda x: x * x, 0, 3, 1000))
#| """
#|
#|
#| def _verifier_nombre(valeur, nom="valeur"):
#|     si type(valeur) != type(1) et type(valeur) != type(1.0):
#|         lever ErreurType(nom + " doit être un nombre")
#|
#|
#| def _verifier_entier(valeur, nom, minimum):
#|     si type(valeur) != type(1) or valeur < minimum:
#|         lever ErreurValeur(nom + " doit être un entier supérieur ou égal à " + chaine(minimum))
#|
#|
#| def _verifier_tableaux(xs, ys):
#|     si type(xs) != type([]) ou type(ys) != type([]):
#|         lever ErreurType("xs et ys doivent être des listes")
#|     si longueur(xs) != longueur(ys):
#|         lever ErreurValeur("xs et ys doivent avoir la même longueur")
#|     si longueur(xs) < 2:
#|         lever ErreurValeur("il faut au moins deux points")
#|     pour i dans intervalle(longueur(xs)):
#|         _verifier_nombre(xs[i], "xs[" + chaine(i) + "]")
#|         _verifier_nombre(ys[i], "ys[" + chaine(i) + "]")
#|     pour i dans intervalle(1, longueur(xs)):
#|         si xs[i] <= xs[i - 1]:
#|             lever ErreurValeur("xs doit être strictement croissant")
#|
#|
#| def trapezes(fonction, a, b, n=100):
#|     """Intégrale approchée par la méthode des trapèzes."""
#|     _verifier_nombre(a, "a")
#|     _verifier_nombre(b, "b")
#|     _verifier_entier(n, "n", 1)
#|     si a == b:
#|         retourner 0.0
#|     h = (b - a) / n
#|     total = (fonction(a) + fonction(b)) / 2.0
#|     pour i dans intervalle(1, n):
#|         total += fonction(a + i * h)
#|     retourner total * h
#|
#|
#| def simpson(fonction, a, b, n=100):
#|     """Intégrale approchée par la méthode de Simpson (n pair)."""
#|     _verifier_nombre(a, "a")
#|     _verifier_nombre(b, "b")
#|     _verifier_entier(n, "n", 2)
#|     si n % 2 != 0:
#|         lever ErreurValeur("n doit être pair pour la méthode de Simpson")
#|     si a == b:
#|         retourner 0.0
#|     h = (b - a) / n
#|     total = fonction(a) + fonction(b)
#|     pour i dans intervalle(1, n):
#|         if i % 2 == 1:
#|             total += 4.0 * fonction(a + i * h)
#|         sinon:
#|             total += 2.0 * fonction(a + i * h)
#|     retourner total * h / 3.0
#|
#|
#| def derivee(fonction, x, pas=0.00001):
#|     """Dérivée approchée par différence centrée."""
#|     _verifier_nombre(x, "x")
#|     si pas <= 0:
#|         lever ErreurValeur("le pas doit être strictement positif")
#|     retourner (fonction(x + pas) - fonction(x - pas)) / (2.0 * pas)
#|
#|
#| def derivee_seconde(fonction, x, pas=0.0001):
#|     """Dérivée seconde approchée par différence centrée."""
#|     _verifier_nombre(x, "x")
#|     si pas <= 0:
#|         lever ErreurValeur("le pas doit être strictement positif")
#|     retourner (fonction(x + pas) - 2.0 * fonction(x) + fonction(x - pas)) / (pas * pas)
#|
#|
#| def dichotomie(fonction, a, b, tolerance=0.000000001, iterations_max=200):
#|     """Cherche un zéro de la fonction sur [a, b] par dichotomie."""
#|     _verifier_nombre(a, "a")
#|     _verifier_nombre(b, "b")
#|     si a >= b:
#|         lever ErreurValeur("il faut a < b")
#|     si tolerance <= 0:
#|         lever ErreurValeur("la tolérance doit être strictement positive")
#|     _verifier_entier(iterations_max, "iterations_max", 1)
#|     valeur_a = fonction(a)
#|     valeur_b = fonction(b)
#|     si valeur_a == 0:
#|         retourner a
#|     si valeur_b == 0:
#|         retourner b
#|     si valeur_a * valeur_b > 0:
#|         lever ErreurValeur("la fonction ne change pas de signe sur l'intervalle")
#|     gauche = a
#|     droite = b
#|     gauche_valeur = valeur_a
#|     pour iteration dans intervalle(iterations_max):
#|         milieu = (gauche + droite) / 2.0
#|         valeur_milieu = fonction(milieu)
#|         si absolu(valeur_milieu) < tolerance ou (droite - gauche) / 2.0 < tolerance:
#|             retourner milieu
#|         si gauche_valeur * valeur_milieu < 0:
#|             droite = milieu
#|         sinon:
#|             gauche = milieu
#|             gauche_valeur = valeur_milieu
#|     lever ErreurValeur("dichotomie non convergée après " + chaine(iterations_max) + " itérations")
#|
#|
#| def bissection(fonction, a, b, tolerance=0.000000001, iterations_max=200):
#|     """Alias de dichotomie."""
#|     retourner dichotomie(fonction, a, b, tolerance, iterations_max)
#|
#|
#| def newton(fonction, derivee_fonction, x0, tolerance=0.000000001, iterations_max=100):
#|     """Cherche un zéro par la méthode de Newton-Raphson."""
#|     _verifier_nombre(x0, "x0")
#|     si tolerance <= 0:
#|         lever ErreurValeur("la tolérance doit être strictement positive")
#|     _verifier_entier(iterations_max, "iterations_max", 1)
#|     x = x0
#|     pour iteration dans intervalle(iterations_max):
#|         fx = fonction(x)
#|         si absolu(fx) < tolerance:
#|             retourner x
#|         pente = derivee_fonction(x)
#|         si absolu(pente) < 1e-15:
#|             lever ErreurValeur("dérivée nulle : méthode de Newton impossible")
#|         suivant = x - fx / pente
#|         si absolu(suivant - x) < tolerance:
#|             retourner suivant
#|         x = suivant
#|     lever ErreurValeur("méthode de Newton non convergée après " + chaine(iterations_max) + " itérations")
#|
#|
#| def point_fixe(fonction, x0, tolerance=0.000000001, iterations_max=200):
#|     """Cherche un point fixe x = fonction(x) par itération."""
#|     _verifier_nombre(x0, "x0")
#|     si tolerance <= 0:
#|         lever ErreurValeur("la tolérance doit être strictement positive")
#|     _verifier_entier(iterations_max, "iterations_max", 1)
#|     x = x0
#|     pour iteration dans intervalle(iterations_max):
#|         suivant = fonction(x)
#|         si absolu(suivant - x) < tolerance:
#|             retourner suivant
#|         x = suivant
#|     lever ErreurValeur("point fixe non trouvé après " + chaine(iterations_max) + " itérations")
#|
#|
#| def interpolation_lineaire(xs, ys, x):
#|     """Interpole linéairement y en x à partir des points (xs, ys)."""
#|     _verifier_tableaux(xs, ys)
#|     _verifier_nombre(x, "x")
#|     if x < xs[0] or x > xs[longueur(xs) - 1]:
#|         lever ErreurValeur("x hors de l'intervalle d'interpolation")
#|     pour i dans intervalle(longueur(xs)):
#|         si x == xs[i]:
#|             retourner ys[i]
#|     pour i dans intervalle(1, longueur(xs)):
#|         si xs[i - 1] <= x et x <= xs[i]:
#|             pente = (ys[i] - ys[i - 1]) / (xs[i] - xs[i - 1])
#|             retourner ys[i - 1] + pente * (x - xs[i - 1])
#|     retourner ys[longueur(ys) - 1]
#|
#|
#| def integrale_table(xs, ys):
#|     """Intégrale approchée d'une table de points par la méthode des trapèzes."""
#|     _verifier_tableaux(xs, ys)
#|     total = 0.0
#|     pour i dans intervalle(1, longueur(xs)):
#|         total += (xs[i] - xs[i - 1]) * (ys[i] + ys[i - 1]) / 2.0
#|     retourner total
#|
#|
#| def moindres_carres(xs, ys):
#|     """Ajuste une droite y = pente·x + ordonnee par moindres carrés."""
#|     _verifier_tableaux(xs, ys)
#|     n = longueur(xs)
#|     moyenne_x = somme(xs) / n
#|     moyenne_y = somme(ys) / n
#|     numerateur = 0.0
#|     denominateur = 0.0
#|     pour i dans intervalle(n):
#|         dx = xs[i] - moyenne_x
#|         numerateur += dx * (ys[i] - moyenne_y)
#|         denominateur += dx * dx
#|     si denominateur == 0:
#|         lever ErreurValeur("impossible d'ajuster une droite : valeurs de x identiques")
#|     pente = numerateur / denominateur
#|     ordonnee = moyenne_y - pente * moyenne_x
#|     retourner {"pente": pente, "ordonnee": ordonnee}
#|
#|
#| def polynome_evaluer(coefficients, x):
#|     """Évalue un polynôme (coefficients du degré le plus haut au plus bas)."""
#|     si type(coefficients) != type([]) ou longueur(coefficients) == 0:
#|         lever ErreurValeur("les coefficients doivent être une liste non vide")
#|     _verifier_nombre(x, "x")
#|     resultat = 0.0
#|     pour coefficient dans coefficients:
#|         _verifier_nombre(coefficient, "coefficient")
#|         resultat = resultat * x + coefficient
#|     retourner resultat
#|
#|
#| def polynome_derivee(coefficients):
#|     """Renvoie les coefficients du polynôme dérivé."""
#|     si type(coefficients) != type([]) ou longueur(coefficients) == 0:
#|         lever ErreurValeur("les coefficients doivent être une liste non vide")
#|     si longueur(coefficients) == 1:
#|         retourner [0]
#|     degre = longueur(coefficients) - 1
#|     resultat = []
#|     pour i dans intervalle(degre):
#|         _verifier_nombre(coefficients[i], "coefficient")
#|         resultat.ajouter(coefficients[i] * (degre - i))
#|     retourner resultat
#|
#|
#| def moyenne_mobile(valeurs, fenetre):
#|     """Moyenne glissante d'une liste de nombres sur une fenêtre donnée."""
#|     si type(valeurs) != type([]) or longueur(valeurs) == 0:
#|         lever ErreurValeur("la liste de valeurs ne peut pas être vide")
#|     _verifier_entier(fenetre, "fenetre", 1)
#|     si fenetre > longueur(valeurs):
#|         lever ErreurValeur("la fenêtre dépasse la longueur de la liste")
#|     pour i dans intervalle(longueur(valeurs)):
#|         _verifier_nombre(valeurs[i], "valeur")
#|     resultat = []
#|     total = 0.0
#|     pour i dans intervalle(longueur(valeurs)):
#|         total += valeurs[i]
#|         si i >= fenetre:
#|             total -= valeurs[i - fenetre]
#|         si i >= fenetre - 1:
#|             resultat.ajouter(total / fenetre)
#|     retourner resultat
#|
#|
#| def ecart_type(valeurs):
#|     """Écart-type de population d'une liste de nombres."""
#|     si type(valeurs) != type([]) or longueur(valeurs) == 0:
#|         lever ErreurValeur("la liste de valeurs ne peut pas être vide")
#|     pour i dans intervalle(longueur(valeurs)):
#|         _verifier_nombre(valeurs[i], "valeur")
#|     moyenne = somme(valeurs) / longueur(valeurs)
#|     total = 0.0
#|     pour valeur dans valeurs:
#|         ecart = valeur - moyenne
#|         total += ecart * ecart
#|     retourner (total / longueur(valeurs)) ** 0.5
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
