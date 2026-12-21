#@@FRYFRI:PAQUET statistiques@@
# ==========================================================================
# FRYFRI — paquet « statistiques »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/statistiques/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer statistiques » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_statistiques():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "statistiques")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "statistiques.fy")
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

installer_statistiques()
afficher("Paquet « statistiques » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER statistiques.fy@@
#| """Paquet d'exemple fourni avec Frython : statistiques simples.
#|
#| Utilisation :
#|     importer statistiques
#|     afficher(statistiques.moyenne([2, 4, 6]))
#| """
#|
#|
#| def moyenne(valeurs):
#|     si longueur(valeurs) == 0:
#|         retourner 0
#|     retourner somme(valeurs) / longueur(valeurs)
#|
#|
#| def maximum(valeurs):
#|     si longueur(valeurs) == 0:
#|         retourner Rien
#|     m = valeurs[0]
#|     pour v dans valeurs:
#|         si v > m:
#|             m = v
#|     retourner m
#|
#|
#| def minimum(valeurs):
#|     si longueur(valeurs) == 0:
#|         retourner Rien
#|     m = valeurs[0]
#|     pour v dans valeurs:
#|         si v < m:
#|             m = v
#|     retourner m
#|
#|
#| def etendue(valeurs):
#|     si longueur(valeurs) == 0:
#|         retourner 0
#|     retourner maximum(valeurs) - minimum(valeurs)
#|
#|
#| def normaliser(valeurs):
#|     si longueur(valeurs) == 0:
#|         retourner []
#|     mn = minimum(valeurs)
#|     mx = maximum(valeurs)
#|     si mx == mn:
#|         retourner [0.0 pour _ dans valeurs]
#|     retourner [(v - mn) / (mx - mn) pour v dans valeurs]
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
