#@@FRYFRI:PAQUET arbre_prefixes@@
# ==========================================================================
# FRYFRI — paquet « arbre_prefixes »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/arbre_prefixes/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer arbre_prefixes » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_arbre_prefixes():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "arbre_prefixes")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "arbre_prefixes.fy")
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

installer_arbre_prefixes()
afficher("Paquet « arbre_prefixes » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER arbre_prefixes.fy@@
#| """Paquet arbre_prefixes : arbre de préfixes (trie) pour recherches rapides.
#|
#| Inspiré de pygtrie. Chaque caractère est une arête d'un arbre ; ranger,
#| obtenir et retirer coûtent O(longueur de la clé), et la complétion ne parcourt
#| que la branche du préfixe demandé.
#|
#| Utilisation :
#|     importer arbre_prefixes
#|     arbre = arbre_prefixes.ArbrePrefixes({"frython": 1, "francais": 2})
#|     afficher(arbre.completer("fr"))
#| """
#|
#|
#| class _Noeud:
#|     def __init__(soi):
#|         soi.enfants = {}
#|         soi.present = Faux
#|         soi.valeur = Rien
#|         soi.cle = Rien
#|
#|
#| class ArbrePrefixes:
#|     """Arbre de préfixes associant des clés texte à des valeurs."""
#|
#|     def __init__(soi, entrees=Rien):
#|         soi.racine = _Noeud()
#|         soi.total = 0
#|         si entrees != Rien:
#|             si type(entrees) == type({}):
#|                 pour cle, valeur dans entrees.elements():
#|                     soi.ranger(cle, valeur)
#|             sinon:
#|                 pour cle dans entrees:
#|                     soi.ranger(cle, Rien)
#|
#|     def _verifier_cle(soi, cle):
#|         si type(cle) != type(""):
#|             lever ErreurType("une clé d'arbre doit être une chaîne")
#|
#|     def ranger(soi, cle, valeur=Rien):
#|         soi._verifier_cle(cle)
#|         noeud = soi.racine
#|         pour c dans cle:
#|             si c dans noeud.enfants:
#|                 noeud = noeud.enfants[c]
#|             sinon:
#|                 nouveau = _Noeud()
#|                 noeud.enfants[c] = nouveau
#|                 noeud = nouveau
#|         si non noeud.present:
#|             noeud.present = Vrai
#|             noeud.cle = cle
#|             soi.total += 1
#|         noeud.valeur = valeur
#|
#|     def _trouver(soi, cle):
#|         noeud = soi.racine
#|         pour c dans cle:
#|             si non (c dans noeud.enfants):
#|                 retourner Rien
#|             noeud = noeud.enfants[c]
#|         retourner noeud
#|
#|     def obtenir(soi, cle, defaut=Rien):
#|         soi._verifier_cle(cle)
#|         noeud = soi._trouver(cle)
#|         si noeud == Rien ou non noeud.present:
#|             retourner defaut
#|         retourner noeud.valeur
#|
#|     def contient(soi, cle):
#|         soi._verifier_cle(cle)
#|         noeud = soi._trouver(cle)
#|         retourner noeud != Rien et noeud.present
#|
#|     def retirer(soi, cle):
#|         soi._verifier_cle(cle)
#|         chemin = []
#|         noeud = soi.racine
#|         pour c dans cle:
#|             si non (c dans noeud.enfants):
#|                 retourner Faux
#|             chemin.ajouter((noeud, c))
#|             noeud = noeud.enfants[c]
#|         si non noeud.present:
#|             retourner Faux
#|         noeud.present = Faux
#|         noeud.valeur = Rien
#|         soi.total -= 1
#|         i = longueur(chemin) - 1
#|         tantque i >= 0:
#|             parent, c = chemin[i]
#|             enfant = parent.enfants[c]
#|             si enfant.present ou longueur(enfant.enfants) > 0:
#|                 casser
#|             parent.enfants.extraire(c)
#|             i -= 1
#|         retourner Vrai
#|
#|     def plus_long_prefixe(soi, cle):
#|         """Renvoie (préfixe, valeur) du plus long préfixe présent, ou Rien."""
#|         soi._verifier_cle(cle)
#|         noeud = soi.racine
#|         meilleur = Rien
#|         meilleur_texte = ""
#|         si noeud.present:
#|             meilleur = ("", noeud.valeur)
#|         position = 0
#|         pour c dans cle:
#|             position += 1
#|             si non (c dans noeud.enfants):
#|                 casser
#|             noeud = noeud.enfants[c]
#|             si noeud.present:
#|                 meilleur = (cle[:position], noeud.valeur)
#|         retourner meilleur
#|
#|     def _collecter(soi, noeud, limite):
#|         resultat = []
#|         pile = [noeud]
#|         tantque longueur(pile) > 0:
#|             courant = pile.extraire()
#|             si courant.present:
#|                 resultat.ajouter(courant.cle)
#|                 si limite != Rien et longueur(resultat) >= limite:
#|                     casser
#|             enfants = courant.enfants
#|             nombre = longueur(enfants)
#|             si nombre == 1:
#|                 cle_unique = enfants.cles()[0]
#|                 pile.ajouter(enfants[cle_unique])
#|             sinonsi nombre > 1:
#|                 cles_enfants = trier(enfants.cles())
#|                 i = nombre - 1
#|                 tantque i >= 0:
#|                     pile.ajouter(enfants[cles_enfants[i]])
#|                     i -= 1
#|         retourner resultat
#|
#|     def cles_prefixe(soi, prefixe="", limite=Rien):
#|         """Clés qui commencent par prefixe, dans l'ordre alphabétique."""
#|         soi._verifier_cle(prefixe)
#|         if limite != Rien:
#|             si type(limite) != type(0) or limite < 0:
#|                 lever ErreurValeur("limite doit être un entier positif ou nul")
#|             si limite == 0:
#|                 retourner []
#|         noeud = soi._trouver(prefixe)
#|         si noeud == Rien:
#|             retourner []
#|         retourner soi._collecter(noeud, limite)
#|
#|     def completer(soi, prefixe, limite=Rien):
#|         """Alias de cles_prefixe pour l'autocomplétion."""
#|         retourner soi.cles_prefixe(prefixe, limite)
#|
#|     def cles(soi):
#|         retourner soi.cles_prefixe("")
#|
#|     def elements(soi):
#|         resultat = []
#|         pour cle dans soi.cles():
#|             resultat.ajouter((cle, soi.obtenir(cle)))
#|         retourner resultat
#|
#|     def compter_prefixe(soi, prefixe):
#|         retourner longueur(soi.cles_prefixe(prefixe))
#|
#|     def taille(soi):
#|         retourner soi.total
#|
#|     def est_vide(soi):
#|         retourner soi.total == 0
#|
#|     def vider(soi):
#|         soi.racine = _Noeud()
#|         soi.total = 0
#|
#|     def __str__(soi):
#|         retourner "ArbrePrefixes(" + chaine(soi.total) + ")"
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
