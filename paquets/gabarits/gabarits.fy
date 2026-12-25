#@@FRYFRI:PAQUET gabarits@@
# ==========================================================================
# FRYFRI — paquet « gabarits »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/gabarits/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer gabarits » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_gabarits():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "gabarits")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "gabarits.fy")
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

installer_gabarits()
afficher("Paquet « gabarits » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER gabarits.fy@@
#| """Paquet gabarits : moteur de modèles texte à la Jinja2, en Frython pur.
#|
#| Un modèle contient du texte, des variables {{ ... }}, des conditions
#| {% si ... %} ... {% sinonsi ... %} ... {% sinon %} ... {% finsi %} et des
#| boucles {% pour element dans liste %} ... {% finpour %}.
#| Aucun code n'est évalué dynamiquement : seuls des chemins de variables, des
#| littéraux et des filtres connus sont acceptés.
#|
#| Utilisation :
#|     importer gabarits
#|     afficher(gabarits.rendre("Bonjour {{ nom | majuscule }} !", {"nom": "Frython"}))
#| """
#|
#|
#| def _trouver_hors(texte, motif, debut=0):
#|     quote = Rien
#|     profondeur = 0
#|     taille = longueur(motif)
#|     i = debut
#|     tantque i <= longueur(texte) - taille:
#|         c = texte[i]
#|         si quote != Rien:
#|             si c == "\\":
#|                 i += 2
#|                 continuer
#|             si c == quote:
#|                 quote = Rien
#|         sinon:
#|             si c == '"' ou c == "'":
#|                 quote = c
#|             sinonsi c == "(":
#|                 profondeur += 1
#|             sinonsi c == ")":
#|                 si profondeur > 0:
#|                     profondeur -= 1
#|             sinonsi profondeur == 0 et texte[i:i + taille] == motif:
#|                 retourner i
#|         i += 1
#|     retourner -1
#|
#|
#| def _diviser_hors(texte, motif):
#|     parties = []
#|     debut = 0
#|     tantque Vrai:
#|         i = _trouver_hors(texte, motif, debut)
#|         si i < 0:
#|             parties.ajouter(texte[debut:])
#|             casser
#|         parties.ajouter(texte[debut:i])
#|         debut = i + longueur(motif)
#|     retourner parties
#|
#|
#| def _premier_mot(contenu):
#|     texte = contenu.remplacer("\t", " ").supprimer_espaces()
#|     i = texte.trouver(" ")
#|     si i < 0:
#|         retourner (texte, "")
#|     retourner (texte[:i], texte[i + 1:].supprimer_espaces())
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
#|         c = texte[i]
#|         si ordinal(c) < 48 ou ordinal(c) > 57:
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
#|         sinonsi ordinal(c) >= 48 et ordinal(c) <= 57:
#|             si point < 0:
#|                 avant += 1
#|             sinon:
#|                 apres += 1
#|         sinon:
#|             retourner Faux
#|     retourner point >= 0 et avant > 0 et apres > 0
#|
#|
#| def _decouper(modele):
#|     source = chaine(modele)
#|     jetons = []
#|     tampon = []
#|     i = 0
#|     n = longueur(source)
#|     tantque i < n:
#|         ouvre = source[i:i + 2]
#|         si ouvre == "{{" ou ouvre == "{%" ou ouvre == "{#":
#|             si longueur(tampon) > 0:
#|                 jetons.ajouter(("texte", "".joindre(tampon)))
#|                 tampon = []
#|             si ouvre == "{#":
#|                 fin = source.trouver("#}", i + 2)
#|                 si fin < 0:
#|                     lever ErreurValeur("commentaire non fermé dans le modèle")
#|                 i = fin + 2
#|                 continuer
#|             si ouvre == "{{":
#|                 ferme = "}}"
#|             sinon:
#|                 ferme = "%}"
#|             fin = source.trouver(ferme, i + 2)
#|             si fin < 0:
#|                 lever ErreurValeur("balise non fermée : « " + ouvre + " »")
#|             interieur = source[i + 2:fin].supprimer_espaces()
#|             si interieur == "":
#|                 lever ErreurValeur("balise vide dans le modèle")
#|             si ouvre == "{{":
#|                 jetons.ajouter(("variable", interieur))
#|             sinon:
#|                 jetons.ajouter(("bloc", interieur))
#|             i = fin + 2
#|         sinon:
#|             tampon.ajouter(source[i])
#|             i += 1
#|     si longueur(tampon) > 0:
#|         jetons.ajouter(("texte", "".joindre(tampon)))
#|     retourner jetons
#|
#|
#| def _apparier(jetons):
#|     appariement = {}
#|     pile = []
#|     pour index dans intervalle(longueur(jetons)):
#|         genre, contenu = jetons[index]
#|         si genre != "bloc":
#|             continuer
#|         mot, reste = _premier_mot(contenu)
#|         si mot == "si":
#|             pile.ajouter(("si", index))
#|         sinonsi mot == "pour":
#|             pile.ajouter(("pour", index))
#|         sinonsi mot == "sinonsi" ou mot == "sinon":
#|             si longueur(pile) == 0 ou pile[longueur(pile) - 1][0] != "si":
#|                 lever ErreurValeur("balise « " + mot + " » sans si correspondant")
#|         sinonsi mot == "finsi":
#|             si longueur(pile) == 0 ou pile[longueur(pile) - 1][0] != "si":
#|                 lever ErreurValeur("balise « finsi » sans si correspondant")
#|             ouverture = pile.extraire()
#|             appariement[ouverture[1]] = index
#|         sinonsi mot == "finpour":
#|             si longueur(pile) == 0 ou pile[longueur(pile) - 1][0] != "pour":
#|                 lever ErreurValeur("balise « finpour » sans pour correspondant")
#|             ouverture = pile.extraire()
#|             appariement[ouverture[1]] = index
#|         sinon:
#|             lever ErreurValeur("balise inconnue : « " + mot + " »")
#|     si longueur(pile) > 0:
#|         ouverture = pile[longueur(pile) - 1]
#|         lever ErreurValeur("balise « " + ouverture[0] + " » non fermée")
#|     retourner appariement
#|
#|
#| def _texte(valeur):
#|     si valeur == Rien:
#|         retourner ""
#|     si type(valeur) == type(Vrai):
#|         si valeur:
#|             retourner "Vrai"
#|         retourner "Faux"
#|     retourner chaine(valeur)
#|
#|
#| def _vrai(valeur):
#|     si valeur == Rien ou valeur == Faux:
#|         retourner Faux
#|     t = type(valeur)
#|     si t == type(1) ou t == type(1.0):
#|         retourner valeur != 0
#|     si t == type(""):
#|         retourner valeur != ""
#|     si t == type([]) ou t == type({}):
#|         retourner longueur(valeur) > 0
#|     retourner Vrai
#|
#|
#| def _valeur_expr(texte, contexte):
#|     t = texte.supprimer_espaces()
#|     si t == "":
#|         lever ErreurValeur("expression vide dans le modèle")
#|     si longueur(t) >= 2:
#|         premier = t[0]
#|         dernier = t[longueur(t) - 1]
#|         si (premier == '"' et dernier == '"') ou (premier == "'" et dernier == "'"):
#|             retourner t[1:longueur(t) - 1]
#|     si t == "Vrai" ou t == "True":
#|         retourner Vrai
#|     si t == "Faux" ou t == "False":
#|         retourner Faux
#|     si t == "Rien" ou t == "None":
#|         retourner Rien
#|     si _est_entier_texte(t):
#|         retourner entier(t)
#|     si _est_decimal_texte(t):
#|         retourner decimal(t)
#|     courant = contexte
#|     pour morceau dans t.diviser("."):
#|         si morceau == "":
#|             lever ErreurValeur("chemin de variable invalide : « " + t + " »")
#|         si type(courant) != type({}) ou non (morceau dans courant):
#|             lever ErreurValeur("variable inconnue : « " + t + " »")
#|         courant = courant[morceau]
#|     retourner courant
#|
#|
#| def _condition(texte, contexte):
#|     t = texte.supprimer_espaces()
#|     si t == "":
#|         lever ErreurValeur("condition vide dans le modèle")
#|     si t.commencer_par("non "):
#|         retourner non _condition(t[4:], contexte)
#|     i = _trouver_hors(t, " ou ")
#|     si i >= 0:
#|         retourner _condition(t[:i], contexte) ou _condition(t[i + 4:], contexte)
#|     i = _trouver_hors(t, " et ")
#|     si i >= 0:
#|         retourner _condition(t[:i], contexte) et _condition(t[i + 4:], contexte)
#|     pour operateur dans [" == ", " != ", " >= ", " <= ", " > ", " < "]:
#|         i = _trouver_hors(t, operateur)
#|         si i >= 0:
#|             gauche = _valeur_expr(t[:i], contexte)
#|             droite = _valeur_expr(t[i + longueur(operateur):], contexte)
#|             si operateur == " == ":
#|                 retourner gauche == droite
#|             si operateur == " != ":
#|                 retourner gauche != droite
#|             si operateur == " >= ":
#|                 retourner gauche >= droite
#|             si operateur == " <= ":
#|                 retourner gauche <= droite
#|             si operateur == " > ":
#|                 retourner gauche > droite
#|             retourner gauche < droite
#|     retourner _vrai(_valeur_expr(t, contexte))
#|
#|
#| def echapper_html(texte):
#|     """Échappe les caractères spéciaux HTML d'un texte."""
#|     t = _texte(texte)
#|     t = t.remplacer("&", "&amp;")
#|     t = t.remplacer("<", "&lt;")
#|     t = t.remplacer(">", "&gt;")
#|     t = t.remplacer('"', "&quot;")
#|     t = t.remplacer("'", "&#39;")
#|     retourner t
#|
#|
#| def _appliquer_filtre(valeur, expression, contexte):
#|     expr = expression.supprimer_espaces()
#|     si expr == "":
#|         lever ErreurValeur("filtre vide dans le modèle")
#|     nom = expr
#|     arguments = []
#|     ouvre = expr.trouver("(")
#|     si ouvre >= 0:
#|         si non expr.finir_par(")"):
#|             lever ErreurValeur("filtre invalide : « " + expr + " »")
#|         nom = expr[:ouvre].supprimer_espaces()
#|         interieur = expr[ouvre + 1:longueur(expr) - 1].supprimer_espaces()
#|         si interieur != "":
#|             pour morceau dans _diviser_hors(interieur, ","):
#|                 arguments.ajouter(_valeur_expr(morceau, contexte))
#|     si nom == "majuscule":
#|         retourner _texte(valeur).majuscule()
#|     si nom == "minuscule":
#|         retourner _texte(valeur).minuscule()
#|     si nom == "capitaliser":
#|         retourner _texte(valeur).capitaliser()
#|     si nom == "supprimer_espaces":
#|         retourner _texte(valeur).supprimer_espaces()
#|     si nom == "longueur":
#|         retourner longueur(valeur)
#|     si nom == "echapper":
#|         retourner echapper_html(valeur)
#|     si nom == "arrondi":
#|         decimales = 0
#|         si longueur(arguments) > 0:
#|             decimales = arguments[0]
#|         si type(valeur) != type(1) et type(valeur) != type(1.0):
#|             lever ErreurType("le filtre arrondi attend un nombre")
#|         retourner arrondir(valeur, decimales)
#|     si nom == "defaut":
#|         si valeur == Rien ou valeur == "":
#|             si longueur(arguments) > 0:
#|                 retourner arguments[0]
#|             retourner ""
#|         retourner valeur
#|     si nom == "joindre":
#|         separateur = ", "
#|         si longueur(arguments) > 0:
#|             separateur = _texte(arguments[0])
#|         si type(valeur) != type([]):
#|             lever ErreurType("le filtre joindre attend une liste")
#|         textes = []
#|         pour element dans valeur:
#|             textes.ajouter(_texte(element))
#|         retourner separateur.joindre(textes)
#|     si nom == "tronquer":
#|         si longueur(arguments) == 0:
#|             lever ErreurValeur("le filtre tronquer attend une longueur")
#|         taille = arguments[0]
#|         texte = _texte(valeur)
#|         si longueur(texte) <= taille:
#|             retourner texte
#|         retourner texte[:taille] + "…"
#|     si nom == "remplacer":
#|         si longueur(arguments) < 2:
#|             lever ErreurValeur("le filtre remplacer attend deux arguments")
#|         retourner _texte(valeur).remplacer(_texte(arguments[0]), _texte(arguments[1]))
#|     lever ErreurValeur("filtre inconnu : « " + nom + " »")
#|
#|
#| def _rendre_variable(contenu, contexte):
#|     parties = _diviser_hors(contenu, "|")
#|     valeur = _valeur_expr(parties[0], contexte)
#|     pour i dans intervalle(1, longueur(parties)):
#|         valeur = _appliquer_filtre(valeur, parties[i], contexte)
#|     retourner _texte(valeur)
#|
#|
#| def _sauter_bloc(jetons, index, arrets, appariement):
#|     i = index
#|     tantque i < longueur(jetons):
#|         genre, contenu = jetons[i]
#|         si genre == "bloc":
#|             mot, reste = _premier_mot(contenu)
#|             si mot == "si" ou mot == "pour":
#|                 i = appariement[i] + 1
#|                 continuer
#|             si mot dans arrets:
#|                 retourner (i, mot, reste)
#|         i += 1
#|     retourner (i, "", "")
#|
#|
#| def _rendre_bloc(jetons, index, contexte, arrets, appariement):
#|     morceaux = []
#|     i = index
#|     tantque i < longueur(jetons):
#|         genre, contenu = jetons[i]
#|         si genre == "texte":
#|             morceaux.ajouter(contenu)
#|             i += 1
#|             continuer
#|         si genre == "variable":
#|             morceaux.ajouter(_rendre_variable(contenu, contexte))
#|             i += 1
#|             continuer
#|         mot, reste = _premier_mot(contenu)
#|         si mot dans arrets:
#|             retourner ("".joindre(morceaux), i, mot, reste)
#|         si mot == "si":
#|             texte, i = _traiter_si(jetons, i, contexte, appariement)
#|             morceaux.ajouter(texte)
#|             continuer
#|         si mot == "pour":
#|             texte, i = _traiter_pour(jetons, i, contexte, appariement)
#|             morceaux.ajouter(texte)
#|             continuer
#|         lever ErreurValeur("balise inattendue : « " + mot + " »")
#|     retourner ("".joindre(morceaux), i, "", "")
#|
#|
#| def _traiter_si(jetons, index, contexte, appariement):
#|     mot, reste = _premier_mot(jetons[index][1])
#|     si reste == "":
#|         lever ErreurValeur("condition manquante après « si »")
#|     actif = _condition(reste, contexte)
#|     deja_pris = actif
#|     morceaux = []
#|     i = index + 1
#|     tantque Vrai:
#|         si actif:
#|             texte, i, mot_arret, reste_arret = _rendre_bloc(jetons, i, contexte, ["sinonsi", "sinon", "finsi"], appariement)
#|             morceaux.ajouter(texte)
#|         sinon:
#|             i, mot_arret, reste_arret = _sauter_bloc(jetons, i, ["sinonsi", "sinon", "finsi"], appariement)
#|         si mot_arret == "finsi":
#|             retourner ("".joindre(morceaux), i + 1)
#|         si mot_arret == "sinonsi":
#|             si non deja_pris:
#|                 si reste_arret == "":
#|                     lever ErreurValeur("condition manquante après « sinonsi »")
#|                 si _condition(reste_arret, contexte):
#|                     actif = Vrai
#|                     deja_pris = Vrai
#|                 sinon:
#|                     actif = Faux
#|             sinon:
#|                 actif = Faux
#|             i += 1
#|             continuer
#|         si mot_arret == "sinon":
#|             si non deja_pris:
#|                 actif = Vrai
#|                 deja_pris = Vrai
#|             sinon:
#|                 actif = Faux
#|             i += 1
#|             continuer
#|         lever ErreurValeur("balise « si » non fermée")
#|
#|
#| def _traiter_pour(jetons, index, contexte, appariement):
#|     mot, reste = _premier_mot(jetons[index][1])
#|     i = reste.trouver(" dans ")
#|     si i < 0:
#|         lever ErreurValeur("balise pour invalide : écrivez « pour element dans liste »")
#|     variable = reste[:i].supprimer_espaces()
#|     chemin = reste[i + 6:].supprimer_espaces()
#|     si variable == "" ou chemin == "":
#|         lever ErreurValeur("balise pour invalide : écrivez « pour element dans liste »")
#|     si non variable.est_identifiant():
#|         lever ErreurValeur("nom de variable invalide : « " + variable + " »")
#|     liste = _valeur_expr(chemin, contexte)
#|     si type(liste) != type([]):
#|         lever ErreurValeur("la boucle pour attend une liste : « " + chemin + " »")
#|     fin = appariement[index]
#|     si longueur(liste) == 0:
#|         retourner ("", fin + 1)
#|     morceaux = []
#|     total = longueur(liste)
#|     pour rang dans intervalle(total):
#|         element = liste[rang]
#|         nouveau = contexte.copier()
#|         nouveau[variable] = element
#|         nouveau["boucle"] = {
#|             "index": rang + 1,
#|             "rang": rang,
#|             "premier": rang == 0,
#|             "dernier": rang == total - 1,
#|             "longueur": total
#|         }
#|         texte, fin_bloc, mot_arret, reste_arret = _rendre_bloc(jetons, index + 1, nouveau, ["finpour"], appariement)
#|         morceaux.ajouter(texte)
#|     retourner ("".joindre(morceaux), fin + 1)
#|
#|
#| def valider(modele):
#|     """Vérifie la syntaxe d'un modèle (balises équilibrées et connues)."""
#|     jetons = _decouper(modele)
#|     _apparier(jetons)
#|     retourner Vrai
#|
#|
#| def rendre(modele, donnees=Rien):
#|     """Rend un modèle avec un dictionnaire de données."""
#|     si donnees == Rien:
#|         contexte = {}
#|     sinon:
#|         si type(donnees) != type({}):
#|             lever ErreurType("les données d'un modèle doivent être un dictionnaire")
#|         contexte = donnees
#|     jetons = _decouper(modele)
#|     appariement = _apparier(jetons)
#|     texte, index, mot, reste = _rendre_bloc(jetons, 0, contexte, [], appariement)
#|     retourner texte
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
