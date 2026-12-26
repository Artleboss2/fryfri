#@@FRYFRI:PAQUET formules@@
# ==========================================================================
# FRYFRI — paquet « formules »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/formules/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer formules » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_formules():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "formules")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "formules.fy")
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

installer_formules()
afficher("Paquet « formules » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER formules.fy@@
#| """Paquet formules : calcul sûr d'expressions mathématiques préparées.
#|
#| Inspiré de asteval, simpleeval et numexpr. Une formule est transformée en
#| notation polonaise inversée (RPN), avec pliage des constantes, puis calculée
#| par une pile, sans fonction dynamique ni accès aux espaces de noms. Préparer
#| une formule une fois permet de la calculer de nombreuses fois rapidement.
#|
#| Utilisation :
#|     importer formules
#|     f = formules.preparer("2 * pi * rayon")
#|     afficher(f.calculer({"rayon": 3}))
#| """
#|
#| importer math
#|
#| _CONSTANTES = {
#|     "pi": 3.141592653589793,
#|     "e": 2.718281828459045,
#|     "tau": 6.283185307179586,
#|     "Vrai": Vrai,
#|     "Faux": Faux,
#| }
#|
#| _FONCTIONS = {
#|     "sin": 1, "sinus": 1, "cos": 1, "cosinus": 1, "tan": 1, "tangente": 1,
#|     "sqrt": 1, "racine": 1, "racine_carree": 1,
#|     "abs": 1, "absolu": 1, "valeur_absolue": 1,
#|     "floor": 1, "plancher": 1, "ceil": 1, "plafond": 1,
#|     "log": 1, "ln": 1, "logarithme": 1, "log10": 1, "exp": 1, "exponentielle": 1,
#|     "round": 1, "arrondir": 1,
#|     "min": 2, "minimum": 2, "max": 2, "maximum": 2,
#|     "pow": 2, "puissance": 2, "hypot": 2,
#| }
#| _FONCTIONS_VARIADiques = {"min", "minimum", "max", "maximum"}
#|
#|
#| def _est_ident_debut(c):
#|     code = ordinal(c)
#|     retourner (code >= 65 et code <= 90) or (code >= 97 et code <= 122) or c == "_" or code >= 128
#|
#|
#| def _est_ident_suite(c):
#|     code = ordinal(c)
#|     retourner _est_ident_debut(c) or (code >= 48 et code <= 57)
#|
#|
#| def _est_chiffre(c):
#|     code = ordinal(c)
#|     retourner code >= 48 et code <= 57
#|
#|
#| def _decouper(texte):
#|     jetons = []
#|     i = 0
#|     n = longueur(texte)
#|     tantque i < n:
#|         c = texte[i]
#|         si c == " " ou c == "\t" ou c == "\n" or c == "\r":
#|             i += 1
#|             continuer
#|         si _est_chiffre(c) ou (c == "." et i + 1 < n et _est_chiffre(texte[i + 1])):
#|             debut = i
#|             vu_point = Faux
#|             tantque i < n:
#|                 c2 = texte[i]
#|                 si _est_chiffre(c2):
#|                     i += 1
#|                 sinonsi c2 == "." et non vu_point:
#|                     vu_point = Vrai
#|                     i += 1
#|                 sinon:
#|                     casser
#|             si i < n et (texte[i] == "e" ou texte[i] == "E"):
#|                 i += 1
#|                 si i < n et (texte[i] == "+" ou texte[i] == "-"):
#|                     i += 1
#|                 si i >= n ou non _est_chiffre(texte[i]):
#|                     lever ErreurValeur("exposant incomplet dans la formule (position " + chaine(debut) + ")")
#|                 tantque i < n et _est_chiffre(texte[i]):
#|                     i += 1
#|             brut = texte[debut:i]
#|             si vu_point ou "e" dans brut ou "E" dans brut:
#|                 jetons.ajouter(("nombre", decimal(brut)))
#|             sinon:
#|                 jetons.ajouter(("nombre", entier(brut)))
#|             continuer
#|         si _est_ident_debut(c):
#|             debut = i
#|             i += 1
#|             tantque i < n et _est_ident_suite(texte[i]):
#|                 i += 1
#|             mot = texte[debut:i]
#|             si mot == "et" ou mot == "and":
#|                 jetons.ajouter(("op", "et"))
#|             sinonsi mot == "ou" or mot == "or":
#|                 jetons.ajouter(("op", "ou"))
#|             sinonsi mot == "non" or mot == "not":
#|                 jetons.ajouter(("op", "non"))
#|             sinon:
#|                 jetons.ajouter(("nom", mot))
#|             continuer
#|         si c == "*" et i + 1 < n et texte[i + 1] == "*":
#|             jetons.ajouter(("op", "^"))
#|             i += 2
#|             continuer
#|         si c == "<" et i + 1 < n et texte[i + 1] == "=":
#|             jetons.ajouter(("op", "<="))
#|             i += 2
#|             continuer
#|         si c == ">" et i + 1 < n et texte[i + 1] == "=":
#|             jetons.ajouter(("op", ">="))
#|             i += 2
#|             continuer
#|         si c == "=" et i + 1 < n et texte[i + 1] == "=":
#|             jetons.ajouter(("op", "=="))
#|             i += 2
#|             continuer
#|         si c == "!" et i + 1 < n et texte[i + 1] == "=":
#|             jetons.ajouter(("op", "!="))
#|             i += 2
#|             continuer
#|         si c == "!":
#|             jetons.ajouter(("op", "non"))
#|             i += 1
#|             continuer
#|         si c dans "+-*/%^(),<>":
#|             si c == "(" or c == ")" or c == ",":
#|                 jetons.ajouter(("sep", c))
#|             sinon:
#|                 jetons.ajouter(("op", c))
#|             i += 1
#|             continuer
#|         lever ErreurValeur("caractère invalide dans la formule : « " + c + " » (position " + chaine(i) + ")")
#|     jetons.ajouter(("fin", ""))
#|     retourner jetons
#|
#|
#| def _appliquer_binaire(op, a, b):
#|     si op == "+":
#|         retourner a + b
#|     si op == "-":
#|         retourner a - b
#|     si op == "*":
#|         retourner a * b
#|     si op == "/":
#|         si b == 0:
#|             lever ErreurDivisionZero("division par zéro dans la formule")
#|         retourner a / b
#|     si op == "%":
#|         si b == 0:
#|             lever ErreurDivisionZero("modulo par zéro dans la formule")
#|         retourner a % b
#|     si op == "^":
#|         si type(b) == type(0) et b < 0:
#|             retourner (1.0 / a) ** b
#|         si type(a) == type(0) et type(b) == type(0) et b >= 0:
#|             retourner a ** b
#|         retourner a ** b
#|     si op == "<":
#|         retourner a < b
#|     si op == ">":
#|         retourner a > b
#|     si op == "<=":
#|         retourner a <= b
#|     si op == ">=":
#|         retourner a >= b
#|     si op == "==":
#|         retourner a == b
#|     si op == "!=":
#|         retourner a != b
#|     si op == "et":
#|         retourner booleen(a) et booleen(b)
#|     si op == "ou":
#|         retourner booleen(a) or booleen(b)
#|     lever ErreurValeur("opérateur inconnu : " + chaine(op))
#|
#|
#| def _appliquer_fonction(nom, arguments):
#|     si nom == "sin" ou nom == "sinus":
#|         retourner math.sin(arguments[0])
#|     si nom == "cos" ou nom == "cosinus":
#|         retourner math.cos(arguments[0])
#|     si nom == "tan" ou nom == "tangente":
#|         retourner math.tan(arguments[0])
#|     si nom == "sqrt" ou nom == "racine" or nom == "racine_carree":
#|         si arguments[0] < 0:
#|             lever ErreurValeur("racine carrée d'un nombre négatif")
#|         retourner math.sqrt(arguments[0])
#|     si nom == "abs" ou nom == "absolu" or nom == "valeur_absolue":
#|         retourner absolu(arguments[0])
#|     si nom == "floor" ou nom == "plancher":
#|         retourner math.plancher(arguments[0])
#|     si nom == "ceil" ou nom == "plafond":
#|         retourner math.plafond(arguments[0])
#|     si nom == "log" ou nom == "ln" ou nom == "logarithme":
#|         si arguments[0] <= 0:
#|             lever ErreurValeur("logarithme d'un nombre non positif")
#|         retourner math.log(arguments[0])
#|     si nom == "log10":
#|         si arguments[0] <= 0:
#|             lever ErreurValeur("logarithme d'un nombre non positif")
#|         retourner math.log10(arguments[0])
#|     si nom == "exp" ou nom == "exponentielle":
#|         retourner math.exp(arguments[0])
#|     si nom == "round" ou nom == "arrondir":
#|         retourner arrondir(arguments[0])
#|     si nom == "min" ou nom == "minimum":
#|         resultat = arguments[0]
#|         pour i dans intervalle(1, longueur(arguments)):
#|             si arguments[i] < resultat:
#|                 resultat = arguments[i]
#|         retourner resultat
#|     si nom == "max" ou nom == "maximum":
#|         resultat = arguments[0]
#|         pour i dans intervalle(1, longueur(arguments)):
#|             si arguments[i] > resultat:
#|                 resultat = arguments[i]
#|         retourner resultat
#|     si nom == "pow" ou nom == "puissance":
#|         retourner _appliquer_binaire("^", arguments[0], arguments[1])
#|     si nom == "hypot":
#|         retourner math.hypot(arguments[0], arguments[1])
#|     lever ErreurValeur("fonction inconnue : " + chaine(nom))
#|
#|
#| class Formule:
#|     """Formule préparée en RPN, réutilisable avec des variables différentes."""
#|
#|     def __init__(soi, texte, rpn, variables):
#|         soi.texte = texte
#|         soi.rpn = rpn
#|         soi.variables = variables
#|
#|     def calculer(soi, variables=Rien):
#|         valeurs = {}
#|         si variables != Rien:
#|             si type(variables) != type({}):
#|                 lever ErreurType("les variables doivent être fournies dans un dictionnaire")
#|             pour cle, valeur dans variables.elements():
#|                 valeurs[cle] = valeur
#|         pile = []
#|         pour instruction dans soi.rpn:
#|             genre = instruction[0]
#|             si genre == "const":
#|                 pile.ajouter(instruction[1])
#|             sinonsi genre == "var":
#|                 nom = instruction[1]
#|                 si non (nom dans valeurs):
#|                     lever ErreurNom("variable manquante dans la formule : « " + nom + " »")
#|                 pile.ajouter(valeurs[nom])
#|             sinonsi genre == "neg":
#|                 si longueur(pile) == 0:
#|                     lever ErreurValeur("formule invalide")
#|                 pile.ajouter(-pile.extraire())
#|             sinonsi genre == "non":
#|                 si longueur(pile) == 0:
#|                     lever ErreurValeur("formule invalide")
#|                 pile.ajouter(non pile.extraire())
#|             sinonsi genre == "op":
#|                 si longueur(pile) < 2:
#|                     lever ErreurValeur("formule invalide")
#|                 b = pile.extraire()
#|                 a = pile.extraire()
#|                 pile.ajouter(_appliquer_binaire(instruction[1], a, b))
#|             sinonsi genre == "fn":
#|                 nom = instruction[1]
#|                 arite = instruction[2]
#|                 si longueur(pile) < arite:
#|                     lever ErreurValeur("arguments insuffisants pour " + nom)
#|                 arguments = []
#|                 pour i dans intervalle(arite):
#|                     arguments.inserer(0, pile.extraire())
#|                 pile.ajouter(_appliquer_fonction(nom, arguments))
#|             sinon:
#|                 lever ErreurValeur("instruction inconnue dans la formule")
#|         si longueur(pile) != 1:
#|             lever ErreurValeur("formule invalide")
#|         retourner pile[0]
#|
#|     def __str__(soi):
#|         retourner "Formule(" + soi.texte + ")"
#|
#|
#| def _precedence(op):
#|     si op == "ou":
#|         retourner 1
#|     si op == "et":
#|         retourner 2
#|     si op == "<" ou op == ">" or op == "<=" or op == ">=" or op == "==" or op == "!=":
#|         retourner 3
#|     si op == "+" ou op == "-":
#|         retourner 4
#|     si op == "*" ou op == "/" or op == "%":
#|         retourner 5
#|     si op == "non" ou op == "neg":
#|         retourner 6
#|     si op == "^":
#|         retourner 7
#|     retourner -1
#|
#|
#| def _droite_associative(op):
#|     retourner op == "^" ou op == "neg" ou op == "non"
#|
#|
#| def preparer(texte):
#|     """Prépare une formule en objet Formule avec pliage des constantes."""
#|     si type(texte) != type(""):
#|         lever ErreurType("preparer attend une chaîne")
#|     jetons = _decouper(texte)
#|     sortie = []
#|     operateurs = []
#|     variables = []
#|     attend_operande = Vrai
#|     i = 0
#|     tantque jetons[i][0] != "fin":
#|         genre = jetons[i][0]
#|         valeur = jetons[i][1]
#|         si genre == "nombre":
#|             sortie.ajouter(("const", valeur))
#|             attend_operande = Faux
#|         sinonsi genre == "nom":
#|             si i + 1 < longueur(jetons) et jetons[i + 1][0] == "sep" et jetons[i + 1][1] == "(":
#|                 si non (valeur dans _FONCTIONS):
#|                     lever ErreurValeur("fonction inconnue : " + valeur)
#|                 operateurs.ajouter(["appel", valeur, 0])
#|                 i += 1
#|                 attend_operande = Vrai
#|             sinonsi valeur dans _CONSTANTES:
#|                 sortie.ajouter(("const", _CONSTANTES[valeur]))
#|                 attend_operande = Faux
#|             sinon:
#|                 si non (valeur dans variables):
#|                     variables.ajouter(valeur)
#|                 sortie.ajouter(("var", valeur))
#|                 attend_operande = Faux
#|         sinonsi genre == "op":
#|             op = valeur
#|             si attend_operande:
#|                 si op == "-":
#|                     op = "neg"
#|                 sinonsi op == "+":
#|                     i += 1
#|                     continuer
#|                 sinonsi op == "non":
#|                     op = "non"
#|                 sinon:
#|                     lever ErreurValeur("opérateur inattendu : " + op + " dans " + texte)
#|             tantque longueur(operateurs) > 0:
#|                 sommet = operateurs[longueur(operateurs) - 1]
#|                 si sommet[0] == "sep" ou sommet[0] == "appel":
#|                     casser
#|                 prec_sommet = _precedence(sommet[1])
#|                 prec_courante = _precedence(op)
#|                 si prec_sommet > prec_courante ou (prec_sommet == prec_courante et non _droite_associative(op)):
#|                     sortie.ajouter(operateurs.extraire())
#|                 sinon:
#|                     casser
#|             operateurs.ajouter(("op", op))
#|             attend_operande = Vrai
#|         sinonsi genre == "sep":
#|             si valeur == "(":
#|                 operateurs.ajouter(("sep", "("))
#|                 attend_operande = Vrai
#|             sinonsi valeur == ")":
#|                 tantque longueur(operateurs) > 0 et operateurs[longueur(operateurs) - 1][0] != "sep" et operateurs[longueur(operateurs) - 1][0] != "appel":
#|                     sortie.ajouter(operateurs.extraire())
#|                 si longueur(operateurs) == 0:
#|                     lever ErreurValeur("parenthèse fermante sans ouvrante")
#|                 sommet = operateurs.extraire()
#|                 si sommet[0] == "appel":
#|                     nom = sommet[1]
#|                     arite = sommet[2] + 1
#|                     si non (nom dans _FONCTIONS_VARIADiques):
#|                         attendue = _FONCTIONS[nom]
#|                         si arite != attendue:
#|                             lever ErreurValeur("la fonction " + nom + " attend " + chaine(attendue) + " argument(s), reçu " + chaine(arite))
#|                     sortie.ajouter(("fn", nom, arite))
#|                 attend_operande = Faux
#|             sinon:
#|                 tantque longueur(operateurs) > 0 et operateurs[longueur(operateurs) - 1][0] != "sep" et operateurs[longueur(operateurs) - 1][0] != "appel":
#|                     sortie.ajouter(operateurs.extraire())
#|                 si longueur(operateurs) == 0:
#|                     lever ErreurValeur("virgule hors d'un appel de fonction")
#|                 sommet = operateurs[longueur(operateurs) - 1]
#|                 si sommet[0] != "appel":
#|                     lever ErreurValeur("virgule hors d'un appel de fonction")
#|                 sommet[2] += 1
#|                 attend_operande = Vrai
#|         i += 1
#|     tantque longueur(operateurs) > 0:
#|         sommet = operateurs.extraire()
#|         si sommet[0] == "sep" ou sommet[0] == "appel":
#|             lever ErreurValeur("parenthèse ou appel non fermé")
#|         sortie.ajouter(sommet)
#|     rpn = _plier_constantes(sortie)
#|     retourner Formule(texte, rpn, variables)
#|
#|
#| def _plier_constantes(rpn):
#|     pile = []
#|     pour instruction dans rpn:
#|         genre = instruction[0]
#|         si genre == "const":
#|             pile.ajouter([Vrai, instruction[1]])
#|         sinonsi genre == "var":
#|             pile.ajouter([Faux, instruction])
#|         sinonsi genre == "neg" ou genre == "non":
#|             valeur = pile.extraire()
#|             si valeur[0]:
#|                 si genre == "neg":
#|                     pile.ajouter([Vrai, -valeur[1]])
#|                 sinon:
#|                     pile.ajouter([Vrai, non booleen(valeur[1])])
#|             sinon:
#|                 pile.ajouter([Faux, ("op", genre)])
#|         sinonsi genre == "op":
#|             operateur = instruction[1]
#|             si operateur == "neg" ou operateur == "non":
#|                 a = pile.extraire()
#|                 si a[0]:
#|                     si operateur == "neg":
#|                         pile.ajouter([Vrai, -a[1]])
#|                     sinon:
#|                         pile.ajouter([Vrai, non booleen(a[1])])
#|                 sinon:
#|                     pile.ajouter(a)
#|                     pile.ajouter([Faux, (operateur,)])
#|             sinon:
#|                 b = pile.extraire()
#|                 a = pile.extraire()
#|                 si a[0] et b[0]:
#|                     pile.ajouter([Vrai, _appliquer_binaire(operateur, a[1], b[1])])
#|                 sinon:
#|                     pile.ajouter(a)
#|                     pile.ajouter(b)
#|                     pile.ajouter([Faux, instruction])
#|         sinonsi genre == "fn":
#|             entree = []
#|             constant = Vrai
#|             pour j dans intervalle(instruction[2]):
#|                 element = pile.extraire()
#|                 entree.inserer(0, element)
#|                 si non element[0]:
#|                     constant = Faux
#|             si constant:
#|                 arguments = []
#|                 pour element dans entree:
#|                     arguments.ajouter(element[1])
#|                 pile.ajouter([Vrai, _appliquer_fonction(instruction[1], arguments)])
#|             sinon:
#|                 pour element dans entree:
#|                     pile.ajouter(element)
#|                 pile.ajouter([Faux, instruction])
#|         sinon:
#|             pile.ajouter([Faux, instruction])
#|     resultat = []
#|     pour element dans pile:
#|         si element[0]:
#|             resultat.ajouter(("const", element[1]))
#|         sinon:
#|             resultat.ajouter(element[1])
#|     retourner resultat
#|
#|
#| def calculer(texte, variables=Rien):
#|     """Prépare puis calcule une formule en une seule fois."""
#|     retourner preparer(texte).calculer(variables)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
