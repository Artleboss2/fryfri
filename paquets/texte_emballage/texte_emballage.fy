#@@FRYFRI:PAQUET texte_emballage@@
# ==========================================================================
# FRYFRI — paquet « texte_emballage »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/texte_emballage/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer texte_emballage » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_texte_emballage():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "texte_emballage")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "texte_emballage.fy")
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

installer_texte_emballage()
afficher("Paquet « texte_emballage » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER texte_emballage.fy@@
#| """Paquet texte_emballage : découper, indenter et aligner du texte.
#|
#| Inspiré de textwrap, écrit en Frython pur. Toutes les fonctions travaillent
#| sur des chaînes et ne dépendent d'aucun module externe.
#|
#| Utilisation :
#|     importer texte_emballage
#|     afficher(texte_emballage.emballer("Un texte assez long à répartir sur plusieurs lignes.", 24))
#| """
#|
#|
#| def _emballer_ligne(ligne, largeur, couper_mots):
#|     mots = []
#|     pour mot dans ligne.diviser():
#|         si mot != "":
#|             mots.ajouter(mot)
#|     lignes = []
#|     courante = ""
#|     pour mot dans mots:
#|         si longueur(mot) > largeur et couper_mots:
#|             si courante != "":
#|                 lignes.ajouter(courante)
#|                 courante = ""
#|             i = 0
#|             tantque i < longueur(mot):
#|                 morceau = mot[i:i + largeur]
#|                 si longueur(morceau) == largeur et i + largeur < longueur(mot):
#|                     lignes.ajouter(morceau)
#|                 sinon:
#|                     courante = morceau
#|                 i += largeur
#|             continuer
#|         si courante == "":
#|             courante = mot
#|         sinonsi longueur(courante) + 1 + longueur(mot) <= largeur:
#|             courante = courante + " " + mot
#|         sinon:
#|             lignes.ajouter(courante)
#|             courante = mot
#|     si courante != "":
#|         lignes.ajouter(courante)
#|     retourner lignes
#|
#|
#| def emballer(texte, largeur=40, couper_mots=Vrai):
#|     """Découpe un texte en lignes d'au plus « largeur » caractères."""
#|     si largeur <= 0:
#|         lever ErreurValeur("la largeur doit être strictement positive")
#|     lignes = []
#|     for brute dans chaine(texte).remplacer("\r", "").diviser("\n"):
#|         si brute.supprimer_espaces() == "":
#|             lignes.ajouter("")
#|         sinon:
#|             pour ligne dans _emballer_ligne(brute, largeur, couper_mots):
#|                 lignes.ajouter(ligne)
#|     retourner "\n".joindre(lignes)
#|
#|
#| def indenter(texte, prefixe="  ", premiere_ligne=Vrai):
#|     """Ajoute un préfixe au début de chaque ligne non vide."""
#|     lignes = chaine(texte).remplacer("\r", "").diviser("\n")
#|     resultat = []
#|     pour i dans intervalle(longueur(lignes)):
#|         ligne = lignes[i]
#|         si ligne == "":
#|             resultat.ajouter("")
#|         sinonsi i == 0 et non premiere_ligne:
#|             resultat.ajouter(ligne)
#|         sinon:
#|             resultat.ajouter(prefixe + ligne)
#|     retourner "\n".joindre(resultat)
#|
#|
#| def tronquer(texte, largeur, suffixe="…"):
#|     """Tronque un texte à la largeur donnée avec un suffixe."""
#|     contenu = chaine(texte)
#|     si largeur <= 0:
#|         retourner ""
#|     si longueur(contenu) <= largeur:
#|         retourner contenu
#|     si longueur(suffixe) >= largeur:
#|         retourner suffixe[:largeur]
#|     retourner contenu[:largeur - longueur(suffixe)] + suffixe
#|
#|
#| def centrer(texte, largeur, remplissage=" "):
#|     """Centre un texte sur une largeur donnée avec un caractère de remplissage."""
#|     contenu = chaine(texte)
#|     si largeur <= longueur(contenu):
#|         retourner contenu
#|     si remplissage == "":
#|         lever ErreurValeur("le caractère de remplissage ne peut pas être vide")
#|     caractere = remplissage[0]
#|     manque = largeur - longueur(contenu)
#|     gauche = manque // 2
#|     droite = manque - gauche
#|     retourner caractere * gauche + contenu + caractere * droite
#|
#|
#| def decouper_paragraphes(texte):
#|     """Découpe un texte en paragraphes séparés par une ou plusieurs lignes vides."""
#|     paragraphes = []
#|     courant = []
#|     pour ligne dans chaine(texte).remplacer("\r", "").diviser("\n"):
#|         si ligne.supprimer_espaces() == "":
#|             si longueur(courant) > 0:
#|                 paragraphes.ajouter("\n".joindre(courant))
#|                 courant = []
#|         sinon:
#|             courant.ajouter(ligne.supprimer_espaces())
#|     si longueur(courant) > 0:
#|         paragraphes.ajouter("\n".joindre(courant))
#|     retourner paragraphes
#|
#|
#| def compter_mots(texte):
#|     """Compte le nombre de mots séparés par des espaces."""
#|     total = 0
#|     pour mot dans chaine(texte).diviser():
#|         si mot != "":
#|             total += 1
#|     retourner total
#|
#|
#| def colonnes(texte, largeur=40, nombre=2, espace=2):
#|     """Dispose un texte emballé sur plusieurs colonnes de largeur égale."""
#|     si nombre < 1:
#|         lever ErreurValeur("le nombre de colonnes doit être au moins 1")
#|     si espace < 0:
#|         lever ErreurValeur("l'espace entre colonnes ne peut pas être négatif")
#|     lignes = emballer(texte, largeur).diviser("\n")
#|     si nombre == 1:
#|         retourner "\n".joindre(lignes)
#|     nb_lignes = (longueur(lignes) + nombre - 1) // nombre
#|     resultat = []
#|     pour rangee dans intervalle(nb_lignes):
#|         cellules = []
#|         pour colonne dans intervalle(nombre):
#|             indice = rangee + colonne * nb_lignes
#|             contenu = lignes[indice] si indice < longueur(lignes) sinon ""
#|             si colonne < nombre - 1:
#|                 cellules.ajouter(contenu.aligner_gauche(largeur))
#|             sinon:
#|                 cellules.ajouter(contenu)
#|         ligne = (" " * espace).joindre(cellules)
#|         retourner_ligne = ligne.supprimer_espaces_droite()
#|         resultat.ajouter(retourner_ligne)
#|     retourner "\n".joindre(resultat)
#|
#|
#| def encadrer(texte, largeur=40, bord="─", coin="┌┐└┘"):
#|     """Encadre un texte emballé dans un cadre simple."""
#|     if largeur <= 0:
#|         lever ErreurValeur("la largeur doit être strictement positive")
#|     lignes = emballer(texte, largeur).diviser("\n")
#|     largeur_reelle = 0
#|     pour ligne dans lignes:
#|         si longueur(ligne) > largeur_reelle:
#|             largeur_reelle = longueur(ligne)
#|     haut = "+" + bord * (largeur_reelle + 2) + "+"
#|     bas = "+" + bord * (largeur_reelle + 2) + "+"
#|     sortie = [haut]
#|     pour ligne dans lignes:
#|         sortie.ajouter("| " + ligne.aligner_gauche(largeur_reelle) + " |")
#|     sortie.ajouter(bas)
#|     retourner "\n".joindre(sortie)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
