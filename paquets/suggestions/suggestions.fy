#@@FRYFRI:PAQUET suggestions@@
# ==========================================================================
# FRYFRI — paquet « suggestions »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/suggestions/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer suggestions » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_suggestions():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "suggestions")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "suggestions.fy")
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

installer_suggestions()
afficher("Paquet « suggestions » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER suggestions.fy@@
#| """Paquet suggestions : distance d'édition, similarité et termes proches.
#|
#| Utilisation :
#|     importer suggestions
#|     afficher(suggestions.proches("coulour", ["couleur", "couleurs", "calque"]))
#| """
#|
#|
#| def _verifier_texte(valeur, nom):
#|     si type(valeur) != type(""):
#|         lever ErreurType(nom + " doit être une chaîne de caractères")
#|
#|
#| def _verifier_candidats(candidats):
#|     si type(candidats) != type([]) et type(candidats) != type((0,)):
#|         lever ErreurType("candidats doit être une liste ou un tuple de chaînes")
#|     pour i dans intervalle(longueur(candidats)):
#|         si type(candidats[i]) != type(""):
#|             lever ErreurType(
#|                 "candidats doit contenir uniquement des chaînes (élément "
#|                 + chaine(i + 1) + " : " + type(candidats[i]) + " reçu)"
#|             )
#|
#|
#| def distance(a, b):
#|     """Distance de Levenshtein (insertions, suppressions, substitutions)."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     si longueur(a) < longueur(b):
#|         temporaire = a
#|         a = b
#|         b = temporaire
#|     m = longueur(a)
#|     n = longueur(b)
#|     si n == 0:
#|         retourner m
#|     precedente = []
#|     pour j dans intervalle(n + 1):
#|         precedente.ajouter(j)
#|     pour i dans intervalle(1, m + 1):
#|         courante = [i]
#|         pour j dans intervalle(1, n + 1):
#|             cout = 1
#|             si a[i - 1] == b[j - 1]:
#|                 cout = 0
#|             valeur = minimum(precedente[j] + 1, courante[j - 1] + 1)
#|             valeur = minimum(valeur, precedente[j - 1] + cout)
#|             courante.ajouter(valeur)
#|         precedente = courante
#|     retourner precedente[n]
#|
#|
#| def ratio(a, b):
#|     """Similarité entre 0.0 et 1.0 (1.0 pour deux chaînes identiques)."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     plus_longue = maximum(longueur(a), longueur(b))
#|     si plus_longue == 0:
#|         retourner 1.0
#|     retourner 1.0 - distance(a, b) / plus_longue
#|
#|
#| def proches(terme, candidats, nombre=3, seuil=50):
#|     """Renvoie les termes candidats les plus proches du terme.
#|
#|     Chaque résultat est un dictionnaire {"terme", "score", "distance"} où
#|     score est un pourcentage entre 0 et 100. Seuls les candidats dont le
#|     score est supérieur ou égal à seuil sont retenus, triés par score
#|     décroissant puis limités à nombre.
#|     """
#|     _verifier_texte(terme, "le terme")
#|     _verifier_candidats(candidats)
#|     si type(nombre) != type(0):
#|         lever ErreurType("nombre doit être un entier strictement positif")
#|     si nombre <= 0:
#|         lever ErreurValeur("nombre doit être strictement positif (reçu " + chaine(nombre) + ")")
#|     si type(seuil) != type(0) et type(seuil) != type(0.0):
#|         lever ErreurType("seuil doit être un nombre entre 0 et 100")
#|     si seuil < 0 ou seuil > 100:
#|         lever ErreurValeur("seuil doit être compris entre 0 et 100 (reçu " + chaine(seuil) + ")")
#|     resultats = []
#|     pour candidat dans candidats:
#|         d = distance(terme, candidat)
#|         score = (1.0 - d / maximum(1, maximum(longueur(terme), longueur(candidat)))) * 100.0
#|         si score >= seuil:
#|             resultats.ajouter({"terme": candidat, "score": score, "distance": d})
#|     i = 1
#|     tantque i < longueur(resultats):
#|         courant = resultats[i]
#|         j = i - 1
#|         tantque j >= 0 et resultats[j]["score"] < courant["score"]:
#|             resultats[j + 1] = resultats[j]
#|             j -= 1
#|         resultats[j + 1] = courant
#|         i += 1
#|     si longueur(resultats) > nombre:
#|         retourner resultats[:nombre]
#|     retourner resultats
#|
#|
#| def meilleur(terme, candidats, seuil=0):
#|     """Meilleur candidat sous forme de dictionnaire, ou Rien si aucun ne convient."""
#|     resultats = proches(terme, candidats, 1, seuil)
#|     si longueur(resultats) == 0:
#|         retourner Rien
#|     retourner resultats[0]
#|
#|
#| def vouliez_vous_dire(terme, candidats, seuil=40):
#|     """Phrase de suggestion prête à afficher, ou chaîne vide si aucun candidat."""
#|     m = meilleur(terme, candidats, seuil)
#|     si m == Rien:
#|         retourner ""
#|     retourner "Vouliez-vous dire « " + m["terme"] + " » ?"
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
