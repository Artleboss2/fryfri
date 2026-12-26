#@@FRYFRI:PAQUET texte_toml@@
# ==========================================================================
# FRYFRI — paquet « texte_toml »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/texte_toml/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer texte_toml » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_texte_toml():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "texte_toml")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "texte_toml.fy")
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

installer_texte_toml()
afficher("Paquet « texte_toml » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER texte_toml.fy@@
#| """Paquet texte_toml : lecture et écriture de texte TOML.
#|
#| Inspiré de tomllib et tomli (Python 3.11+). Le texte TOML est analysé sans
#| accès disque ni traitement dynamique, avec des erreurs qui donnent la ligne
#| et la colonne. Les dates et heures sont conservées comme chaînes.
#|
#| Utilisation :
#|     importer texte_toml
#|     config = texte_toml.analyser('titre = "Frython"')
#|     afficher(texte_toml.formater(config))
#| """
#|
#| importer math
#|
#| _HEX = "0123456789abcdef"
#|
#|
#| def _est_nu(x):
#|     retourner type(x) == type(0) ou type(x) == type(0.0)
#|
#|
#| def _caractere_hex(code):
#|     si code >= 48 et code <= 57:
#|         retourner code - 48
#|     si code >= 65 et code <= 70:
#|         retourner code - 55
#|     si code >= 97 et code <= 102:
#|         retourner code - 87
#|     retourner -1
#|
#|
#| class _Analyseur:
#|     def __init__(soi, texte):
#|         soi.texte = texte
#|         soi.i = 0
#|         soi.n = longueur(texte)
#|
#|     def _erreur(soi, message):
#|         avant = soi.texte[:soi.i]
#|         ligne = avant.compter("\n") + 1
#|         saut = avant.trouver_dernier("\n")
#|         colonne = soi.i - saut
#|         lever ErreurValeur("TOML invalide : " + message + " (ligne " + chaine(ligne) + ", colonne " + chaine(colonne) + ")")
#|
#|     def _blancs(soi):
#|         tantque soi.i < soi.n:
#|             c = soi.texte[soi.i]
#|             si c == " " ou c == "\t" ou c == "\r" ou c == "\n":
#|                 soi.i += 1
#|             sinonsi c == "#":
#|                 tantque soi.i < soi.n et soi.texte[soi.i] != "\n":
#|                     soi.i += 1
#|             sinon:
#|                 retourner
#|
#|     def _blancs_ligne(soi):
#|         tantque soi.i < soi.n et (soi.texte[soi.i] == " " ou soi.texte[soi.i] == "\t"):
#|             soi.i += 1
#|
#|     def _fin_ligne(soi):
#|         soi._blancs_ligne()
#|         si soi.i < soi.n et soi.texte[soi.i] == "#":
#|             tantque soi.i < soi.n et soi.texte[soi.i] != "\n":
#|                 soi.i += 1
#|         si soi.i < soi.n et soi.texte[soi.i] != "\n" et soi.texte[soi.i] != "\r":
#|             soi._erreur("texte inattendu après une valeur")
#|         si soi.i < soi.n:
#|             soi.i += 1
#|         si soi.i < soi.n et soi.texte[soi.i] == "\n":
#|             soi.i += 1
#|
#|     def _lire_echappement(soi):
#|         si soi.i >= soi.n:
#|             soi._erreur("échappement incomplet")
#|         c = soi.texte[soi.i]
#|         soi.i += 1
#|         si c == "b":
#|             retourner caractere(8)
#|         si c == "t":
#|             retourner caractere(9)
#|         si c == "n":
#|             retourner caractere(10)
#|         si c == "f":
#|             retourner caractere(12)
#|         si c == "r":
#|             retourner caractere(13)
#|         si c == '"':
#|             retourner '"'
#|         si c == "\\":
#|             retourner "\\"
#|         si c == "u" ou c == "U":
#|             taille = 4
#|             si c == "U":
#|                 taille = 8
#|             si soi.i + taille > soi.n:
#|                 soi._erreur("échappement Unicode incomplet")
#|             code = 0
#|             pour j dans intervalle(taille):
#|                 v = _caractere_hex(ordinal(soi.texte[soi.i + j]))
#|                 si v < 0:
#|                     soi._erreur("chiffre hexadécimal attendu")
#|                 code = code * 16 + v
#|             soi.i += taille
#|             retourner caractere(code)
#|         soi._erreur("échappement inconnu \\" + c)
#|
#|     def _lire_chaine(soi):
#|         quote = soi.texte[soi.i]
#|         triple = soi.i + 2 < soi.n et soi.texte[soi.i + 1] == quote et soi.texte[soi.i + 2] == quote
#|         if triple:
#|             soi.i += 3
#|             si soi.i < soi.n et soi.texte[soi.i] == "\r":
#|                 soi.i += 1
#|             si soi.i < soi.n et soi.texte[soi.i] == "\n":
#|                 soi.i += 1
#|             morceaux = []
#|             tantque soi.i < soi.n:
#|                 si soi.i + 2 < soi.n et soi.texte[soi.i] == quote et soi.texte[soi.i + 1] == quote et soi.texte[soi.i + 2] == quote:
#|                     soi.i += 3
#|                     retourner "".joindre(morceaux)
#|                 c = soi.texte[soi.i]
#|                 si quote == '"' et c == "\\":
#|                     soi.i += 1
#|                     si soi.i < soi.n et (soi.texte[soi.i] == "\n" ou soi.texte[soi.i] == "\r"):
#|                         tantque soi.i < soi.n et (soi.texte[soi.i] == " " ou soi.texte[soi.i] == "\t" ou soi.texte[soi.i] == "\r" or soi.texte[soi.i] == "\n"):
#|                             soi.i += 1
#|                     sinon:
#|                         morceaux.ajouter(soi._lire_echappement())
#|                 sinon:
#|                     morceaux.ajouter(c)
#|                     soi.i += 1
#|             soi._erreur("chaîne multiligne non fermée")
#|         soi.i += 1
#|         morceaux = []
#|         tantque soi.i < soi.n:
#|             c = soi.texte[soi.i]
#|             si c == quote:
#|                 soi.i += 1
#|                 retourner "".joindre(morceaux)
#|             si c == "\n" ou c == "\r":
#|                 soi._erreur("chaîne non fermée")
#|             si quote == '"' et c == "\\":
#|                 soi.i += 1
#|                 morceaux.ajouter(soi._lire_echappement())
#|             sinon:
#|                 morceaux.ajouter(c)
#|                 soi.i += 1
#|         soi._erreur("chaîne non fermée")
#|
#|     def _lire_cle(soi):
#|         soi._blancs_ligne()
#|         si soi.i >= soi.n:
#|             soi._erreur("clé attendue")
#|         c = soi.texte[soi.i]
#|         si c == '"' ou c == "'":
#|             retourner soi._lire_chaine()
#|         debut = soi.i
#|         tantque soi.i < soi.n:
#|             c = soi.texte[soi.i]
#|             code = ordinal(c)
#|             si (code >= 48 et code <= 57) ou (code >= 65 et code <= 90) or (code >= 97 et code <= 122) or c == "_" ou c == "-":
#|                 soi.i += 1
#|             sinon:
#|                 casser
#|         si soi.i == debut:
#|             soi._erreur("clé invalide")
#|         retourner soi.texte[debut:soi.i]
#|
#|     def _chemin_cle(soi):
#|         chemin = [soi._lire_cle()]
#|         tantque Vrai:
#|             soi._blancs_ligne()
#|             si soi.i < soi.n et soi.texte[soi.i] == ".":
#|                 soi.i += 1
#|                 chemin.ajouter(soi._lire_cle())
#|             sinon:
#|                 retourner chemin
#|
#|     def _valeur(soi):
#|         soi._blancs_ligne()
#|         si soi.i >= soi.n:
#|             soi._erreur("valeur attendue")
#|         c = soi.texte[soi.i]
#|         si c == '"' ou c == "'":
#|             retourner soi._lire_chaine()
#|         si c == "[":
#|             soi.i += 1
#|             resultat = []
#|             tantque Vrai:
#|                 soi._blancs()
#|                 si soi.i >= soi.n:
#|                     soi._erreur("tableau non fermé")
#|                 si soi.texte[soi.i] == "]":
#|                     soi.i += 1
#|                     retourner resultat
#|                 resultat.ajouter(soi._valeur())
#|                 soi._blancs()
#|                 si soi.i >= soi.n:
#|                     soi._erreur("tableau non fermé")
#|                 si soi.texte[soi.i] == ",":
#|                     soi.i += 1
#|                 sinonsi soi.texte[soi.i] == "]":
#|                     soi.i += 1
#|                     retourner resultat
#|                 sinon:
#|                     soi._erreur("virgule ou crochet fermant attendu")
#|         si c == "{":
#|             soi.i += 1
#|             table = {}
#|             tantque Vrai:
#|                 soi._blancs_ligne()
#|                 si soi.i >= soi.n:
#|                     soi._erreur("table inline non fermée")
#|                 si soi.texte[soi.i] == "}":
#|                     soi.i += 1
#|                     retourner table
#|                 chemin = soi._chemin_cle()
#|                 soi._blancs_ligne()
#|                 si soi.i >= soi.n ou soi.texte[soi.i] != "=":
#|                     soi._erreur("signe = attendu")
#|                 soi.i += 1
#|                 valeur = soi._valeur()
#|                 cible = table
#|                 pour j dans intervalle(longueur(chemin) - 1):
#|                     segment = chemin[j]
#|                     si non (segment dans cible):
#|                         cible[segment] = {}
#|                     si type(cible[segment]) != type({}):
#|                         soi._erreur("clé déjà utilisée comme valeur simple")
#|                     cible = cible[segment]
#|                 dernier = chemin[longueur(chemin) - 1]
#|                 si dernier dans cible:
#|                     soi._erreur("clé en double : " + dernier)
#|                 cible[dernier] = valeur
#|                 soi._blancs_ligne()
#|                 si soi.i >= soi.n:
#|                     soi._erreur("table inline non fermée")
#|                 si soi.texte[soi.i] == ",":
#|                     soi.i += 1
#|                 sinonsi soi.texte[soi.i] == "}":
#|                     soi.i += 1
#|                     retourner table
#|                 sinon:
#|                     soi._erreur("virgule ou accolade attendue")
#|         debut = soi.i
#|         tantque soi.i < soi.n:
#|             c = soi.texte[soi.i]
#|             si c == " " ou c == "\t" ou c == "\r" or c == "\n" or c == "#" or c == "," or c == "]" or c == "}":
#|                 casser
#|             soi.i += 1
#|         brut = soi.texte[debut:soi.i]
#|         si longueur(brut) == 0:
#|             soi._erreur("valeur attendue")
#|         si brut == "true":
#|             retourner Vrai
#|         si brut == "false":
#|             retourner Faux
#|         si brut == "inf" ou brut == "+inf":
#|             retourner math.inf
#|         si brut == "-inf":
#|             retourner -math.inf
#|         si brut == "nan" ou brut == "+nan" ou brut == "-nan":
#|             retourner math.nan
#|         propre = brut.remplacer("_", "")
#|         si propre.commencer_par("0x") ou propre.commencer_par("0o") or propre.commencer_par("0b"):
#|             base = 16
#|             debut_chiffres = 2
#|             si propre.commencer_par("0o"):
#|                 base = 8
#|             sinonsi propre.commencer_par("0b"):
#|                 base = 2
#|             chiffres = propre[debut_chiffres:]
#|             si longueur(chiffres) == 0:
#|                 soi._erreur("nombre invalide")
#|             valeur = 0
#|             pour c dans chiffres:
#|                 code = ordinal(c)
#|                 d = -1
#|                 si code >= 48 et code <= 57:
#|                     d = code - 48
#|                 sinonsi code >= 65 et code <= 70:
#|                     d = code - 55
#|                 sinonsi code >= 97 et code <= 102:
#|                     d = code - 87
#|                 si d < 0 ou d >= base:
#|                     soi._erreur("chiffre invalide dans " + brut)
#|                 valeur = valeur * base + d
#|             retourner valeur
#|         contient_point = "." dans propre
#|         contient_exp = "e" dans propre ou "E" dans propre
#|         si contient_point ou contient_exp:
#|             retourner decimal(propre)
#|         si "-" dans propre ou ":" dans propre:
#|             retourner brut
#|         retourner entier(propre)
#|
#|     def analyser(soi):
#|         racine = {}
#|         courante = racine
#|         tantque Vrai:
#|             soi._blancs()
#|             si soi.i >= soi.n:
#|                 retourner racine
#|             si soi.texte[soi.i] == "[":
#|                 tableau_table = soi.i + 1 < soi.n et soi.texte[soi.i + 1] == "["
#|                 si tableau_table:
#|                     soi.i += 2
#|                 sinon:
#|                     soi.i += 1
#|                 chemin = soi._chemin_cle()
#|                 soi._blancs_ligne()
#|                 si tableau_table:
#|                     si soi.i + 1 >= soi.n ou soi.texte[soi.i] != "]" ou soi.texte[soi.i + 1] != "]":
#|                         soi._erreur("]] attendu")
#|                     soi.i += 2
#|                 sinon:
#|                     si soi.i >= soi.n ou soi.texte[soi.i] != "]":
#|                         soi._erreur("] attendu")
#|                     soi.i += 1
#|                 soi._fin_ligne()
#|                 cible = racine
#|                 pour j dans intervalle(longueur(chemin) - 1):
#|                     segment = chemin[j]
#|                     si non (segment dans cible):
#|                         cible[segment] = {}
#|                     valeur = cible[segment]
#|                     si type(valeur) == type([]):
#|                         si longueur(valeur) == 0:
#|                             soi._erreur("tableau de tables vide")
#|                         cible = valeur[longueur(valeur) - 1]
#|                     sinonsi type(valeur) == type({}):
#|                         cible = valeur
#|                     sinon:
#|                         soi._erreur("conflit de table pour " + segment)
#|                 dernier = chemin[longueur(chemin) - 1]
#|                 si tableau_table:
#|                     si non (dernier dans cible):
#|                         cible[dernier] = []
#|                     si type(cible[dernier]) != type([]):
#|                         soi._erreur("conflit : " + dernier + " n'est pas un tableau")
#|                     nouvelle = {}
#|                     cible[dernier].ajouter(nouvelle)
#|                     courante = nouvelle
#|                 sinon:
#|                     si non (dernier dans cible):
#|                         cible[dernier] = {}
#|                     si type(cible[dernier]) != type({}):
#|                         soi._erreur("conflit : " + dernier + " n'est pas une table")
#|                     courante = cible[dernier]
#|             sinon:
#|                 chemin = soi._chemin_cle()
#|                 soi._blancs_ligne()
#|                 si soi.i >= soi.n ou soi.texte[soi.i] != "=":
#|                     soi._erreur("signe = attendu")
#|                 soi.i += 1
#|                 valeur = soi._valeur()
#|                 cible = courante
#|                 pour j dans intervalle(longueur(chemin) - 1):
#|                     segment = chemin[j]
#|                     si non (segment dans cible):
#|                         cible[segment] = {}
#|                     si type(cible[segment]) != type({}):
#|                         soi._erreur("conflit pour la clé " + segment)
#|                     cible = cible[segment]
#|                 dernier = chemin[longueur(chemin) - 1]
#|                 si dernier dans cible:
#|                     soi._erreur("clé en double : " + dernier)
#|                 cible[dernier] = valeur
#|                 soi._fin_ligne()
#|
#|
#| def analyser(texte):
#|     """Analyse un texte TOML et renvoie un dictionnaire imbriqué."""
#|     si type(texte) != type(""):
#|         lever ErreurType("analyser attend une chaîne TOML")
#|     retourner _Analyseur(texte).analyser()
#|
#|
#| def _chaine_toml(texte):
#|     morceaux = ['"']
#|     pour c dans texte:
#|         code = ordinal(c)
#|         si c == '"':
#|             morceaux.ajouter('\\"')
#|         sinonsi c == "\\":
#|             morceaux.ajouter("\\\\")
#|         sinonsi c == "\n":
#|             morceaux.ajouter("\\n")
#|         sinonsi c == "\r":
#|             morceaux.ajouter("\\r")
#|         sinonsi c == "\t":
#|             morceaux.ajouter("\\t")
#|         sinonsi code < 32:
#|             morceaux.ajouter("\\u00" + _HEX[code // 16] + _HEX[code % 16])
#|         sinon:
#|             morceaux.ajouter(c)
#|     morceaux.ajouter('"')
#|     retourner "".joindre(morceaux)
#|
#|
#| def _cle_toml(cle):
#|     propre = longueur(cle) > 0
#|     pour c dans cle:
#|         code = ordinal(c)
#|         si non ((code >= 48 et code <= 57) ou (code >= 65 et code <= 90) or (code >= 97 et code <= 122) or c == "_" ou c == "-"):
#|             propre = Faux
#|     si propre:
#|         retourner cle
#|     retourner _chaine_toml(cle)
#|
#|
#| def _valeur_toml(valeur):
#|     si valeur == Rien:
#|         lever ErreurValeur("TOML ne prend pas en charge Rien")
#|     si type(valeur) == type(Vrai):
#|         si valeur:
#|             retourner "true"
#|         retourner "false"
#|     si type(valeur) == type(0):
#|         retourner chaine(valeur)
#|     si type(valeur) == type(0.0):
#|         si valeur != valeur:
#|             retourner "nan"
#|         si valeur == math.inf:
#|             retourner "inf"
#|         si valeur == -math.inf:
#|             retourner "-inf"
#|         texte = chaine(valeur)
#|         si non ("." dans texte) et non ("e" dans texte) et non ("E" dans texte):
#|             texte = texte + ".0"
#|         retourner texte
#|     si type(valeur) == type(""):
#|         retourner _chaine_toml(valeur)
#|     si type(valeur) == type([]):
#|         morceaux = []
#|         pour element dans valeur:
#|             morceaux.ajouter(_valeur_toml(element))
#|         retourner "[" + ", ".joindre(morceaux) + "]"
#|     lever ErreurType("type non pris en charge par TOML : " + type(valeur))
#|
#|
#| def _est_tableau_tables(valeur):
#|     si type(valeur) != type([]) ou longueur(valeur) == 0:
#|         retourner Faux
#|     pour element dans valeur:
#|         si type(element) != type({}):
#|             retourner Faux
#|     retourner Vrai
#|
#|
#| def _ecrire_table(table, chemin, lignes, trier_cles, entete):
#|     cles = table.cles()
#|     si trier_cles:
#|         cles = trier(cles)
#|     scalaires = []
#|     sous_tables = []
#|     tableaux_tables = []
#|     pour cle dans cles:
#|         valeur = table[cle]
#|         si type(valeur) == type({}):
#|             sous_tables.ajouter(cle)
#|         sinonsi _est_tableau_tables(valeur):
#|             tableaux_tables.ajouter(cle)
#|         sinon:
#|             scalaires.ajouter(cle)
#|     si entete:
#|         if longueur(chemin) > 0:
#|             lignes.ajouter("")
#|         si longueur(scalaires) > 0 ou longueur(sous_tables) == 0 et longueur(tableaux_tables) == 0:
#|             nom = []
#|             pour segment dans chemin:
#|                 nom.ajouter(_cle_toml(segment))
#|             lignes.ajouter("[" + ".".joindre(nom) + "]")
#|     pour cle dans scalaires:
#|         lignes.ajouter(_cle_toml(cle) + " = " + _valeur_toml(table[cle]))
#|     pour cle dans sous_tables:
#|         nouveau = chemin + [cle]
#|         _ecrire_table(table[cle], nouveau, lignes, trier_cles, Vrai)
#|     pour cle dans tableaux_tables:
#|         nouveau = chemin + [cle]
#|         pour element dans table[cle]:
#|             nom = []
#|             pour segment dans nouveau:
#|                 nom.ajouter(_cle_toml(segment))
#|             lignes.ajouter("")
#|             lignes.ajouter("[[" + ".".joindre(nom) + "]]")
#|             _ecrire_table(element, nouveau, lignes, trier_cles, Faux)
#|
#|
#| def formater(donnees, trier_cles=Vrai):
#|     """Produit un texte TOML à partir d'un dictionnaire."""
#|     si type(donnees) != type({}):
#|         lever ErreurType("formater attend un dictionnaire")
#|     lignes = []
#|     _ecrire_table(donnees, [], lignes, trier_cles, Faux)
#|     si longueur(lignes) > 0 et lignes[0] == "":
#|         lignes = lignes[1:]
#|     retourner "\n".joindre(lignes) + "\n"
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
