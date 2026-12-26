#@@FRYFRI:PAQUET automate_mots@@
# ==========================================================================
# FRYFRI — paquet « automate_mots »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/automate_mots/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer automate_mots » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_automate_mots():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "automate_mots")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "automate_mots.fy")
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

installer_automate_mots()
afficher("Paquet « automate_mots » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER automate_mots.fy@@
#| """Paquet automate_mots : recherche simultanée de plusieurs mots (Aho-Corasick).
#|
#| Inspiré de pyahocorasick. L'automate est construit une fois, puis chaque
#| recherche parcourt le texte une seule fois en O(longueur du texte + nombre
#| de correspondances), même avec des centaines de mots et des chevauchements.
#|
#| Utilisation :
#|     importer automate_mots
#|     a = automate_mots.Automate(["he", "she", "hers"])
#|     afficher(a.chercher("ushers"))
#| """
#|
#|
#| class Automate:
#|     """Automate Aho-Corasick pour rechercher et remplacer plusieurs motifs."""
#|
#|     def __init__(soi, motifs=Rien):
#|         soi.transitions = [{}]
#|         soi.echecs = [0]
#|         soi.sorties = [[]]
#|         soi.valeurs = {}
#|         soi.liste_motifs = []
#|         soi.construit = Faux
#|         si motifs != Rien:
#|             si type(motifs) == type({}):
#|                 pour motif, valeur dans motifs.elements():
#|                     soi.ajouter(motif, valeur)
#|             sinon:
#|                 pour motif dans motifs:
#|                     soi.ajouter(motif)
#|             soi.construire()
#|
#|     def ajouter(soi, motif, valeur=Rien):
#|         si type(motif) != type(""):
#|             lever ErreurType("un motif doit être une chaîne")
#|         si longueur(motif) == 0:
#|             lever ErreurValeur("un motif ne peut pas être vide")
#|         si motif dans soi.valeurs:
#|             soi.valeurs[motif] = valeur
#|             retourner
#|         soi.valeurs[motif] = valeur
#|         soi.liste_motifs.ajouter(motif)
#|         noeud = 0
#|         pour c dans motif:
#|             si c dans soi.transitions[noeud]:
#|                 noeud = soi.transitions[noeud][c]
#|             sinon:
#|                 nouveau = longueur(soi.transitions)
#|                 soi.transitions[noeud][c] = nouveau
#|                 soi.transitions.ajouter({})
#|                 soi.echecs.ajouter(0)
#|                 soi.sorties.ajouter([])
#|                 noeud = nouveau
#|         soi.sorties[noeud].ajouter(motif)
#|         soi.construit = Faux
#|
#|     def construire(soi):
#|         soi.echecs = []
#|         soi.sorties_propres = []
#|         pour i dans intervalle(longueur(soi.transitions)):
#|             soi.echecs.ajouter(0)
#|             soi.sorties_propres.ajouter(soi.sorties[i].copier())
#|         file = []
#|         pour c, enfant dans soi.transitions[0].elements():
#|             soi.echecs[enfant] = 0
#|             file.ajouter(enfant)
#|         tete = 0
#|         tantque tete < longueur(file):
#|             noeud = file[tete]
#|             tete += 1
#|             pour c, enfant dans soi.transitions[noeud].elements():
#|                 etat = soi.echecs[noeud]
#|                 tantque etat != 0 et non (c dans soi.transitions[etat]):
#|                     etat = soi.echecs[etat]
#|                 si c dans soi.transitions[etat] et soi.transitions[etat][c] != enfant:
#|                     soi.echecs[enfant] = soi.transitions[etat][c]
#|                 sinon:
#|                     soi.echecs[enfant] = 0
#|                 parent_echec = soi.echecs[enfant]
#|                 si longueur(soi.sorties_propres[parent_echec]) > 0:
#|                     pour motif dans soi.sorties_propres[parent_echec]:
#|                         soi.sorties_propres[enfant].ajouter(motif)
#|                 file.ajouter(enfant)
#|         soi.sorties = soi.sorties_propres
#|         soi.construit = Vrai
#|         retourner soi
#|
#|     def _assurer(soi):
#|         si non soi.construit:
#|             soi.construire()
#|
#|     def chercher(soi, texte, chevauchement=Vrai):
#|         """Renvoie une liste de tuples (debut, fin_exclue, motif, valeur)."""
#|         si type(texte) != type(""):
#|             lever ErreurType("chercher attend une chaîne")
#|         soi._assurer()
#|         tous = []
#|         etat = 0
#|         pour i dans intervalle(longueur(texte)):
#|             c = texte[i]
#|             tantque etat != 0 et non (c dans soi.transitions[etat]):
#|                 etat = soi.echecs[etat]
#|             si c dans soi.transitions[etat]:
#|                 etat = soi.transitions[etat][c]
#|             sinon:
#|                 etat = 0
#|             pour motif dans soi.sorties[etat]:
#|                 debut = i - longueur(motif) + 1
#|                 tous.ajouter((debut, i + 1, motif, soi.valeurs[motif]))
#|         si chevauchement:
#|             retourner tous
#|         tries = trier(tous, key=lambda m: (m[0], -(m[1] - m[0])))
#|         resultats = []
#|         dernier_fin = -1
#|         pour m dans tries:
#|             si m[0] >= dernier_fin:
#|                 resultats.ajouter(m)
#|                 dernier_fin = m[1]
#|         retourner resultats
#|
#|     def compter(soi, texte, chevauchement=Vrai):
#|         retourner longueur(soi.chercher(texte, chevauchement))
#|
#|     def contient(soi, texte):
#|         soi._assurer()
#|         etat = 0
#|         pour c dans texte:
#|             tantque etat != 0 et non (c dans soi.transitions[etat]):
#|                 etat = soi.echecs[etat]
#|             si c dans soi.transitions[etat]:
#|                 etat = soi.transitions[etat][c]
#|             sinon:
#|                 etat = 0
#|             si longueur(soi.sorties[etat]) > 0:
#|                 retourner Vrai
#|         retourner Faux
#|
#|     def premier(soi, texte):
#|         resultats = soi.chercher(texte, Vrai)
#|         si longueur(resultats) == 0:
#|             retourner Rien
#|         retourner resultats[0]
#|
#|     def remplacer(soi, texte, remplacement):
#|         """Remplace les occurrences sans chevauchement (le motif le plus long à chaque position)."""
#|         si type(texte) != type(""):
#|             lever ErreurType("remplacer attend une chaîne")
#|         soi._assurer()
#|         correspondances = soi.chercher(texte, Vrai)
#|         correspondances = trier(correspondances, key=lambda m: (m[0], -(m[1] - m[0])))
#|         morceaux = []
#|         position = 0
#|         n = longueur(texte)
#|         i = 0
#|         tantque position < n:
#|             tantque i < longueur(correspondances) et correspondances[i][0] < position:
#|                 i += 1
#|             si i < longueur(correspondances) et correspondances[i][0] == position:
#|                 debut, fin, motif, valeur = correspondances[i]
#|                 si appelable(remplacement):
#|                     morceaux.ajouter(remplacement(motif, valeur))
#|                 sinon:
#|                     morceaux.ajouter(chaine(remplacement))
#|                 position = fin
#|             sinon:
#|                 morceaux.ajouter(texte[position])
#|                 position += 1
#|         retourner "".joindre(morceaux)
#|
#|     def motifs(soi):
#|         retourner soi.liste_motifs.copier()
#|
#|     def taille(soi):
#|         retourner longueur(soi.liste_motifs)
#|
#|     def vider(soi):
#|         soi.transitions = [{}]
#|         soi.echecs = [0]
#|         soi.sorties = [[]]
#|         soi.valeurs = {}
#|         soi.liste_motifs = []
#|         soi.construit = Faux
#|
#|
#| def rechercher(texte, motifs, chevauchement=Vrai):
#|     """Construit un automate et cherche tous les motifs dans texte."""
#|     retourner Automate(motifs).chercher(texte, chevauchement)
#|
#|
#| def compter_occurrences(texte, motifs, chevauchement=Vrai):
#|     retourner longueur(rechercher(texte, motifs, chevauchement))
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
