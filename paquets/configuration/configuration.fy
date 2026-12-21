#@@FRYFRI:PAQUET configuration@@
# ==========================================================================
# FRYFRI — paquet « configuration »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/configuration/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer configuration » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_configuration():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "configuration")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "configuration.fy")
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

installer_configuration()
afficher("Paquet « configuration » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER configuration.fy@@
#| """Paquet configuration : lire et écrire des fichiers de configuration INI.
#|
#| Inspiré de configparser, écrit en Frython pur. Le texte INI est analysé en
#| dictionnaires : une section nommée donne un dictionnaire de clés/valeurs, et
#| les clés placées avant toute section sont rangées dans la section "".
#|
#| Utilisation :
#|     importer configuration
#|     donnees = configuration.analyser("[serveur]\nport = 8080\n")
#|     afficher(configuration.obtenir_entier(donnees, "serveur", "port"))
#| """
#|
#|
#| def _erreur(message, ligne=Rien):
#|     si ligne == Rien:
#|         lever ErreurValeur("Configuration invalide : " + message)
#|     lever ErreurValeur("Configuration invalide (ligne " + chaine(ligne) + ") : " + message)
#|
#|
#| def _sans_commentaire(ligne):
#|     quote = Rien
#|     i = 0
#|     tantque i < longueur(ligne):
#|         c = ligne[i]
#|         si quote != Rien:
#|             si quote == '"' et c == "\\":
#|                 i += 2
#|                 continuer
#|             si c == quote:
#|                 quote = Rien
#|         sinon:
#|             si c == '"' ou c == "'":
#|                 quote = c
#|             sinonsi (c == "#" ou c == ";") et (i == 0 ou ligne[i - 1] == " " ou ligne[i - 1] == "\t"):
#|                 retourner ligne[:i].supprimer_espaces_droite()
#|         i += 1
#|     retourner ligne.supprimer_espaces_droite()
#|
#|
#| def _indice_separateur(ligne):
#|     quote = Rien
#|     i = 0
#|     tantque i < longueur(ligne):
#|         c = ligne[i]
#|         si quote != Rien:
#|             si quote == '"' et c == "\\":
#|                 i += 2
#|                 continuer
#|             si c == quote:
#|                 quote = Rien
#|         sinon:
#|             si c == '"' ou c == "'":
#|                 quote = c
#|             sinonsi c == "=" ou c == ":":
#|                 retourner i
#|         i += 1
#|     retourner -1
#|
#|
#| def _texte_valeur(texte):
#|     t = texte.supprimer_espaces()
#|     si longueur(t) >= 2 et t[0] == '"' et t[-1] == '"':
#|         interieur = t[1:longueur(t) - 1]
#|         morceaux = []
#|         i = 0
#|         tantque i < longueur(interieur):
#|             c = interieur[i]
#|             si c == "\\" et i + 1 < longueur(interieur):
#|                 i += 1
#|                 e = interieur[i]
#|                 si e == "n":
#|                     morceaux.ajouter("\n")
#|                 sinonsi e == "t":
#|                     morceaux.ajouter("\t")
#|                 sinonsi e == "r":
#|                     morceaux.ajouter("\r")
#|                 sinonsi e == '"':
#|                     morceaux.ajouter('"')
#|                 sinonsi e == "\\":
#|                     morceaux.ajouter("\\")
#|                 sinon:
#|                     morceaux.ajouter(e)
#|             sinon:
#|                 morceaux.ajouter(c)
#|             i += 1
#|         retourner "".joindre(morceaux)
#|     si longueur(t) >= 2 et t[0] == "'" and t[-1] == "'":
#|         retourner t[1:longueur(t) - 1]
#|     retourner t
#|
#|
#| def analyser(texte):
#|     """Analyse un texte INI et renvoie un dictionnaire de sections."""
#|     si type(texte) != type(""):
#|         lever ErreurType("analyser attend une chaîne de caractères")
#|     sections = {"": {}}
#|     courante = ""
#|     lignes = texte.remplacer("\r", "").diviser("\n")
#|     pour numero dans intervalle(1, longueur(lignes) + 1):
#|         nettoyee = _sans_commentaire(lignes[numero - 1])
#|         ligne = nettoyee.supprimer_espaces()
#|         si ligne == "":
#|             continuer
#|         si ligne.commencer_par("["):
#|             si non ligne.finir_par("]"):
#|                 _erreur("section non fermée par « ] »", numero)
#|             nom = ligne[1:longueur(ligne) - 1].supprimer_espaces()
#|             si nom == "":
#|                 _erreur("nom de section vide", numero)
#|             si nom dans sections:
#|                 _erreur("section en double : « " + nom + " »", numero)
#|             sections[nom] = {}
#|             courante = nom
#|             continuer
#|         separateur = _indice_separateur(ligne)
#|         si separateur < 0:
#|             _erreur("ligne sans « = » ni « : »", numero)
#|         cle = ligne[:separateur].supprimer_espaces()
#|         si cle == "":
#|             _erreur("clé vide", numero)
#|         valeur = _texte_valeur(ligne[separateur + 1:])
#|         sections[courante][cle] = valeur
#|     resultat = {}
#|     pour nom dans sections.cles():
#|         si nom != "" ou longueur(sections[""]) > 0:
#|             resultat[nom] = sections[nom]
#|     retourner resultat
#|
#|
#| def _valeur_ini(valeur):
#|     genre = type(valeur)
#|     si genre == type(Rien):
#|         retourner ""
#|     si genre == type(Vrai):
#|         si valeur:
#|             retourner "true"
#|         retourner "false"
#|     si genre == type(0) ou genre == type(0.0):
#|         retourner chaine(valeur)
#|     si genre == type([]):
#|         morceaux = []
#|         pour element dans valeur:
#|             morceaux.ajouter(_valeur_ini(element))
#|         retourner ", ".joindre(morceaux)
#|     si genre != type(""):
#|         lever ErreurType("valeur INI non prise en charge : « " + chaine(genre) + " »")
#|     texte = valeur
#|     besoin = Faux
#|     si texte == "" ou texte != texte.supprimer_espaces():
#|         besoin = Vrai
#|     pour c dans texte:
#|         si c dans "#;=:[]\"'\n\r\t,":
#|             besoin = Vrai
#|     si non besoin:
#|         retourner texte
#|     echappe = []
#|     pour c dans texte:
#|         si c == "\\":
#|             echappe.ajouter("\\\\")
#|         sinonsi c == '"':
#|             echappe.ajouter('\\"')
#|         sinonsi c == "\n":
#|             echappe.ajouter("\\n")
#|         sinonsi c == "\r":
#|             echappe.ajouter("\\r")
#|         sinonsi c == "\t":
#|             echappe.ajouter("\\t")
#|         sinon:
#|             echappe.ajouter(c)
#|     retourner '"' + "".joindre(echappe) + '"'
#|
#|
#| def _ligne_ini(cle, valeur, espace):
#|     retourner chaine(cle) + espace + _valeur_ini(valeur)
#|
#|
#| def vers_ini(donnees, espace=" = "):
#|     """Produit un texte INI à partir d'un dictionnaire de sections."""
#|     si type(donnees) != type({}):
#|         lever ErreurType("vers_ini attend un dictionnaire")
#|     globales = []
#|     sections = []
#|     pour nom dans donnees.cles():
#|         valeur = donnees[nom]
#|         si type(valeur) == type({}):
#|             if nom == "":
#|                 pour cle dans valeur.cles():
#|                     globales.ajouter((cle, valeur[cle]))
#|             sinon:
#|                 sections.ajouter((nom, valeur))
#|         sinon:
#|             globales.ajouter((nom, valeur))
#|     lignes = []
#|     pour entree dans globales:
#|         lignes.ajouter(_ligne_ini(entree[0], entree[1], espace))
#|     pour section dans sections:
#|         si longueur(lignes) > 0:
#|             lignes.ajouter("")
#|         lignes.ajouter("[" + chaine(section[0]) + "]")
#|         for cle dans section[1].cles():
#|             lignes.ajouter(_ligne_ini(cle, section[1][cle], espace))
#|     si longueur(lignes) == 0:
#|         retourner ""
#|     retourner "\n".joindre(lignes) + "\n"
#|
#|
#| def formater(donnees, espace=" = "):
#|     """Alias de vers_ini."""
#|     retourner vers_ini(donnees, espace)
#|
#|
#| def valider(texte):
#|     """Renvoie Vrai si le texte INI est valide, Faux sinon."""
#|     essayer:
#|         analyser(texte)
#|         retourner Vrai
#|     sauf ErreurValeur:
#|         retourner Faux
#|     sauf ErreurType:
#|         retourner Faux
#|
#|
#| def sections(donnees):
#|     """Renvoie la liste des noms de sections nommées."""
#|     resultat = []
#|     pour nom dans donnees.cles():
#|         si nom != "" et type(donnees[nom]) == type({}):
#|             resultat.ajouter(nom)
#|     retourner resultat
#|
#|
#| def obtenir(donnees, section, cle, defaut=Rien):
#|     """Renvoie la valeur d'une clé dans une section, ou le défaut fourni."""
#|     si type(donnees) != type({}):
#|         retourner defaut
#|     si section == Rien:
#|         section = ""
#|     si non (section dans donnees et type(donnees[section]) == type({})):
#|         retourner defaut
#|     retourner donnees[section].obtenir(cle, defaut)
#|
#|
#| def obtenir_entier(donnees, section, cle, defaut=Rien):
#|     """Renvoie une valeur convertie en entier ; erreur si la conversion échoue."""
#|     valeur = obtenir(donnees, section, cle, Rien)
#|     si valeur == Rien:
#|         retourner defaut
#|     essayer:
#|         retourner entier(valeur)
#|     sauf ErreurValeur:
#|         lever ErreurValeur("la clé « " + chaine(cle) + " » n'est pas un entier valide : « " + chaine(valeur) + " »")
#|
#|
#| def obtenir_decimal(donnees, section, cle, defaut=Rien):
#|     """Renvoie une valeur convertie en décimal ; erreur si la conversion échoue."""
#|     valeur = obtenir(donnees, section, cle, Rien)
#|     si valeur == Rien:
#|         retourner defaut
#|     essayer:
#|         retourner decimal(valeur)
#|     sauf ErreurValeur:
#|         lever ErreurValeur("la clé « " + chaine(cle) + " » n'est pas un décimal valide : « " + chaine(valeur) + " »")
#|
#|
#| def obtenir_booleen(donnees, section, cle, defaut=Rien):
#|     """Convertit une valeur INI en booléen (oui/non, true/false, 1/0...)."""
#|     valeur = obtenir(donnees, section, cle, Rien)
#|     si valeur == Rien:
#|         retourner defaut
#|     texte = chaine(valeur).supprimer_espaces().minuscule()
#|     si texte dans ["true", "vrai", "1", "oui", "yes", "on"]:
#|         retourner Vrai
#|     si texte dans ["false", "faux", "0", "non", "no", "off"]:
#|         retourner Faux
#|     lever ErreurValeur("la clé « " + chaine(cle) + " » n'est pas un booléen valide : « " + chaine(valeur) + " »")
#|
#|
#| def obtenir_liste(donnees, section, cle, separateur=",", defaut=Rien):
#|     """Découpe une valeur INI en liste selon le séparateur donné."""
#|     valeur = obtenir(donnees, section, cle, Rien)
#|     si valeur == Rien:
#|         si defaut == Rien:
#|             retourner []
#|         retourner defaut
#|     texte = chaine(valeur).supprimer_espaces()
#|     si texte == "":
#|         retourner []
#|     resultat = []
#|     pour morceau dans texte.diviser(separateur):
#|         propre = morceau.supprimer_espaces()
#|         si propre != "":
#|             resultat.ajouter(propre)
#|     retourner resultat
#|
#|
#| def _copier_dict(dictionnaire):
#|     resultat = {}
#|     pour cle dans dictionnaire.cles():
#|         valeur = dictionnaire[cle]
#|         si type(valeur) == type({}):
#|             resultat[cle] = _copier_dict(valeur)
#|         sinonsi type(valeur) == type([]):
#|             resultat[cle] = liste(valeur)
#|         sinon:
#|             resultat[cle] = valeur
#|     retourner resultat
#|
#|
#| def fusionner(base, autre):
#|     """Fusionne deux configurations sans modifier les dictionnaires d'origine."""
#|     resultat = _copier_dict(base)
#|     pour section dans autre.cles():
#|         valeur = autre[section]
#|         si type(valeur) == type({}):
#|             si section dans resultat et type(resultat[section]) == type({}):
#|                 pour cle dans valeur.cles():
#|                     sous = valeur[cle]
#|                     si type(sous) == type({}) and cle dans resultat[section] et type(resultat[section][cle]) == type({}):
#|                         resultat[section][cle] = fusionner(resultat[section][cle], sous)
#|                     sinon:
#|                         resultat[section][cle] = _copier_dict(sous) si type(sous) == type({}) sinon sous
#|             sinon:
#|                 resultat[section] = _copier_dict(valeur)
#|         sinon:
#|             resultat[section] = valeur
#|     retourner resultat
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
