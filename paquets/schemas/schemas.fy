#@@FRYFRI:PAQUET schemas@@
# ==========================================================================
# FRYFRI — paquet « schemas »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/schemas/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer schemas » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_schemas():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "schemas")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "schemas.fy")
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

installer_schemas()
afficher("Paquet « schemas » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER schemas.fy@@
#| """Paquet schemas : validation de dictionnaires avec un schéma.
#|
#| Inspiré de pydantic, écrit en Frython pur. Un modèle est un dictionnaire de
#| champs construits avec champ_chaine, champ_entier, champ_decimal,
#| champ_booleen, champ_choix, champ_liste, champ_dictionnaire ou
#| champ_personnalise. Valider renvoie les données converties et la liste des
#| erreurs, champ par champ.
#|
#| Utilisation :
#|     importer schemas
#|     modele = schemas.construire_modele("utilisateur", {
#|         "nom": schemas.champ_chaine(min_longueur=2),
#|         "age": schemas.champ_entier(minimum=0, maximum=150)
#|     })
#|     resultat = schemas.valider(modele, {"nom": "Ada", "age": 36})
#| """
#|
#|
#| def champ_chaine(obligatoire=Vrai, defaut=Rien, min_longueur=0, max_longueur=Rien):
#|     """Champ texte, avec longueur minimale et maximale optionnelles."""
#|     retourner {
#|         "genre": "chaine",
#|         "obligatoire": obligatoire,
#|         "defaut": defaut,
#|         "min_longueur": min_longueur,
#|         "max_longueur": max_longueur
#|     }
#|
#|
#| def champ_entier(obligatoire=Vrai, defaut=Rien, minimum=Rien, maximum=Rien, forcer=Faux):
#|     """Champ entier, bornes optionnelles ; forcer accepte une chaîne numérique."""
#|     retourner {
#|         "genre": "entier",
#|         "obligatoire": obligatoire,
#|         "defaut": defaut,
#|         "minimum": minimum,
#|         "maximum": maximum,
#|         "forcer": forcer
#|     }
#|
#|
#| def champ_decimal(obligatoire=Vrai, defaut=Rien, minimum=Rien, maximum=Rien, forcer=Faux):
#|     """Champ décimal, bornes optionnelles ; forcer accepte une chaîne numérique."""
#|     retourner {
#|         "genre": "decimal",
#|         "obligatoire": obligatoire,
#|         "defaut": defaut,
#|         "minimum": minimum,
#|         "maximum": maximum,
#|         "forcer": forcer
#|     }
#|
#|
#| def champ_booleen(obligatoire=Vrai, defaut=Rien, forcer=Faux):
#|     """Champ booléen ; forcer accepte oui/non, vrai/faux, 1/0."""
#|     retourner {
#|         "genre": "booleen",
#|         "obligatoire": obligatoire,
#|         "defaut": defaut,
#|         "forcer": forcer
#|     }
#|
#|
#| def champ_choix(choix, obligatoire=Vrai, defaut=Rien):
#|     """Champ dont la valeur doit appartenir à une liste de choix."""
#|     si type(choix) != type([]) or longueur(choix) == 0:
#|         lever ErreurValeur("choix doit être une liste non vide")
#|     retourner {
#|         "genre": "choix",
#|         "obligatoire": obligatoire,
#|         "defaut": defaut,
#|         "choix": choix
#|     }
#|
#|
#| def champ_liste(element=Rien, obligatoire=Vrai, defaut=Rien):
#|     """Champ liste ; element est un descripteur de champ pour chaque valeur."""
#|     retourner {
#|         "genre": "liste",
#|         "obligatoire": obligatoire,
#|         "defaut": defaut,
#|         "element": element
#|     }
#|
#|
#| def champ_dictionnaire(obligatoire=Vrai, defaut=Rien):
#|     """Champ dictionnaire libre."""
#|     retourner {
#|         "genre": "dictionnaire",
#|         "obligatoire": obligatoire,
#|         "defaut": defaut
#|     }
#|
#|
#| def champ_personnalise(verificateur, message="valeur invalide", obligatoire=Vrai, defaut=Rien):
#|     """Champ validé par une fonction verificateur(valeur) → booléen."""
#|     si non appelable(verificateur):
#|         lever ErreurType("le vérificateur doit être appelable")
#|     retourner {
#|         "genre": "personnalise",
#|         "obligatoire": obligatoire,
#|         "defaut": defaut,
#|         "verificateur": verificateur,
#|         "message": message
#|     }
#|
#|
#| def construire_modele(nom, champs):
#|     """Assemble un modèle nommé à partir d'un dictionnaire de champs."""
#|     si type(nom) != type("") or nom == "":
#|         lever ErreurValeur("le nom du modèle doit être une chaîne non vide")
#|     si type(champs) != type({}) or longueur(champs) == 0:
#|         lever ErreurValeur("les champs du modèle doivent être un dictionnaire non vide")
#|     pour cle dans champs.cles():
#|         champ = champs[cle]
#|         si type(champ) != type({}) ou non ("genre" dans champ):
#|             lever ErreurValeur("le champ « " + chaine(cle) + " » n'est pas un descripteur valide")
#|     retourner {"nom": nom, "champs": champs.copier()}
#|
#|
#| def _copier_valeur(valeur):
#|     si type(valeur) == type([]):
#|         retourner valeur.copier()
#|     si type(valeur) == type({}):
#|         retourner valeur.copier()
#|     retourner valeur
#|
#|
#| def _texte_entier(valeur):
#|     si type(valeur) == type(""):
#|         propre = valeur.supprimer_espaces()
#|         si propre == "":
#|             retourner Rien
#|         debut = 0
#|         si propre[0] == "-" ou propre[0] == "+":
#|             debut = 1
#|         si debut >= longueur(propre):
#|             retourner Rien
#|         pour i dans intervalle(debut, longueur(propre)):
#|             code = ordinal(propre[i])
#|             si code < 48 ou code > 57:
#|                 retourner Rien
#|         retourner entier(propre)
#|     retourner Rien
#|
#|
#| def _texte_decimal(valeur):
#|     si type(valeur) == type(1) ou type(valeur) == type(1.0):
#|         retourner decimal(valeur)
#|     si type(valeur) == type(""):
#|         propre = valeur.supprimer_espaces()
#|         si propre == "":
#|             retourner Rien
#|         debut = 0
#|         si propre[0] == "-" ou propre[0] == "+":
#|             debut = 1
#|         point = -1
#|         avant = 0
#|         apres = 0
#|         pour i dans intervalle(debut, longueur(propre)):
#|             c = propre[i]
#|             code = ordinal(c)
#|             si c == ".":
#|                 si point >= 0:
#|                     retourner Rien
#|                 point = i
#|             sinonsi code >= 48 et code <= 57:
#|                 si point < 0:
#|                     avant += 1
#|                 sinon:
#|                     apres += 1
#|             sinon:
#|                 retourner Rien
#|         si point < 0:
#|             si avant == 0:
#|                 retourner Rien
#|             retourner decimal(entier(propre))
#|         si avant == 0 ou apres == 0:
#|             retourner Rien
#|         retourner decimal(propre)
#|     retourner Rien
#|
#|
#| def _forcer_booleen(valeur):
#|     si type(valeur) == type(Vrai):
#|         retourner valeur
#|     si type(valeur) == type(1):
#|         si valeur == 1:
#|             retourner Vrai
#|         si valeur == 0:
#|             retourner Faux
#|         retourner Rien
#|     si type(valeur) == type(""):
#|         propre = valeur.supprimer_espaces()
#|         si propre == "vrai" ou propre == "oui" ou propre == "1" ou propre == "true":
#|             retourner Vrai
#|         si propre == "faux" ou propre == "non" ou propre == "0" ou propre == "false":
#|             retourner Faux
#|     retourner Rien
#|
#|
#| def _ajouter_erreur(erreurs, champ, message):
#|     erreurs.ajouter({"champ": champ, "message": message})
#|
#|
#| def _valider_champ(champ, valeur, chemin, erreurs):
#|     genre = champ.obtenir("genre", "")
#|     si genre == "chaine":
#|         si type(valeur) != type(""):
#|             _ajouter_erreur(erreurs, chemin, "chaîne attendue")
#|             retourner Rien
#|         minimum = champ.obtenir("min_longueur", 0)
#|         maximum = champ.obtenir("max_longueur", Rien)
#|         si longueur(valeur) < minimum:
#|             _ajouter_erreur(erreurs, chemin, "longueur minimale " + chaine(minimum) + " non atteinte")
#|             retourner valeur
#|         si maximum != Rien et longueur(valeur) > maximum:
#|             _ajouter_erreur(erreurs, chemin, "longueur maximale " + chaine(maximum) + " dépassée")
#|         retourner valeur
#|     si genre == "entier":
#|         nombre = Rien
#|         si type(valeur) == type(1):
#|             nombre = valeur
#|         sinonsi champ.obtenir("forcer", Faux):
#|             nombre = _texte_entier(valeur)
#|         si nombre == Rien:
#|             _ajouter_erreur(erreurs, chemin, "nombre entier attendu")
#|             retourner Rien
#|         minimum = champ.obtenir("minimum", Rien)
#|         maximum = champ.obtenir("maximum", Rien)
#|         si minimum != Rien et nombre < minimum:
#|             _ajouter_erreur(erreurs, chemin, "valeur inférieure au minimum " + chaine(minimum))
#|             retourner nombre
#|         si maximum != Rien et nombre > maximum:
#|             _ajouter_erreur(erreurs, chemin, "valeur supérieure au maximum " + chaine(maximum))
#|         retourner nombre
#|     si genre == "decimal":
#|         nombre = Rien
#|         si type(valeur) == type(1) ou type(valeur) == type(1.0):
#|             nombre = decimal(valeur)
#|         sinonsi champ.obtenir("forcer", Faux):
#|             nombre = _texte_decimal(valeur)
#|         si nombre == Rien:
#|             _ajouter_erreur(erreurs, chemin, "nombre décimal attendu")
#|             retourner Rien
#|         minimum = champ.obtenir("minimum", Rien)
#|         maximum = champ.obtenir("maximum", Rien)
#|         si minimum != Rien et nombre < minimum:
#|             _ajouter_erreur(erreurs, chemin, "valeur inférieure au minimum " + chaine(minimum))
#|             retourner nombre
#|         si maximum != Rien et nombre > maximum:
#|             _ajouter_erreur(erreurs, chemin, "valeur supérieure au maximum " + chaine(maximum))
#|         retourner nombre
#|     si genre == "booleen":
#|         si type(valeur) == type(Vrai):
#|             retourner valeur
#|         si champ.obtenir("forcer", Faux):
#|             converti = _forcer_booleen(valeur)
#|             si converti != Rien:
#|                 retourner converti
#|         _ajouter_erreur(erreurs, chemin, "booléen attendu")
#|         retourner Rien
#|     si genre == "choix":
#|         choix = champ.obtenir("choix", [])
#|         si non (valeur dans choix):
#|             elements = []
#|             pour option dans choix:
#|                 elements.ajouter(chaine(option))
#|             _ajouter_erreur(erreurs, chemin, "valeur hors des choix proposés (" + ", ".joindre(elements) + ")")
#|         retourner valeur
#|     si genre == "liste":
#|         si type(valeur) != type([]):
#|             _ajouter_erreur(erreurs, chemin, "liste attendue")
#|             retourner Rien
#|         element = champ.obtenir("element", Rien)
#|         si element == Rien:
#|             retourner valeur.copier()
#|         resultat = []
#|         pour i dans intervalle(longueur(valeur)):
#|             resultat.ajouter(_valider_champ(element, valeur[i], chemin + "[" + chaine(i) + "]", erreurs))
#|         retourner resultat
#|     si genre == "dictionnaire":
#|         si type(valeur) != type({}):
#|             _ajouter_erreur(erreurs, chemin, "dictionnaire attendu")
#|             retourner Rien
#|         retourner valeur.copier()
#|     si genre == "personnalise":
#|         verificateur = champ.obtenir("verificateur", Rien)
#|         valide = Faux
#|         si verificateur != Rien:
#|             essayer:
#|                 valide = verificateur(valeur)
#|             sauf Erreur:
#|                 valide = Faux
#|         si valide != Vrai:
#|             _ajouter_erreur(erreurs, chemin, champ.obtenir("message", "valeur invalide"))
#|             retourner Rien
#|         retourner valeur
#|     lever ErreurValeur("genre de champ inconnu : « " + chaine(genre) + " »")
#|
#|
#| def valider(modele, donnees):
#|     """Valide un dictionnaire contre un modèle.
#|
#|     Renvoie {"valide", "donnees", "erreurs"} : donnees contient les valeurs
#|     converties, erreurs une liste de {"champ", "message"}.
#|     """
#|     si type(modele) != type({}) ou non ("champs" dans modele):
#|         lever ErreurType("modèle invalide : utilisez construire_modele")
#|     si type(donnees) != type({}):
#|         retourner {"valide": Faux, "donnees": {}, "erreurs": [{"champ": "", "message": "un dictionnaire est attendu"}]}
#|     champs = modele["champs"]
#|     resultat = {}
#|     erreurs = []
#|     pour nom dans champs.cles():
#|         champ = champs[nom]
#|         si nom dans donnees:
#|             avant = longueur(erreurs)
#|             converti = _valider_champ(champ, donnees[nom], nom, erreurs)
#|             si longueur(erreurs) == avant:
#|                 resultat[nom] = converti
#|         sinon:
#|             defaut = champ.obtenir("defaut", Rien)
#|             si defaut != Rien:
#|                 resultat[nom] = _copier_valeur(defaut)
#|             sinonsi champ.obtenir("obligatoire", Faux):
#|                 _ajouter_erreur(erreurs, nom, "champ obligatoire manquant")
#|     retourner {"valide": longueur(erreurs) == 0, "donnees": resultat, "erreurs": erreurs}
#|
#|
#| def valider_ou_lever(modele, donnees):
#|     """Comme valider, mais lève ErreurValeur si la validation échoue."""
#|     resultat = valider(modele, donnees)
#|     si non resultat["valide"]:
#|         messages = []
#|         pour erreur dans resultat["erreurs"]:
#|             si erreur["champ"] == "":
#|                 messages.ajouter(erreur["message"])
#|             sinon:
#|                 messages.ajouter(erreur["champ"] + " : " + erreur["message"])
#|         lever ErreurValeur("validation échouée : " + "; ".joindre(messages))
#|     retourner resultat["donnees"]
#|
#|
#| def formater_erreurs(resultat):
#|     """Met en forme les erreurs d'une validation, une par ligne."""
#|     si type(resultat) != type({}) ou non ("erreurs" dans resultat):
#|         lever ErreurType("resultat doit être le retour de valider")
#|     erreurs = resultat["erreurs"]
#|     si longueur(erreurs) == 0:
#|         retourner "aucune erreur"
#|     lignes = []
#|     pour erreur dans erreurs:
#|         si erreur["champ"] == "":
#|             lignes.ajouter("- " + erreur["message"])
#|         sinon:
#|             lignes.ajouter("- " + erreur["champ"] + " : " + erreur["message"])
#|     retourner "\n".joindre(lignes)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
