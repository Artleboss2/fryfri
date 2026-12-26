#@@FRYFRI:PAQUET diff_donnees@@
# ==========================================================================
# FRYFRI — paquet « diff_donnees »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/diff_donnees/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer diff_donnees » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_diff_donnees():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "diff_donnees")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "diff_donnees.fy")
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

installer_diff_donnees()
afficher("Paquet « diff_donnees » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER diff_donnees.fy@@
#| """Paquet diff_donnees : différences profondes entre structures Python/Frython.
#|
#| Inspiré de deepdiff. Compare dictionnaires, listes, tuples, ensembles et
#| valeurs simples, avec des chemins lisibles (`a.b[2]`). Produit un rapport,
#| calcule une similarité et génère/applique des correctifs.
#|
#| Utilisation :
#|     importer diff_donnees
#|     rapport = diff_donnees.comparer({"a": 1}, {"a": 2, "b": 3})
#|     afficher(rapport["changes"]["a"])
#| """
#|
#|
#| def _est_liste(valeur):
#|     retourner type(valeur) == type([]) ou type(valeur) == type(())
#|
#|
#| def _chemin_enfant(chemin, cle):
#|     si type(cle) == type(0):
#|         retourner chemin + "[" + chaine(cle) + "]"
#|     segment = chaine(cle)
#|     si chemin == "":
#|         retourner segment
#|     retourner chemin + "." + segment
#|
#|
#| def _chemin_index(chemin, indice):
#|     si chemin == "":
#|         retourner "[" + chaine(indice) + "]"
#|     retourner chemin + "[" + chaine(indice) + "]"
#|
#|
#| def _comparer_rec(ancien, nouveau, chemin, ajoutes, retires, changes):
#|     si type(ancien) == type({}) et type(nouveau) == type({}):
#|         pour cle, valeur dans ancien.elements():
#|             sous = _chemin_enfant(chemin, cle)
#|             si non (cle dans nouveau):
#|                 retires[sous] = _copier(valeur)
#|             sinon:
#|                 _comparer_rec(valeur, nouveau[cle], sous, ajoutes, retires, changes)
#|         pour cle, valeur dans nouveau.elements():
#|             si non (cle dans ancien):
#|                 ajoutes[_chemin_enfant(chemin, cle)] = _copier(valeur)
#|         retourner
#|     si type(ancien) == type([]) et type(nouveau) == type([]):
#|         n = longueur(ancien)
#|         m = longueur(nouveau)
#|         communs = minimum(n, m)
#|         pour i dans intervalle(communs):
#|             _comparer_rec(ancien[i], nouveau[i], _chemin_index(chemin, i), ajoutes, retires, changes)
#|         si n > m:
#|             pour i dans intervalle(m, n):
#|                 retires[_chemin_index(chemin, i)] = _copier(ancien[i])
#|         si m > n:
#|             pour i dans intervalle(n, m):
#|                 ajoutes[_chemin_index(chemin, i)] = _copier(nouveau[i])
#|         retourner
#|     si type(ancien) != type(nouveau) ou ancien != nouveau:
#|         changes[chemin] = {"ancien": _copier(ancien), "nouveau": _copier(nouveau)}
#|
#|
#| def comparer(ancien, nouveau):
#|     """Compare deux valeurs et renvoie ajoutes, retires, changes et compteurs."""
#|     ajoutes = {}
#|     retires = {}
#|     changes = {}
#|     _comparer_rec(ancien, nouveau, "", ajoutes, retires, changes)
#|     nombre = longueur(ajoutes) + longueur(retires) + longueur(changes)
#|     retourner {
#|         "ajoutes": ajoutes,
#|         "retires": retires,
#|         "changes": changes,
#|         "identique": nombre == 0,
#|         "nombre": nombre,
#|     }
#|
#|
#| def _compter_feuilles(valeur):
#|     si type(valeur) == type({}):
#|         total = 0
#|         pour element dans valeur.valeurs():
#|             total += _compter_feuilles(element)
#|         retourner total
#|     si _est_liste(valeur):
#|         total = 0
#|         pour element dans valeur:
#|             total += _compter_feuilles(element)
#|         retourner total
#|     retourner 1
#|
#|
#| def _compter_communes(ancien, nouveau):
#|     si type(ancien) == type({}) et type(nouveau) == type({}):
#|         total = 0
#|         pour cle, valeur dans ancien.elements():
#|             si cle dans nouveau:
#|                 total += _compter_communes(valeur, nouveau[cle])
#|         retourner total
#|     si _est_liste(ancien) et _est_liste(nouveau):
#|         total = 0
#|         communs = minimum(longueur(ancien), longueur(nouveau))
#|         pour i dans intervalle(communs):
#|             total += _compter_communes(ancien[i], nouveau[i])
#|         retourner total
#|     si ancien == nouveau et type(ancien) == type(nouveau):
#|         retourner 1
#|     retourner 0
#|
#|
#| def similarite(ancien, nouveau):
#|     """Similarité entre 0.0 et 1.0 selon les feuilles communes."""
#|     total = _compter_feuilles(ancien) + _compter_feuilles(nouveau)
#|     si total == 0:
#|         retourner 1.0
#|     communes = _compter_communes(ancien, nouveau)
#|     retourner 2.0 * communes / total
#|
#|
#| def _resoudre_parent(racine, chemin, creer=Faux):
#|     if chemin == "":
#|         retourner (Rien, Rien)
#|     segments = []
#|     i = 0
#|     n = longueur(chemin)
#|     tantque i < n:
#|         si chemin[i] == ".":
#|             i += 1
#|             debut = i
#|             tantque i < n et chemin[i] != "." et chemin[i] != "[":
#|                 i += 1
#|             segments.ajouter(("cle", chemin[debut:i]))
#|         sinonsi chemin[i] == "[":
#|             fin = chemin.trouver("]", i)
#|             si fin < 0:
#|                 lever ErreurValeur("chemin invalide : " + chemin)
#|             segments.ajouter(("indice", entier(chemin[i + 1:fin])))
#|             i = fin + 1
#|         sinon:
#|             debut = i
#|             tantque i < n et chemin[i] != "." et chemin[i] != "[":
#|                 i += 1
#|             segments.ajouter(("cle", chemin[debut:i]))
#|     courant = racine
#|     pour j dans intervalle(longueur(segments) - 1):
#|         genre, cle = segments[j]
#|         si genre == "cle":
#|             si type(courant) != type({}):
#|                 lever ErreurValeur("chemin incompatible : " + chemin)
#|             si non (cle dans courant):
#|                 si non creer:
#|                     retourner (Rien, Rien)
#|                 courant[cle] = {}
#|             courant = courant[cle]
#|         sinon:
#|             si non _est_liste(courant) or cle < 0 ou cle >= longueur(courant):
#|                 si non creer:
#|                     retourner (Rien, Rien)
#|                 lever ErreurValeur("indice hors limites dans le chemin : " + chemin)
#|             courant = courant[cle]
#|     dernier = segments[longueur(segments) - 1]
#|     retourner (courant, dernier)
#|
#|
#| def appliquer_correctif(donnees, rapport):
#|     """Applique un rapport de comparaison à une copie des données et la renvoie."""
#|     resultat = _copier(donnees)
#|     pour chemin, valeur dans rapport["changes"].elements():
#|         _ecrire_valeur(resultat, chemin, valeur["nouveau"])
#|     pour chemin dans rapport["retires"].cles():
#|         _retirer_valeur(resultat, chemin)
#|     pour chemin, valeur dans rapport["ajoutes"].elements():
#|         _ecrire_valeur(resultat, chemin, _copier(valeur))
#|     retourner resultat
#|
#|
#| def _copier(valeur):
#|     si type(valeur) == type({}):
#|         resultat = {}
#|         pour cle, element dans valeur.elements():
#|             resultat[_copier(cle)] = _copier(element)
#|         retourner resultat
#|     si type(valeur) == type([]):
#|         resultat = []
#|         pour element dans valeur:
#|             resultat.ajouter(_copier(element))
#|         retourner resultat
#|     si type(valeur) == type(()):
#|         elements = []
#|         pour element dans valeur:
#|             elements.ajouter(_copier(element))
#|         retourner tuple(elements)
#|     retourner valeur
#|
#|
#| def _ecrire_valeur(racine, chemin, valeur):
#|     parent, dernier = _resoudre_parent(racine, chemin)
#|     si parent == Rien:
#|         lever ErreurValeur("chemin introuvable : " + chemin)
#|     genre, cle = dernier
#|     si genre == "cle":
#|         si type(parent) != type({}):
#|             lever ErreurValeur("objet attendu pour la clé " + chaine(cle))
#|         parent[cle] = valeur
#|     sinon:
#|         si non _est_liste(parent):
#|             lever ErreurValeur("liste attendue pour l'indice " + chaine(cle))
#|         si type(parent) == type(()):
#|             lever ErreurValeur("impossible de modifier un tuple")
#|         tantque longueur(parent) <= cle:
#|             parent.ajouter(Rien)
#|         parent[cle] = valeur
#|
#|
#| def _retirer_valeur(racine, chemin):
#|     parent, dernier = _resoudre_parent(racine, chemin)
#|     si parent == Rien:
#|         retourner
#|     genre, cle = dernier
#|     si genre == "cle" et type(parent) == type({}) et cle dans parent:
#|         parent.extraire(cle)
#|     sinonsi genre == "indice" et type(parent) == type([]) et type(parent) != type(()) and cle >= 0 et cle < longueur(parent):
#|         parent.extraire(cle)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
