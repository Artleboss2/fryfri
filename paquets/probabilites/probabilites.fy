#@@FRYFRI:PAQUET probabilites@@
# ==========================================================================
# FRYFRI — paquet « probabilites »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/probabilites/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer probabilites » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_probabilites():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "probabilites")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "probabilites.fy")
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

installer_probabilites()
afficher("Paquet « probabilites » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER probabilites.fy@@
#| """Paquet probabilites : combinatoire et statistiques descriptives.
#|
#| Utilisation :
#|     importer probabilites
#|     afficher(probabilites.combinaisons(5, 2))
#| """
#|
#| de probabilites.combinatoire importer factorielle, permutations, arrangements, combinaisons, coefficient_binomial, triangle_pascal
#| de probabilites.statistiques_desc importer moyenne, mediane, variance, ecart_type, quantile, frequences, esperance, mode
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER combinatoire.fy@@
#| """Combinatoire : factorielles, arrangements, permutations et combinaisons."""
#|
#|
#| def factorielle(n):
#|     """n! pour un entier n positif ou nul."""
#|     si n < 0:
#|         lever ErreurValeur("la factorielle exige un entier positif ou nul")
#|     resultat = 1
#|     pour i dans intervalle(2, n + 1):
#|         resultat *= i
#|     retourner resultat
#|
#|
#| def permutations(n):
#|     """Nombre de permutations de n éléments (n!)."""
#|     retourner factorielle(n)
#|
#|
#| def arrangements(n, k):
#|     """Nombre d'arrangements de k éléments parmi n, sans répétition."""
#|     si k < 0 ou n < 0 ou k > n:
#|         lever ErreurValeur("il faut 0 <= k <= n")
#|     resultat = 1
#|     pour i dans intervalle(n - k + 1, n + 1):
#|         resultat *= i
#|     retourner resultat
#|
#|
#| def combinaisons(n, k):
#|     """Nombre de combinaisons de k éléments parmi n."""
#|     si k < 0 ou n < 0 ou k > n:
#|         lever ErreurValeur("il faut 0 <= k <= n")
#|     si k > n - k:
#|         k = n - k
#|     resultat = 1
#|     pour i dans intervalle(1, k + 1):
#|         resultat = resultat * (n - k + i) // i
#|     retourner resultat
#|
#|
#| def coefficient_binomial(n, k):
#|     """Coefficient binomial C(n, k), alias de combinaisons."""
#|     retourner combinaisons(n, k)
#|
#|
#| def triangle_pascal(n):
#|     """Renvoie les n+1 premières lignes du triangle de Pascal."""
#|     lignes = []
#|     pour i dans intervalle(n + 1):
#|         lignes.ajouter([combinaisons(i, j) pour j dans intervalle(i + 1)])
#|     retourner lignes
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER statistiques_desc.fy@@
#| """Statistiques descriptives et espérance pour le paquet probabilites."""
#|
#|
#| def moyenne(valeurs):
#|     """Moyenne arithmétique d'une liste de nombres."""
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("la liste ne peut pas être vide")
#|     retourner somme(valeurs) / longueur(valeurs)
#|
#|
#| def mediane(valeurs):
#|     """Médiane d'une liste de nombres."""
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("la liste ne peut pas être vide")
#|     tries = trier(valeurs)
#|     n = longueur(tries)
#|     milieu = n // 2
#|     si n % 2 == 1:
#|         retourner tries[milieu]
#|     retourner (tries[milieu - 1] + tries[milieu]) / 2
#|
#|
#| def variance(valeurs, echantillon=Faux):
#|     """Variance ; utilise la correction de Bessel si echantillon=Vrai."""
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("la liste ne peut pas être vide")
#|     n = longueur(valeurs)
#|     si echantillon et n < 2:
#|         lever ErreurValeur("il faut au moins deux valeurs pour un échantillon")
#|     moy = moyenne(valeurs)
#|     diviseur = n - 1 si echantillon sinon n
#|     retourner somme([(x - moy) ** 2 pour x dans valeurs]) / diviseur
#|
#|
#| def ecart_type(valeurs, echantillon=Faux):
#|     """Écart-type, racine carrée de la variance."""
#|     retourner variance(valeurs, echantillon) ** 0.5
#|
#|
#| def quantile(valeurs, p):
#|     """Quantile par interpolation linéaire, avec 0 <= p <= 1."""
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("la liste ne peut pas être vide")
#|     si p < 0 ou p > 1:
#|         lever ErreurValeur("le quantile doit être compris entre 0 et 1")
#|     tries = trier(valeurs)
#|     position = p * (longueur(tries) - 1)
#|     bas = entier(position)
#|     haut = plafond_local(position)
#|     si bas == haut:
#|         retourner tries[bas]
#|     poids = position - bas
#|     retourner tries[bas] * (1 - poids) + tries[haut] * poids
#|
#|
#| def plafond_local(x):
#|     """Plafond entier sans module externe."""
#|     i = entier(x)
#|     si x > i:
#|         retourner i + 1
#|     retourner i
#|
#|
#| def frequences(valeurs):
#|     """Dictionnaire valeur -> nombre d'occurrences."""
#|     compteurs = {}
#|     pour v dans valeurs:
#|         compteurs[v] = compteurs.obtenir(v, 0) + 1
#|     retourner compteurs
#|
#|
#| def esperance(valeurs, probabilites):
#|     """Espérance d'une variable aléatoire discrète."""
#|     si longueur(valeurs) != longueur(probabilites):
#|         lever ErreurValeur("valeurs et probabilités doivent avoir la même taille")
#|     total = 0.0
#|     pour i dans intervalle(longueur(valeurs)):
#|         total += valeurs[i] * probabilites[i]
#|     retourner total
#|
#|
#| def mode(valeurs):
#|     """Valeur la plus fréquente ; en cas d'égalité, la plus petite."""
#|     freq = frequences(valeurs)
#|     meilleure = Rien
#|     meilleur_compte = -1
#|     pour v, compte dans freq.elements():
#|         si compte > meilleur_compte ou (compte == meilleur_compte et v < meilleure):
#|             meilleure = v
#|             meilleur_compte = compte
#|     retourner meilleure
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
