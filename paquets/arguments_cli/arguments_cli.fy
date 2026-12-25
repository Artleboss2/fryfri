#@@FRYFRI:PAQUET arguments_cli@@
# ==========================================================================
# FRYFRI — paquet « arguments_cli »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/arguments_cli/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer arguments_cli » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_arguments_cli():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "arguments_cli")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "arguments_cli.fy")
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

installer_arguments_cli()
afficher("Paquet « arguments_cli » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER arguments_cli.fy@@
#| """Paquet arguments_cli : analyser une ligne de commande en Frython pur.
#|
#| Inspiré de argparse et click, sans dépendance externe. Les options longues
#| s'écrivent --nom, les alias courts -n, les valeurs --nom=valeur ou --nom valeur.
#| Le double tiret -- termine les options.
#|
#| Utilisation :
#|     importer arguments_cli
#|     specification = {
#|         "sortie": {"alias": "-s", "defaut": "resultat.txt"},
#|         "verbeux": {"alias": "-v", "drapeau": Vrai}
#|     }
#|     resultat = arguments_cli.analyser(["-s", "donnees.txt", "--verbeux"], specification)
#| """
#|
#|
#| def _est_chiffre(c):
#|     code = ordinal(c)
#|     retourner code >= 48 et code <= 57
#|
#|
#| def _est_entier_texte(texte):
#|     si texte == "":
#|         retourner Faux
#|     debut = 0
#|     si texte[0] == "-" ou texte[0] == "+":
#|         debut = 1
#|     si debut >= longueur(texte):
#|         retourner Faux
#|     pour i dans intervalle(debut, longueur(texte)):
#|         si non _est_chiffre(texte[i]):
#|             retourner Faux
#|     retourner Vrai
#|
#|
#| def _est_decimal_texte(texte):
#|     si texte == "":
#|         retourner Faux
#|     debut = 0
#|     si texte[0] == "-" ou texte[0] == "+":
#|         debut = 1
#|     point = -1
#|     avant = 0
#|     apres = 0
#|     pour i dans intervalle(debut, longueur(texte)):
#|         c = texte[i]
#|         si c == ".":
#|             si point >= 0:
#|                 retourner Faux
#|             point = i
#|         sinonsi _est_chiffre(c):
#|             si point < 0:
#|                 avant += 1
#|             sinon:
#|                 apres += 1
#|         sinon:
#|             retourner Faux
#|     si point < 0:
#|         retourner avant > 0
#|     retourner avant > 0 et apres > 0
#|
#|
#| def _convertir(valeur, attendu, nom_option):
#|     si attendu == Rien ou attendu == "chaine":
#|         retourner valeur
#|     si attendu == "entier":
#|         si non _est_entier_texte(valeur):
#|             lever ErreurValeur("nombre entier attendu pour --" + nom_option + " : « " + chaine(valeur) + " »")
#|         retourner entier(valeur)
#|     si attendu == "decimal":
#|         si non _est_entier_texte(valeur) et non _est_decimal_texte(valeur):
#|             lever ErreurValeur("nombre décimal attendu pour --" + nom_option + " : « " + chaine(valeur) + " »")
#|         retourner decimal(valeur)
#|     lever ErreurValeur("type de valeur inconnu pour --" + nom_option + " : « " + chaine(attendu) + " »")
#|
#|
#| def _table_options(specification):
#|     correspondances = {}
#|     metadonnees = {}
#|     pour nom dans specification.cles():
#|         si nom == "positionnels":
#|             lever ErreurValeur("le nom d'option « positionnels » est réservé")
#|         regle = specification[nom]
#|         si type(regle) != type({}):
#|             lever ErreurType("la spécification de l'option « " + chaine(nom) + " » doit être un dictionnaire")
#|         option_longue = "--" + chaine(nom)
#|         si option_longue dans correspondances:
#|             lever ErreurValeur("option en double : « " + option_longue + " »")
#|         correspondances[option_longue] = nom
#|         alias = regle.obtenir("alias", Rien)
#|         si alias != Rien:
#|             liste_alias = []
#|             si type(alias) == type(""):
#|                 liste_alias = [alias]
#|             sinonsi type(alias) == type([]):
#|                 liste_alias = alias
#|             sinon:
#|                 lever ErreurType("les alias de --" + chaine(nom) + " doivent être une chaîne ou une liste")
#|             pour a dans liste_alias:
#|                 si type(a) != type("") ou non a.commencer_par("-"):
#|                     lever ErreurValeur("alias invalide pour --" + chaine(nom) + " : « " + chaine(a) + " »")
#|                 si a dans correspondances:
#|                     lever ErreurValeur("alias en double : « " + chaine(a) + " »")
#|                 correspondances[a] = nom
#|         metadonnees[nom] = regle
#|     retourner (correspondances, metadonnees)
#|
#|
#| def decouper_ligne(commande):
#|     """Découpe une ligne de commande en arguments, en respectant les guillemets."""
#|     source = chaine(commande)
#|     jetons = []
#|     courant = []
#|     dans_mot = Faux
#|     quote = Rien
#|     i = 0
#|     tantque i < longueur(source):
#|         c = source[i]
#|         si quote != Rien:
#|             si c == quote:
#|                 quote = Rien
#|             sinonsi c == "\\" et quote == '"' et i + 1 < longueur(source):
#|                 i += 1
#|                 courant.ajouter(source[i])
#|             sinon:
#|                 courant.ajouter(c)
#|             dans_mot = Vrai
#|         sinonsi c == '"' ou c == "'":
#|             quote = c
#|             dans_mot = Vrai
#|         sinonsi c == " " ou c == "\t" ou c == "\n":
#|             si dans_mot:
#|                 jetons.ajouter("".joindre(courant))
#|                 courant = []
#|                 dans_mot = Faux
#|         sinonsi c == "\\" et i + 1 < longueur(source):
#|             i += 1
#|             courant.ajouter(source[i])
#|             dans_mot = Vrai
#|         sinon:
#|             courant.ajouter(c)
#|             dans_mot = Vrai
#|         i += 1
#|     si quote != Rien:
#|         lever ErreurValeur("guillemet non fermé dans la ligne de commande")
#|     si dans_mot:
#|         jetons.ajouter("".joindre(courant))
#|     retourner jetons
#|
#|
#| def _verifier_positionnels(positionnels, attendu):
#|     si attendu == Rien:
#|         retourner
#|     si type(attendu) == type(1):
#|         si longueur(positionnels) != attendu:
#|             lever ErreurValeur("nombre d'arguments positionnels incorrect : " + chaine(attendu) + " attendu(s), " + chaine(longueur(positionnels)) + " reçu(s)")
#|     sinonsi type(attendu) == type([]):
#|         si longueur(positionnels) < longueur(attendu):
#|             lever ErreurValeur("arguments positionnels manquants : " + ", ".joindre(attendu))
#|         si longueur(positionnels) > longueur(attendu):
#|             lever ErreurValeur("trop d'arguments positionnels (attendu : " + ", ".joindre(attendu) + ")")
#|     sinonsi type(attendu) == type(()):
#|         si longueur(attendu) != 2:
#|             lever ErreurValeur("positionnels_attendus doit être un entier, une liste de noms ou un couple (minimum, maximum)")
#|         minimum_attendu = attendu[0]
#|         maximum_attendu = attendu[1]
#|         si longueur(positionnels) < minimum_attendu:
#|             lever ErreurValeur("trop peu d'arguments positionnels (" + chaine(minimum_attendu) + " minimum)")
#|         si maximum_attendu != Rien et longueur(positionnels) > maximum_attendu:
#|             lever ErreurValeur("trop d'arguments positionnels (" + chaine(maximum_attendu) + " maximum)")
#|     sinon:
#|         lever ErreurType("positionnels_attendus doit être un entier, une liste de noms ou un couple (minimum, maximum)")
#|
#|
#| def analyser(arguments, specification, positionnels_attendus=Rien):
#|     """Analyse une liste d'arguments selon une spécification d'options."""
#|     si type(arguments) != type([]):
#|         lever ErreurType("les arguments doivent être une liste de chaînes")
#|     si type(specification) != type({}):
#|         lever ErreurType("la spécification doit être un dictionnaire")
#|     correspondances, metadonnees = _table_options(specification)
#|     resultat = {}
#|     pour nom dans metadonnees.cles():
#|         regle = metadonnees[nom]
#|         si regle.obtenir("drapeau", Faux):
#|             resultat[nom] = regle.obtenir("defaut", Faux)
#|         sinonsi regle.obtenir("multiple", Faux):
#|             resultat[nom] = regle.obtenir("defaut", [])
#|         sinon:
#|             resultat[nom] = regle.obtenir("defaut", Rien)
#|     positionnels = []
#|     fournis = {}
#|     i = 0
#|     fin_options = Faux
#|     tantque i < longueur(arguments):
#|         jeton = arguments[i]
#|         si type(jeton) != type(""):
#|             lever ErreurType("chaque argument doit être une chaîne")
#|         si fin_options:
#|             positionnels.ajouter(jeton)
#|             i += 1
#|             continuer
#|         si jeton == "--":
#|             fin_options = Vrai
#|             i += 1
#|             continuer
#|         si longueur(jeton) > 1 et jeton.commencer_par("-"):
#|             nom_jeton = jeton
#|             valeur_inline = Rien
#|             egal = jeton.trouver("=")
#|             si jeton.commencer_par("--") et egal > 2:
#|                 nom_jeton = jeton[:egal]
#|                 valeur_inline = jeton[egal + 1:]
#|             si non (nom_jeton dans correspondances):
#|                 lever ErreurValeur("option inconnue : « " + nom_jeton + " »")
#|             nom = correspondances[nom_jeton]
#|             regle = metadonnees[nom]
#|             si regle.obtenir("drapeau", Faux):
#|                 si valeur_inline != Rien:
#|                     lever ErreurValeur("l'option « " + nom_jeton + " » ne prend pas de valeur")
#|                 resultat[nom] = Vrai
#|                 fournis[nom] = Vrai
#|                 i += 1
#|                 continuer
#|             valeur = valeur_inline
#|             si valeur == Rien:
#|                 si i + 1 >= longueur(arguments):
#|                     lever ErreurValeur("valeur manquante pour l'option « " + nom_jeton + " »")
#|                 candidat = arguments[i + 1]
#|                 si candidat == "--" ou (longueur(candidat) > 1 et candidat.commencer_par("-") et candidat dans correspondances):
#|                     lever ErreurValeur("valeur manquante pour l'option « " + nom_jeton + " »")
#|                 valeur = candidat
#|                 i += 1
#|             valeur_convertie = _convertir(valeur, regle.obtenir("type", "chaine"), nom)
#|             choix = regle.obtenir("choix", Rien)
#|             si choix != Rien:
#|                 si non (valeur_convertie dans choix):
#|                     lever ErreurValeur("valeur invalide pour « " + nom_jeton + " » : « " + chaine(valeur_convertie) + " »")
#|             si regle.obtenir("multiple", Faux):
#|                 si non fournis.obtenir(nom, Faux):
#|                     resultat[nom] = []
#|                 resultat[nom].ajouter(valeur_convertie)
#|             sinon:
#|                 resultat[nom] = valeur_convertie
#|             fournis[nom] = Vrai
#|             i += 1
#|         sinon:
#|             positionnels.ajouter(jeton)
#|             i += 1
#|     pour nom dans metadonnees.cles():
#|         regle = metadonnees[nom]
#|         si regle.obtenir("obligatoire", Faux) et non (nom dans fournis):
#|             lever ErreurValeur("option obligatoire manquante : --" + chaine(nom))
#|     _verifier_positionnels(positionnels, positionnels_attendus)
#|     resultat["positionnels"] = positionnels
#|     retourner resultat
#|
#|
#| def formater_aide(specification, description="", programme="programme"):
#|     """Produit un texte d'aide lisible pour une spécification d'options."""
#|     correspondances, metadonnees = _table_options(specification)
#|     lignes = ["Utilisation : " + chaine(programme) + " [options]"]
#|     si description != "":
#|         lignes.ajouter("")
#|         lignes.ajouter(chaine(description))
#|     lignes.ajouter("")
#|     lignes.ajouter("Options :")
#|     gauches = []
#|     droites = []
#|     pour nom dans metadonnees.cles():
#|         regle = metadonnees[nom]
#|         morceaux = ["--" + chaine(nom)]
#|         alias = regle.obtenir("alias", Rien)
#|         si alias != Rien:
#|             si type(alias) == type(""):
#|                 morceaux.ajouter(alias)
#|             sinon:
#|                 pour a dans alias:
#|                     morceaux.ajouter(chaine(a))
#|         gauche = ", ".joindre(morceaux)
#|         si non regle.obtenir("drapeau", Faux):
#|             gauche += " " + chaine(regle.obtenir("valeur", "VALEUR"))
#|         droite = chaine(regle.obtenir("description", ""))
#|         details = []
#|         si regle.obtenir("obligatoire", Faux):
#|             details.ajouter("obligatoire")
#|         choix = regle.obtenir("choix", Rien)
#|         si choix != Rien:
#|             elements = []
#|             pour element dans choix:
#|                 elements.ajouter("« " + chaine(element) + " »")
#|             details.ajouter("choix : " + ", ".joindre(elements))
#|         defaut = regle.obtenir("defaut", Rien)
#|         si defaut != Rien et non regle.obtenir("drapeau", Faux):
#|             details.ajouter("défaut : " + chaine(defaut))
#|         si longueur(details) > 0:
#|             si droite != "":
#|                 droite += " "
#|             droite += "(" + "; ".joindre(details) + ")"
#|         gauches.ajouter(gauche)
#|         droites.ajouter(droite)
#|     largeur_gauche = 0
#|     pour g dans gauches:
#|         si longueur(g) > largeur_gauche:
#|             largeur_gauche = longueur(g)
#|     pour i dans intervalle(longueur(gauches)):
#|         ligne = "  " + gauches[i].aligner_gauche(largeur_gauche + 2) + droites[i]
#|         lignes.ajouter(ligne.supprimer_espaces_droite())
#|     retourner "\n".joindre(lignes) + "\n"
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
