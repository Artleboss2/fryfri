#@@FRYFRI:PAQUET motifs_noms@@
# ==========================================================================
# FRYFRI — paquet « motifs_noms »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/motifs_noms/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer motifs_noms » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_motifs_noms():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "motifs_noms")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "motifs_noms.fy")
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

installer_motifs_noms()
afficher("Paquet « motifs_noms » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER motifs_noms.fy@@
#| """Paquet motifs_noms : correspondance de noms avec jokers (*, ?, [...]).
#|
#| Inspiré de fnmatch et wcmatch. Un motif est préparé une fois en jetons, puis
#| comparé en temps linéaire par un algorithme glouton à reprise, sans expression
#| régulière ni rétro-analyse coûteuse. Les classes `[abc]`, `[a-z]`, `[!abc]`
#| et `[^abc]` sont prises en charge, avec option insensible à la casse.
#|
#| Utilisation :
#|     importer motifs_noms
#|     afficher(motifs_noms.correspond("rapport_2026.txt", "rapport_*.txt"))
#| """
#|
#|
#| class Motif:
#|     """Motif de nom préparé, réutilisable pour de nombreux noms."""
#|
#|     def __init__(soi, motif, insensible_casse=Faux):
#|         si type(motif) != type(""):
#|             lever ErreurType("le motif doit être une chaîne")
#|         soi.motif = motif
#|         soi.insensible = booleen(insensible_casse)
#|         soi._jetons = _decouper_motif(motif)
#|         soi._tous = longueur(soi._jetons) == 1 et soi._jetons[0][0] == "etoile"
#|         soi._suffixe = Rien
#|         soi._prefixe = Rien
#|         si non soi.insensible et non soi._tous:
#|             nombre_jetons = longueur(soi._jetons)
#|             si nombre_jetons >= 2 et soi._jetons[0][0] == "etoile":
#|                 suffixe = ""
#|                 simple = Vrai
#|                 pour i dans intervalle(1, nombre_jetons):
#|                     si soi._jetons[i][0] != "litteral":
#|                         simple = Faux
#|                         casser
#|                     suffixe += soi._jetons[i][1]
#|                 si simple:
#|                     soi._suffixe = suffixe
#|             si soi._suffixe == Rien et nombre_jetons >= 2 et soi._jetons[nombre_jetons - 1][0] == "etoile":
#|                 prefixe = ""
#|                 simple = Vrai
#|                 pour i dans intervalle(0, nombre_jetons - 1):
#|                     si soi._jetons[i][0] != "litteral":
#|                         simple = Faux
#|                         casser
#|                     prefixe += soi._jetons[i][1]
#|                 si simple:
#|                     soi._prefixe = prefixe
#|
#|     def correspond(soi, nom):
#|         si type(nom) != type(""):
#|             lever ErreurType("le nom doit être une chaîne")
#|         si soi._tous:
#|             retourner Vrai
#|         si soi._suffixe != Rien:
#|             retourner nom.finir_par(soi._suffixe)
#|         si soi._prefixe != Rien:
#|             retourner nom.commencer_par(soi._prefixe)
#|         retourner _correspondre(soi._jetons, nom, soi.insensible)
#|
#|     def filtrer(soi, noms):
#|         si type(noms) != type([]) et type(noms) != type(()):
#|             lever ErreurType("filtrer attend une liste de noms")
#|         resultat = []
#|         pour nom dans noms:
#|             si type(nom) != type(""):
#|                 lever ErreurType("chaque nom doit être une chaîne")
#|             si soi.correspond(nom):
#|                 resultat.ajouter(nom)
#|         retourner resultat
#|
#|     def compter(soi, noms):
#|         retourner longueur(soi.filtrer(noms))
#|
#|
#| def _decouper_motif(motif):
#|     jetons = []
#|     i = 0
#|     n = longueur(motif)
#|     tantque i < n:
#|         c = motif[i]
#|         si c == "*":
#|             si longueur(jetons) == 0 ou jetons[longueur(jetons) - 1][0] != "etoile":
#|                 jetons.ajouter(("etoile",))
#|             i += 1
#|         sinonsi c == "?":
#|             jetons.ajouter(("un",))
#|             i += 1
#|         sinonsi c == "[":
#|             debut = i
#|             i += 1
#|             negation = Faux
#|             si i < n et (motif[i] == "!" ou motif[i] == "^"):
#|                 negation = Vrai
#|                 i += 1
#|             elements = []
#|             ferme = Faux
#|             premier = Vrai
#|             tantque i < n:
#|                 c2 = motif[i]
#|                 si c2 == "]" et non premier:
#|                     ferme = Vrai
#|                     i += 1
#|                     casser
#|                 premier = Faux
#|                 si i + 2 < n et motif[i + 1] == "-" et motif[i + 2] != "]":
#|                     elements.ajouter(("plage", c2, motif[i + 2]))
#|                     i += 3
#|                 sinon:
#|                     elements.ajouter(("caractere", c2))
#|                     i += 1
#|             si non ferme:
#|                 lever ErreurValeur("classe de caractères non fermée à la position " + chaine(debut) + " dans le motif « " + motif + " »")
#|             si longueur(elements) == 0:
#|                 lever ErreurValeur("classe de caractères vide dans le motif « " + motif + " »")
#|             jetons.ajouter(("classe", negation, elements))
#|         sinon:
#|             jetons.ajouter(("litteral", c))
#|             i += 1
#|     retourner jetons
#|
#|
#| def _egaux(a, b, insensible):
#|     si insensible:
#|         retourner a.minuscule() == b.minuscule()
#|     retourner a == b
#|
#|
#| def _classe_correspond(jeton, c, insensible):
#|     negation = jeton[1]
#|     elements = jeton[2]
#|     lettre = c
#|     si insensible:
#|         lettre = c.minuscule()
#|     trouve = Faux
#|     pour element dans elements:
#|         si element[0] == "caractere":
#|             autre = element[1]
#|             si insensible:
#|                 autre = autre.minuscule()
#|             si lettre == autre:
#|                 trouve = Vrai
#|                 casser
#|         sinon:
#|             debut = element[1]
#|             fin = element[2]
#|             si insensible:
#|                 debut = debut.minuscule()
#|                 fin = fin.minuscule()
#|             si lettre >= debut et lettre <= fin:
#|                 trouve = Vrai
#|                 casser
#|     si negation:
#|         retourner non trouve
#|     retourner trouve
#|
#|
#| def _jeton_correspond(jeton, c, insensible):
#|     si jeton[0] == "un":
#|         retourner Vrai
#|     si jeton[0] == "litteral":
#|         retourner _egaux(c, jeton[1], insensible)
#|     si jeton[0] == "classe":
#|         retourner _classe_correspond(jeton, c, insensible)
#|     retourner Faux
#|
#|
#| def _correspondre(jetons, nom, insensible):
#|     i = 0
#|     j = 0
#|     etoile = -1
#|     reprise = 0
#|     ln = longueur(nom)
#|     lj = longueur(jetons)
#|     tantque i < ln:
#|         si j < lj:
#|             jeton = jetons[j]
#|             si jeton[0] == "etoile":
#|                 etoile = j
#|                 reprise = i
#|                 j += 1
#|                 continuer
#|             si _jeton_correspond(jeton, nom[i], insensible):
#|                 i += 1
#|                 j += 1
#|                 continuer
#|         si etoile >= 0:
#|             j = etoile + 1
#|             reprise += 1
#|             i = reprise
#|             continuer
#|         retourner Faux
#|     tantque j < lj et jetons[j][0] == "etoile":
#|         j += 1
#|     retourner j == lj
#|
#|
#| def preparer(motif, insensible_casse=Faux):
#|     """Prépare un motif une fois pour le réutiliser."""
#|     retourner Motif(motif, insensible_casse)
#|
#|
#| def valide(motif):
#|     """Vrai si le motif est syntaxiquement valide."""
#|     si type(motif) != type(""):
#|         lever ErreurType("valide attend une chaîne")
#|     essayer:
#|         _decouper_motif(motif)
#|         retourner Vrai
#|     sauf ErreurValeur:
#|         retourner Faux
#|
#|
#| def est_valide(motif):
#|     """Alias de valide."""
#|     retourner valide(motif)
#|
#|
#| def correspond(nom, motif, insensible_casse=Faux):
#|     """Vrai si le nom correspond au motif."""
#|     si type(nom) != type(""):
#|         lever ErreurType("le nom doit être une chaîne")
#|     si estinstance(motif, Motif):
#|         retourner motif.correspond(nom)
#|     si type(motif) != type(""):
#|         lever ErreurType("le motif doit être une chaîne ou un Motif")
#|     retourner Motif(motif, insensible_casse).correspond(nom)
#|
#|
#| def filtrer(noms, motif, insensible_casse=Faux):
#|     """Liste des noms qui correspondent au motif, dans l'ordre d'origine."""
#|     m = motif
#|     si non estinstance(motif, Motif):
#|         m = Motif(motif, insensible_casse)
#|     retourner m.filtrer(noms)
#|
#|
#| def compter(noms, motif, insensible_casse=Faux):
#|     """Nombre de noms qui correspondent au motif."""
#|     m = motif
#|     si non estinstance(motif, Motif):
#|         m = Motif(motif, insensible_casse)
#|     retourner m.compter(noms)
#|
#|
#| def premier(noms, motif, insensible_casse=Faux):
#|     """Premier nom correspondant, ou Rien."""
#|     si type(noms) != type([]) et type(noms) != type(()):
#|         lever ErreurType("premier attend une liste de noms")
#|     m = motif
#|     si non estinstance(motif, Motif):
#|         m = Motif(motif, insensible_casse)
#|     pour nom dans noms:
#|         si type(nom) != type(""):
#|             lever ErreurType("chaque nom doit être une chaîne")
#|         si m.correspond(nom):
#|             retourner nom
#|     retourner Rien
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
