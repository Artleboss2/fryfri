#@@FRYFRI:PAQUET barre_progression@@
# ==========================================================================
# FRYFRI — paquet « barre_progression »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/barre_progression/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer barre_progression » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_barre_progression():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "barre_progression")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "barre_progression.fy")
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

installer_barre_progression()
afficher("Paquet « barre_progression » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER barre_progression.fy@@
#| """Paquet barre_progression : barres de progression et estimations en texte.
#|
#| Inspiré de tqdm, écrit en Frython pur. Aucune impression directe : toutes les
#| fonctions renvoient des chaînes prêtes à afficher.
#|
#| Utilisation :
#|     importer barre_progression
#|     afficher(barre_progression.formater_barre(3, 10))
#| """
#|
#|
#| def _borner(valeur, bas, haut):
#|     si valeur < bas:
#|         retourner bas
#|     si valeur > haut:
#|         retourner haut
#|     retourner valeur
#|
#|
#| def pourcentage(actuel, total):
#|     """Renvoie l'avancement en pourcentage, borné entre 0 et 100."""
#|     si total <= 0:
#|         si actuel <= 0:
#|             retourner 0.0
#|         retourner 100.0
#|     retourner arrondir(_borner(actuel * 100.0 / total, 0.0, 100.0), 1)
#|
#|
#| def formater_compte(actuel, total):
#|     """Renvoie un compte lisible du type « 3/10 »."""
#|     retourner chaine(actuel) + "/" + chaine(total)
#|
#|
#| def formater_barre(actuel, total, largeur=30, rempli="█", vide="░"):
#|     """Construit une barre de progression textuelle avec son pourcentage."""
#|     si largeur <= 0:
#|         lever ErreurValeur("la largeur de la barre doit être strictement positive")
#|     si rempli == "" ou vide == "":
#|         lever ErreurValeur("les caractères de remplissage ne peuvent pas être vides")
#|     pct = pourcentage(actuel, total)
#|     ratio = 0.0
#|     si total > 0:
#|         ratio = _borner(actuel / total, 0.0, 1.0)
#|     nb_remplis = entier(ratio * largeur + 0.000001)
#|     si total > 0 et actuel >= total:
#|         nb_remplis = largeur
#|     nb_remplis = _borner(nb_remplis, 0, largeur)
#|     barre = rempli * nb_remplis + vide * (largeur - nb_remplis)
#|     retourner "[" + barre + "] " + chaine(entier(arrondir(pct, 0))).aligner_droite(3) + " %"
#|
#|
#| def formater_duree(secondes):
#|     """Formate une durée en secondes : « 12 s », « 2 min 05 s », « 1 h 02 min 03 s »."""
#|     si secondes < 0:
#|         secondes = 0
#|     total = entier(secondes)
#|     heures = total // 3600
#|     minutes = (total % 3600) // 60
#|     sec = total % 60
#|     si heures > 0:
#|         retourner chaine(heures) + " h " + chaine(minutes).remplir_zeros(2) + " min " + chaine(sec).remplir_zeros(2) + " s"
#|     si minutes > 0:
#|         retourner chaine(minutes) + " min " + chaine(sec).remplir_zeros(2) + " s"
#|     retourner chaine(sec) + " s"
#|
#|
#| def temps_restant(actuel, total, ecoule):
#|     """Estime le temps restant (en secondes) d'après le temps écoulé."""
#|     si actuel <= 0 ou ecoule <= 0:
#|         retourner Rien
#|     si total <= actuel:
#|         retourner 0.0
#|     si total <= 0:
#|         retourner Rien
#|     retourner (total - actuel) * ecoule / actuel
#|
#|
#| def debit(actuel, ecoule):
#|     """Calcule le débit d'éléments traités par seconde."""
#|     si ecoule <= 0:
#|         retourner 0.0
#|     retourner actuel / ecoule
#|
#|
#| def formater_debit(actuel, ecoule, unite="éléments/s"):
#|     """Renvoie le débit arrondi avec une virgule française."""
#|     valeur = arrondir(debit(actuel, ecoule), 1)
#|     retourner chaine(valeur).remplacer(".", ",") + " " + unite
#|
#|
#| def formater_progression(actuel, total, largeur=30, prefixe="", suffixe="", ecoule=Rien):
#|     """Assemble barre, compte, débit et temps restant sur une seule ligne."""
#|     morceau = formater_barre(actuel, total, largeur)
#|     si prefixe != "":
#|         morceau = chaine(prefixe) + " " + morceau
#|     si ecoule != Rien:
#|         reste = temps_restant(actuel, total, ecoule)
#|         si reste == Rien:
#|             morceau = morceau + " | reste inconnu"
#|         sinon:
#|             secondes = entier(reste + 0.999)
#|             morceau = morceau + " | reste " + formater_duree(secondes) + " | " + formater_debit(actuel, ecoule)
#|     si suffixe != "":
#|         morceau = morceau + " " + chaine(suffixe)
#|     retourner morceau
#|
#|
#| def resume(actuel, total, ecoule=Rien, largeur=30, unite="éléments"):
#|     """Renvoie une ligne complète : barre, compte, débit et temps restant."""
#|     morceau = formater_barre(actuel, total, largeur) + " | " + formater_compte(actuel, total)
#|     si unite != "":
#|         morceau = morceau + " " + chaine(unite)
#|     si ecoule != Rien:
#|         morceau = morceau + " | " + formater_debit(actuel, ecoule)
#|         reste = temps_restant(actuel, total, ecoule)
#|         si reste != Rien:
#|             morceau = morceau + " | reste " + formater_duree(entier(reste + 0.999))
#|     retourner morceau
#|
#|
#| def phases(nombre, largeur=30):
#|     """Renvoie une liste de barres pour chaque étape de 0 à nombre."""
#|     resultat = []
#|     si nombre <= 0:
#|         retourner [formater_barre(0, 0, largeur)]
#|     pour i dans intervalle(nombre + 1):
#|         resultat.ajouter(formater_barre(i, nombre, largeur))
#|     retourner resultat
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
