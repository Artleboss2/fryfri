#@@FRYFRI:PAQUET graphiques_texte@@
# ==========================================================================
# FRYFRI — paquet « graphiques_texte »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/graphiques_texte/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer graphiques_texte » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_graphiques_texte():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "graphiques_texte")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "graphiques_texte.fy")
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

installer_graphiques_texte()
afficher("Paquet « graphiques_texte » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER graphiques_texte.fy@@
#| """Paquet graphiques_texte : graphiques en texte dans le terminal.
#|
#| Inspiré de matplotlib, écrit en Frython pur. Les fonctions renvoient des
#| chaînes de caractères prêtes à afficher : barres, histogrammes, courbes,
#| sparklines et nuages de points.
#|
#| Utilisation :
#|     importer graphiques_texte
#|     afficher(graphiques_texte.barres_horizontales({"janvier": 120, "février": 80}))
#| """
#|
#|
#| def _est_nombre(valeur):
#|     retourner type(valeur) == type(1) ou type(valeur) == type(1.0)
#|
#|
#| def _nombre_court(valeur):
#|     si type(valeur) == type(1):
#|         retourner chaine(valeur)
#|     retourner chaine(arrondir(valeur, 2))
#|
#|
#| def _verifier_serie(valeurs):
#|     si type(valeurs) != type([]):
#|         lever ErreurType("les valeurs doivent être une liste de nombres")
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("la liste de valeurs ne peut pas être vide")
#|     pour valeur dans valeurs:
#|         si non _est_nombre(valeur):
#|             lever ErreurType("les valeurs doivent être des nombres : " + chaine(valeur))
#|
#|
#| def _paires(donnees):
#|     paires = []
#|     si type(donnees) == type({}):
#|         pour cle dans donnees.cles():
#|             paires.ajouter((chaine(cle), donnees[cle]))
#|     sinonsi type(donnees) == type([]):
#|         pour element dans donnees:
#|             si (type(element) != type([]) et type(element) != type(())) ou longueur(element) != 2:
#|                 lever ErreurType("chaque élément doit être un couple (étiquette, valeur)")
#|             paires.ajouter((chaine(element[0]), element[1]))
#|     sinon:
#|         lever ErreurType("les données doivent être un dictionnaire ou une liste de couples")
#|     si longueur(paires) == 0:
#|         lever ErreurValeur("aucune donnée à représenter")
#|     pour paire dans paires:
#|         si non _est_nombre(paire[1]):
#|             lever ErreurType("la valeur de « " + paire[0] + " » doit être un nombre")
#|     retourner paires
#|
#|
#| def resume_serie(valeurs):
#|     """Renvoie nombre, minimum, maximum, moyenne et total d'une série de nombres."""
#|     _verifier_serie(valeurs)
#|     total = somme(valeurs)
#|     retourner {
#|         "nombre": longueur(valeurs),
#|         "minimum": minimum(valeurs),
#|         "maximum": maximum(valeurs),
#|         "moyenne": total / longueur(valeurs),
#|         "total": total
#|     }
#|
#|
#| def barres_horizontales(donnees, largeur=40, caractere="█"):
#|     """Barres horizontales alignées : dictionnaire étiquette → valeur, ou liste de couples."""
#|     paires = _paires(donnees)
#|     si type(largeur) != type(1) ou largeur <= 0:
#|         lever ErreurValeur("la largeur doit être un entier strictement positif")
#|     maximum_valeur = 0
#|     pour paire dans paires:
#|         si paire[1] < 0:
#|             lever ErreurValeur("les valeurs négatives ne sont pas prises en charge")
#|         si paire[1] > maximum_valeur:
#|             maximum_valeur = paire[1]
#|     largeur_etiquette = 0
#|     pour paire dans paires:
#|         si longueur(paire[0]) > largeur_etiquette:
#|             largeur_etiquette = longueur(paire[0])
#|     lignes = []
#|     pour paire dans paires:
#|         si maximum_valeur == 0:
#|             taille_barre = 0
#|         sinon:
#|             taille_barre = entier(paire[1] / maximum_valeur * largeur + 0.5)
#|             si paire[1] > 0 et taille_barre < 1:
#|                 taille_barre = 1
#|         barre = caractere * taille_barre
#|         texte = paire[0].aligner_droite(largeur_etiquette) + " │ " + barre.aligner_gauche(largeur) + " " + _nombre_court(paire[1])
#|         lignes.ajouter(texte.supprimer_espaces_droite())
#|     retourner "\n".joindre(lignes)
#|
#|
#| def barres_verticales(donnees, hauteur=10, caractere="█"):
#|     """Barres verticales en texte : dictionnaire étiquette → valeur, ou liste de couples."""
#|     paires = _paires(donnees)
#|     si type(hauteur) != type(1) ou hauteur <= 0:
#|         lever ErreurValeur("la hauteur doit être un entier strictement positif")
#|     maximum_valeur = 0
#|     pour paire dans paires:
#|         si paire[1] < 0:
#|             lever ErreurValeur("les valeurs négatives ne sont pas prises en charge")
#|         si paire[1] > maximum_valeur:
#|             maximum_valeur = paire[1]
#|     hauteurs = []
#|     pour paire dans paires:
#|         si maximum_valeur == 0:
#|             hauteurs.ajouter(0)
#|         sinon:
#|             hauteurs.ajouter(entier(paire[1] / maximum_valeur * hauteur + 0.5))
#|     largeur_colonne = 1
#|     pour paire dans paires:
#|         si longueur(paire[0]) > largeur_colonne:
#|             largeur_colonne = longueur(paire[0])
#|     largeur_colonne += 2
#|     lignes = []
#|     pour niveau dans intervalle(hauteur, 0, -1):
#|         cellules = []
#|         pour i dans intervalle(longueur(paires)):
#|             texte = " " * largeur_colonne
#|             si hauteurs[i] >= niveau:
#|                 texte = caractere.centrer(largeur_colonne)
#|             cellules.ajouter(texte)
#|         lignes.ajouter("".joindre(cellules).supprimer_espaces_droite())
#|     etiquettes = []
#|     pour paire dans paires:
#|         etiquettes.ajouter(paire[0].centrer(largeur_colonne))
#|     lignes.ajouter("".joindre(etiquettes).supprimer_espaces_droite())
#|     retourner "\n".joindre(lignes)
#|
#|
#| def sparkline(valeurs, caracteres="▁▂▃▄▅▆▇█"):
#|     """Mini-courbe d'une seule ligne : un caractère par valeur."""
#|     _verifier_serie(valeurs)
#|     si longueur(caracteres) < 2:
#|         lever ErreurValeur("il faut au moins deux caractères pour la sparkline")
#|     minimum_valeur = minimum(valeurs)
#|     maximum_valeur = maximum(valeurs)
#|     morceaux = []
#|     pour valeur dans valeurs:
#|         si maximum_valeur == minimum_valeur:
#|             index = longueur(caracteres) // 2
#|         sinon:
#|             index = entier((valeur - minimum_valeur) / (maximum_valeur - minimum_valeur) * (longueur(caracteres) - 1) + 0.5)
#|         morceaux.ajouter(caracteres[index])
#|     retourner "".joindre(morceaux)
#|
#|
#| def _grille(largeur, hauteur):
#|     lignes = []
#|     pour y dans intervalle(hauteur):
#|         ligne = []
#|         pour x dans intervalle(largeur):
#|             ligne.ajouter(" ")
#|         lignes.ajouter(ligne)
#|     retourner lignes
#|
#|
#| def _rendre_grille(grille):
#|     lignes = []
#|     pour ligne dans grille:
#|         lignes.ajouter("│ " + "".joindre(ligne))
#|     retourner "\n".joindre(lignes)
#|
#|
#| def courbe(valeurs, largeur=60, hauteur=15, caractere="●"):
#|     """Trace une courbe en texte : une colonne par pas, axe vertical à gauche."""
#|     _verifier_serie(valeurs)
#|     si type(largeur) != type(1) ou type(hauteur) != type(1) ou largeur < 2 ou hauteur < 2:
#|         lever ErreurValeur("la largeur et la hauteur doivent être des entiers au moins égaux à 2")
#|     minimum_valeur = minimum(valeurs)
#|     maximum_valeur = maximum(valeurs)
#|     grille = _grille(largeur, hauteur)
#|     n = longueur(valeurs)
#|     pour col dans intervalle(largeur):
#|         si n == 1:
#|             index = 0
#|         sinon:
#|             index = entier(col * (n - 1) / (largeur - 1) + 0.5)
#|         valeur = valeurs[index]
#|         si maximum_valeur == minimum_valeur:
#|             rangee = hauteur // 2
#|         sinon:
#|             rangee = hauteur - 1 - entier((valeur - minimum_valeur) / (maximum_valeur - minimum_valeur) * (hauteur - 1) + 0.5)
#|         grille[rangee][col] = caractere
#|     retourner _rendre_grille(grille)
#|
#|
#| def nuage_points(points, largeur=50, hauteur=20, caractere="•"):
#|     """Trace un nuage de points (x, y) normalisé dans une grille en texte."""
#|     si type(points) != type([]) or longueur(points) == 0:
#|         lever ErreurValeur("le nuage de points attend une liste non vide de couples (x, y)")
#|     if type(largeur) != type(1) or type(hauteur) != type(1) or largeur < 2 or hauteur < 2:
#|         lever ErreurValeur("la largeur et la hauteur doivent être des entiers au moins égaux à 2")
#|     xs = []
#|     ys = []
#|     pour point dans points:
#|         si (type(point) != type([]) et type(point) != type(())) ou longueur(point) != 2:
#|             lever ErreurType("chaque point doit être un couple (x, y)")
#|         si non _est_nombre(point[0]) ou non _est_nombre(point[1]):
#|             lever ErreurType("les coordonnées doivent être des nombres")
#|         xs.ajouter(point[0])
#|         ys.ajouter(point[1])
#|     minimum_x = minimum(xs)
#|     maximum_x = maximum(xs)
#|     minimum_y = minimum(ys)
#|     maximum_y = maximum(ys)
#|     grille = _grille(largeur, hauteur)
#|     pour i dans intervalle(longueur(points)):
#|         si maximum_x == minimum_x:
#|             col = largeur // 2
#|         sinon:
#|             col = entier((xs[i] - minimum_x) / (maximum_x - minimum_x) * (largeur - 1) + 0.5)
#|         si maximum_y == minimum_y:
#|             rangee = hauteur // 2
#|         sinon:
#|             rangee = hauteur - 1 - entier((ys[i] - minimum_y) / (maximum_y - minimum_y) * (hauteur - 1) + 0.5)
#|         grille[rangee][col] = caractere
#|     retourner _rendre_grille(grille)
#|
#|
#| def histogramme(valeurs, bacs=10, largeur=40, caractere="█"):
#|     """Histogramme en texte : comptes par intervalle de valeurs."""
#|     _verifier_serie(valeurs)
#|     si type(bacs) != type(1) ou bacs <= 0:
#|         lever ErreurValeur("le nombre de bacs doit être un entier strictement positif")
#|     si type(largeur) != type(1) ou largeur <= 0:
#|         lever ErreurValeur("la largeur doit être un entier strictement positif")
#|     minimum_valeur = minimum(valeurs)
#|     maximum_valeur = maximum(valeurs)
#|     comptes = []
#|     pour i dans intervalle(bacs):
#|         comptes.ajouter(0)
#|     etiquettes = []
#|     si maximum_valeur == minimum_valeur:
#|         comptes[0] = longueur(valeurs)
#|         etiquettes.ajouter(_nombre_court(minimum_valeur))
#|     sinon:
#|         pas = (maximum_valeur - minimum_valeur) / bacs
#|         pour valeur dans valeurs:
#|             index = entier((valeur - minimum_valeur) / pas)
#|             si index >= bacs:
#|                 index = bacs - 1
#|             si index < 0:
#|                 index = 0
#|             comptes[index] += 1
#|         pour i dans intervalle(bacs):
#|             debut = minimum_valeur + i * pas
#|             fin = minimum_valeur + (i + 1) * pas
#|             si i == bacs - 1:
#|                 etiquettes.ajouter("[" + _nombre_court(debut) + ", " + _nombre_court(fin) + "]")
#|             sinon:
#|                 etiquettes.ajouter("[" + _nombre_court(debut) + ", " + _nombre_court(fin) + "[")
#|     maximum_compte = maximum(comptes)
#|     largeur_etiquette = 0
#|     pour etiquette dans etiquettes:
#|         si longueur(etiquette) > largeur_etiquette:
#|             largeur_etiquette = longueur(etiquette)
#|     lignes = []
#|     pour i dans intervalle(bacs):
#|         si maximum_compte == 0:
#|             taille_barre = 0
#|         sinon:
#|             taille_barre = entier(comptes[i] / maximum_compte * largeur + 0.5)
#|             si comptes[i] > 0 et taille_barre < 1:
#|                 taille_barre = 1
#|         barre = (caractere * taille_barre).aligner_gauche(largeur)
#|         lignes.ajouter(etiquettes[i].aligner_droite(largeur_etiquette) + " │ " + barre + " " + chaine(comptes[i]))
#|     retourner "\n".joindre(lignes)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
