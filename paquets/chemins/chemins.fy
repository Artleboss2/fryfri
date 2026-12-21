#@@FRYFRI:PAQUET chemins@@
# ==========================================================================
# FRYFRI — paquet « chemins »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/chemins/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer chemins » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_chemins():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "chemins")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "chemins.fy")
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

installer_chemins()
afficher("Paquet « chemins » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER chemins.fy@@
#| """Paquet chemins : manipuler des chemins de fichiers en Frython pur.
#|
#| Inspiré de pathlib, sans accès au disque ni au système.
#| Les chemins sont des chaînes ; les deux séparateurs (barre oblique et
#| antislash) sont acceptés et normalisés en barre oblique.
#|
#| Utilisation :
#|     importer chemins
#|     afficher(chemins.joindre("projets", "frython", "main.fy"))
#| """
#|
#|
#| def _separateurs(chemin):
#|     retourner chemin.remplacer("\\", "/")
#|
#|
#| def _prefixe(chemin):
#|     t = _separateurs(chemin)
#|     si t.commencer_par("/"):
#|         retourner "/"
#|     si longueur(t) >= 2 et t[1] == ":" et t[0].est_alpha():
#|         si longueur(t) >= 3 et t[2] == "/":
#|             retourner t[0] + ":/"
#|         retourner t[0] + ":"
#|     retourner ""
#|
#|
#| def _est_prefixe_absolu(prefixe):
#|     retourner prefixe.commencer_par("/") ou prefixe.finir_par("/")
#|
#|
#| def _segments_bruts(texte):
#|     morceaux = _separateurs(texte).diviser("/")
#|     resultat = []
#|     pour morceau dans morceaux:
#|         si morceau != "":
#|             resultat.ajouter(morceau)
#|     retourner resultat
#|
#|
#| def normaliser(chemin):
#|     """Nettoie un chemin : séparateurs, segments vides, points et doubles points."""
#|     si type(chemin) != type(""):
#|         chemin = chaine(chemin)
#|     texte = _separateurs(chemin)
#|     prefixe = _prefixe(texte)
#|     reste = texte[longueur(prefixe):]
#|     absolu = _est_prefixe_absolu(prefixe)
#|     pile = []
#|     pour segment dans _segments_bruts(reste):
#|         si segment == ".":
#|             continuer
#|         si segment == "..":
#|             si longueur(pile) > 0 et pile[-1] != "..":
#|                 pile = pile[:longueur(pile) - 1]
#|             sinonsi non absolu:
#|                 pile.ajouter("..")
#|         sinon:
#|             pile.ajouter(segment)
#|     resultat = prefixe + "/".joindre(pile)
#|     si resultat == "":
#|         retourner "."
#|     si resultat == "/":
#|         retourner "/"
#|     si prefixe != "" et longueur(pile) == 0 and _est_prefixe_absolu(prefixe):
#|         retourner prefixe
#|     retourner resultat
#|
#|
#| def joindre(*morceaux):
#|     """Assemble des morceaux de chemin ; un morceau absolu remplace le début."""
#|     resultat = ""
#|     pour morceau dans morceaux:
#|         texte = _separateurs(chaine(morceau))
#|         si texte == "":
#|             continuer
#|         si resultat == "":
#|             resultat = texte
#|         sinonsi est_absolu(texte):
#|             resultat = texte
#|         sinonsi resultat.finir_par("/"):
#|             resultat = resultat + texte
#|         sinon:
#|             resultat = resultat + "/" + texte
#|     si resultat == "":
#|         retourner ""
#|     retourner normaliser(resultat)
#|
#|
#| def joindre_tout(morceaux):
#|     """Assemble une liste de morceaux de chemin, de gauche à droite."""
#|     resultat = ""
#|     pour morceau dans morceaux:
#|         resultat = joindre(resultat, morceau)
#|     retourner resultat
#|
#|
#| def est_absolu(chemin):
#|     """Indique si le chemin part de la racine ou d'une lettre de lecteur."""
#|     retourner _est_prefixe_absolu(_prefixe(chaine(chemin)))
#|
#|
#| def est_relatif(chemin):
#|     """Indique si le chemin est relatif."""
#|     retourner non est_absolu(chemin)
#|
#|
#| def racine(chemin):
#|     """Renvoie la racine (« / », « C:/ »...) ou une chaîne vide."""
#|     retourner _prefixe(chaine(chemin))
#|
#|
#| def parties(chemin):
#|     """Renvoie la liste des segments utiles d'un chemin normalisé."""
#|     texte = normaliser(chemin)
#|     prefixe = _prefixe(texte)
#|     reste = texte[longueur(prefixe):]
#|     absolu = _est_prefixe_absolu(prefixe)
#|     pile = []
#|     pour segment dans _segments_bruts(reste):
#|         si segment == ".":
#|             continuer
#|         si segment == "..":
#|             si longueur(pile) > 0 et pile[-1] != "..":
#|                 pile = pile[:longueur(pile) - 1]
#|             sinonsi non absolu:
#|                 pile.ajouter("..")
#|         sinon:
#|             pile.ajouter(segment)
#|     retourner pile
#|
#|
#| def nom_fichier(chemin):
#|     """Renvoie le dernier segment du chemin (nom du fichier ou du dossier)."""
#|     texte = normaliser(chemin)
#|     si texte == "/" ou texte.finir_par("/"):
#|         retourner ""
#|     indice = texte.rfind("/")
#|     si indice < 0:
#|         retourner texte
#|     retourner texte[indice + 1:]
#|
#|
#| def dossier_parent(chemin):
#|     """Renvoie le dossier parent ; « . » pour un nom relatif sans parent."""
#|     texte = normaliser(chemin)
#|     prefixe = _prefixe(texte)
#|     morceaux = parties(texte)
#|     si longueur(morceaux) <= 1:
#|         si prefixe != "":
#|             retourner prefixe
#|         retourner "."
#|     parent = morceaux[:longueur(morceaux) - 1]
#|     resultat = prefixe + "/".joindre(parent)
#|     si resultat == "":
#|         retourner "."
#|     retourner resultat
#|
#|
#| def nom_sans_extension(chemin):
#|     """Renvoie le nom du fichier sans sa dernière extension."""
#|     nom = nom_fichier(chemin)
#|     indice = nom.rfind(".")
#|     si indice <= 0:
#|         retourner nom
#|     retourner nom[:indice]
#|
#|
#| def extension(chemin):
#|     """Renvoie l'extension avec son point (« .fy ») ou une chaîne vide."""
#|     nom = nom_fichier(chemin)
#|     indice = nom.rfind(".")
#|     si indice <= 0 ou indice == longueur(nom) - 1:
#|         retourner ""
#|     retourner nom[indice:]
#|
#|
#| def remplacer_extension(chemin, nouvelle_extension):
#|     """Remplace la dernière extension d'un chemin par celle fournie."""
#|     si type(chemin) != type(""):
#|         chemin = chaine(chemin)
#|     if nouvelle_extension != "":
#|         nouvelle_extension = chaine(nouvelle_extension)
#|         si non nouvelle_extension.commencer_par("."):
#|             nouvelle_extension = "." + nouvelle_extension
#|     actuelle = extension(chemin)
#|     si actuelle != "":
#|         retourner chemin[:longueur(chemin) - longueur(actuelle)] + nouvelle_extension
#|     retourner chemin + nouvelle_extension
#|
#|
#| def ajouter_extension(chemin, nouvelle_extension):
#|     """Ajoute une extension seulement si le nom n'en a pas déjà une."""
#|     si extension(chemin) != "":
#|         retourner chaine(chemin)
#|     retourner remplacer_extension(chemin, nouvelle_extension)
#|
#|
#| def analyser(chemin):
#|     """Renvoie un dictionnaire détaillant un chemin."""
#|     texte = normaliser(chemin)
#|     prefixe = _prefixe(texte)
#|     morceaux = parties(texte)
#|     nom = nom_fichier(texte)
#|     retourner {
#|         "normalise": texte,
#|         "racine": prefixe,
#|         "absolu": est_absolu(texte),
#|         "parties": morceaux,
#|         "dossiers": morceaux[:maximum(longueur(morceaux) - 1, 0)],
#|         "nom": nom,
#|         "nom_sans_extension": nom_sans_extension(texte),
#|         "extension": extension(texte),
#|         "parent": dossier_parent(texte)
#|     }
#|
#|
#| def est_dans(chemin, dossier):
#|     """Indique si le chemin se trouve dans le dossier donné (après normalisation)."""
#|     c = normaliser(chemin)
#|     d = normaliser(dossier)
#|     si c == d:
#|         retourner Vrai
#|     si d == "/":
#|         retourner c.commencer_par("/")
#|     si d.finir_par("/"):
#|         retourner c.commencer_par(d)
#|     retourner c.commencer_par(d + "/")
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
