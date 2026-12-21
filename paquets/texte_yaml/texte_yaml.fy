#@@FRYFRI:PAQUET texte_yaml@@
# ==========================================================================
# FRYFRI — paquet « texte_yaml »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/texte_yaml/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer texte_yaml » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_texte_yaml():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "texte_yaml")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "texte_yaml.fy")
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

installer_texte_yaml()
afficher("Paquet « texte_yaml » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER texte_yaml.fy@@
#| """Paquet texte_yaml : lire et écrire un sous-ensemble utile de YAML en Frython pur.
#|
#| Inspiré de PyYAML, sans aucune dépendance. Gère les objets et listes imbriqués
#| par indentation, les commentaires, les chaînes entre guillemets, les listes et
#| objets en ligne, les nombres, les booléens et null.
#|
#| Utilisation :
#|     importer texte_yaml
#|     configuration = texte_yaml.analyser("nom: Frython\nversion: 2\n")
#|     afficher(configuration["nom"])
#| """
#|
#|
#| def _est_chiffre(c):
#|     code = ordinal(c)
#|     retourner code >= 48 et code <= 57
#|
#|
#| def _hex4(code):
#|     chiffres = "0123456789abcdef"
#|     retourner (chiffres[(code // 4096) % 16]
#|             + chiffres[(code // 256) % 16]
#|             + chiffres[(code // 16) % 16]
#|             + chiffres[code % 16])
#|
#|
#| def _erreur(message, ligne=Rien):
#|     si ligne == Rien:
#|         lever ErreurValeur("YAML invalide : " + message)
#|     lever ErreurValeur("YAML invalide (ligne " + chaine(ligne) + ") : " + message)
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
#|             sinonsi c == "#" et (i == 0 ou ligne[i - 1] == " " ou ligne[i - 1] == "\t"):
#|                 retourner ligne[:i].supprimer_espaces_droite()
#|         i += 1
#|     retourner ligne.supprimer_espaces_droite()
#|
#|
#| def _preparer(texte):
#|     entrees = []
#|     lignes = texte.remplacer("\r", "").diviser("\n")
#|     pour numero dans intervalle(1, longueur(lignes) + 1):
#|         brute = lignes[numero - 1]
#|         nettoyee = _sans_commentaire(brute)
#|         si nettoyee.supprimer_espaces() == "":
#|             continuer
#|         i = 0
#|         tantque i < longueur(nettoyee) et nettoyee[i] == " ":
#|             i += 1
#|         si i < longueur(nettoyee) et nettoyee[i] == "\t":
#|             _erreur("tabulation interdite pour l'indentation", numero)
#|         entrees.ajouter({"indent": i, "texte": nettoyee[i:], "ligne": numero})
#|     retourner entrees
#|
#|
#| def _separe_cle(texte):
#|     profondeur = 0
#|     quote = Rien
#|     i = 0
#|     tantque i < longueur(texte):
#|         c = texte[i]
#|         si quote != Rien:
#|             si quote == '"' et c == "\\":
#|                 i += 2
#|                 continuer
#|             si c == quote:
#|                 quote = Rien
#|         sinon:
#|             si c == '"' ou c == "'":
#|                 quote = c
#|             sinonsi c == "[" ou c == "{":
#|                 profondeur += 1
#|             sinonsi c == "]" ou c == "}":
#|                 si profondeur > 0:
#|                     profondeur -= 1
#|             sinonsi c == ":" et profondeur == 0:
#|                 si i + 1 >= longueur(texte) ou texte[i + 1] == " ":
#|                     retourner (texte[:i].supprimer_espaces(), texte[i + 1:].supprimer_espaces())
#|         i += 1
#|     retourner Rien
#|
#|
#| def _est_entier(texte):
#|     si texte == "":
#|         retourner Faux
#|     debut = 0
#|     si texte[0] == "+" ou texte[0] == "-":
#|         debut = 1
#|     si debut >= longueur(texte):
#|         retourner Faux
#|     pour i dans intervalle(debut, longueur(texte)):
#|         si non _est_chiffre(texte[i]):
#|             retourner Faux
#|     retourner Vrai
#|
#|
#| def _est_decimal(texte):
#|     si texte == "":
#|         retourner Faux
#|     debut = 0
#|     si texte[0] == "+" ou texte[0] == "-":
#|         debut = 1
#|     point = -1
#|     chiffres_avant = 0
#|     chiffres_apres = 0
#|     pour i dans intervalle(debut, longueur(texte)):
#|         c = texte[i]
#|         si c == ".":
#|             si point >= 0:
#|                 retourner Faux
#|             point = i
#|         sinonsi _est_chiffre(c):
#|             si point < 0:
#|                 chiffres_avant += 1
#|             sinon:
#|                 chiffres_apres += 1
#|         sinon:
#|             retourner Faux
#|     retourner point >= 0 et chiffres_avant > 0 et chiffres_apres > 0
#|
#|
#| def _chaine_double(interieur):
#|     morceaux = []
#|     i = 0
#|     tantque i < longueur(interieur):
#|         c = interieur[i]
#|         si c == "\\" et i + 1 < longueur(interieur):
#|             i += 1
#|             echappe = interieur[i]
#|             si echappe == "n":
#|                 morceaux.ajouter("\n")
#|             sinonsi echappe == "r":
#|                 morceaux.ajouter("\r")
#|             sinonsi echappe == "t":
#|                 morceaux.ajouter("\t")
#|             sinonsi echappe == '"':
#|                 morceaux.ajouter('"')
#|             sinonsi echappe == "\\":
#|                 morceaux.ajouter("\\")
#|             sinonsi echappe == "/":
#|                 morceaux.ajouter("/")
#|             sinonsi echappe == "u" et i + 4 < longueur(interieur):
#|                 code = 0
#|                 valide = Vrai
#|                 pour j dans intervalle(1, 5):
#|                     h = interieur[i + j]
#|                     valeur = -1
#|                     code_h = ordinal(h)
#|                     si code_h >= 48 et code_h <= 57:
#|                         valeur = code_h - 48
#|                     sinonsi code_h >= 65 et code_h <= 70:
#|                         valeur = code_h - 55
#|                     sinonsi code_h >= 97 et code_h <= 102:
#|                         valeur = code_h - 87
#|                     si valeur < 0:
#|                         valide = Faux
#|                     code = code * 16 + maximum(valeur, 0)
#|                 si valide:
#|                     morceaux.ajouter(caractere(code))
#|                     i += 4
#|                 sinon:
#|                     morceaux.ajouter("u")
#|             sinon:
#|                 morceaux.ajouter(echappe)
#|         sinon:
#|             morceaux.ajouter(c)
#|         i += 1
#|     retourner "".joindre(morceaux)
#|
#|
#| def _decouper_elements(texte):
#|     elements = []
#|     courant = ""
#|     profondeur = 0
#|     quote = Rien
#|     i = 0
#|     tantque i < longueur(texte):
#|         c = texte[i]
#|         si quote != Rien:
#|             courant += c
#|             si quote == '"' et c == "\\" et i + 1 < longueur(texte):
#|                 i += 1
#|                 courant += texte[i]
#|             sinonsi c == quote:
#|                 quote = Rien
#|         sinon:
#|             si c == '"' ou c == "'":
#|                 quote = c
#|                 courant += c
#|             sinonsi c == "[" ou c == "{":
#|                 profondeur += 1
#|                 courant += c
#|             sinonsi c == "]" ou c == "}":
#|                 profondeur -= 1
#|                 courant += c
#|             sinonsi c == "," et profondeur == 0:
#|                 elements.ajouter(courant.supprimer_espaces())
#|                 courant = ""
#|             sinon:
#|                 courant += c
#|         i += 1
#|     si courant.supprimer_espaces() != "" ou longueur(elements) > 0:
#|         elements.ajouter(courant.supprimer_espaces())
#|     pour element dans elements:
#|         si element == "":
#|             _erreur("élément vide dans une collection en ligne")
#|     retourner elements
#|
#|
#| def _analyser_scalaire(texte):
#|     t = texte.supprimer_espaces()
#|     si t == "":
#|         retourner Rien
#|     si longueur(t) >= 2 et t[0] == '"' et t[-1] == '"':
#|         retourner _chaine_double(t[1:longueur(t) - 1])
#|     si longueur(t) >= 2 et t[0] == "'" et t[-1] == "'":
#|         retourner t[1:longueur(t) - 1].remplacer("''", "'")
#|     si t[0] == "[" et t[-1] == "]":
#|         interieur = t[1:longueur(t) - 1].supprimer_espaces()
#|         si interieur == "":
#|             retourner []
#|         resultat = []
#|         pour element dans _decouper_elements(interieur):
#|             resultat.ajouter(_analyser_scalaire(element))
#|         retourner resultat
#|     si t[0] == "{" et t[-1] == "}":
#|         interieur = t[1:longueur(t) - 1].supprimer_espaces()
#|         si interieur == "":
#|             retourner {}
#|         resultat = {}
#|         pour element dans _decouper_elements(interieur):
#|             paire = _separe_cle(element)
#|             si paire == Rien:
#|                 _erreur("deux-points attendu dans un objet en ligne")
#|             cle_brute, valeur_brute = paire
#|             si cle_brute == "" ou valeur_brute == "":
#|                 _erreur("entrée incomplète dans un objet en ligne")
#|             resultat[_analyser_cle(cle_brute)] = _analyser_scalaire(valeur_brute)
#|         retourner resultat
#|     si t == "null" ou t == "~":
#|         retourner Rien
#|     si t == "true" ou t == "vrai" ou t == "True":
#|         retourner Vrai
#|     si t == "false" ou t == "faux" ou t == "False":
#|         retourner Faux
#|     si _est_entier(t):
#|         retourner entier(t)
#|     si _est_decimal(t):
#|         retourner decimal(t)
#|     retourner t
#|
#|
#| def _analyser_cle(texte):
#|     t = texte.supprimer_espaces()
#|     si longueur(t) >= 2 et ((t[0] == '"' et t[-1] == '"') ou (t[0] == "'" et t[-1] == "'")):
#|         retourner chaine(_analyser_scalaire(t))
#|     retourner t
#|
#|
#| def _analyser_mapping(entrees, debut, fin, base):
#|     resultat = {}
#|     i = debut
#|     tantque i < fin:
#|         entree = entrees[i]
#|         si entree["indent"] < base:
#|             _erreur("indentation incohérente", entree["ligne"])
#|         si entree["indent"] > base:
#|             _erreur("indentation inattendue", entree["ligne"])
#|         texte = entree["texte"]
#|         si texte == "-" ou texte.commencer_par("- "):
#|             _erreur("liste inattendue dans un objet", entree["ligne"])
#|         paire = _separe_cle(texte)
#|         si paire == Rien:
#|             _erreur("deux-points attendu", entree["ligne"])
#|         cle_brute, valeur_brute = paire
#|         si cle_brute == "":
#|             _erreur("clé vide", entree["ligne"])
#|         cle = _analyser_cle(cle_brute)
#|         i += 1
#|         si valeur_brute != "":
#|             si i < fin et entrees[i]["indent"] > base:
#|                 _erreur("valeur en ligne suivie d'un bloc indenté", entrees[i]["ligne"])
#|             resultat[cle] = _analyser_scalaire(valeur_brute)
#|         sinon:
#|             si i < fin et entrees[i]["indent"] > base:
#|                 sous_debut = i
#|                 sous_indent = entrees[i]["indent"]
#|                 tantque i < fin et entrees[i]["indent"] > base:
#|                     i += 1
#|                 resultat[cle] = _analyser_bloc(entrees, sous_debut, i, sous_indent)
#|             sinon:
#|                 resultat[cle] = Rien
#|     retourner resultat
#|
#|
#| def _analyser_liste(entrees, debut, fin, base):
#|     resultat = []
#|     i = debut
#|     tantque i < fin:
#|         entree = entrees[i]
#|         si entree["indent"] < base:
#|             _erreur("indentation incohérente", entree["ligne"])
#|         si entree["indent"] > base:
#|             _erreur("indentation inattendue", entree["ligne"])
#|         texte = entree["texte"]
#|         si non (texte == "-" ou texte.commencer_par("- ")):
#|             _erreur("liste et objet mélangés au même niveau", entree["ligne"])
#|         reste = ""
#|         si longueur(texte) > 1:
#|             reste = texte[1:].supprimer_espaces()
#|         i += 1
#|         sous = []
#|         tantque i < fin et entrees[i]["indent"] > base:
#|             sous.ajouter(entrees[i])
#|             i += 1
#|         si reste == "":
#|             si longueur(sous) == 0:
#|                 resultat.ajouter(Rien)
#|             sinon:
#|                 resultat.ajouter(_analyser_bloc(sous, 0, longueur(sous), sous[0]["indent"]))
#|         sinonsi _separe_cle(reste) != Rien:
#|             indice = base + 2
#|             si longueur(sous) > 0:
#|                 indice = sous[0]["indent"]
#|             virtuel = [{"indent": indice, "texte": reste, "ligne": entree["ligne"]}]
#|             pour element dans sous:
#|                 virtuel.ajouter(element)
#|             resultat.ajouter(_analyser_bloc(virtuel, 0, longueur(virtuel), indice))
#|         sinonsi longueur(sous) > 0:
#|             _erreur("valeur simple suivie d'un bloc indenté", sous[0]["ligne"])
#|         sinon:
#|             resultat.ajouter(_analyser_scalaire(reste))
#|     retourner resultat
#|
#|
#| def _analyser_bloc(entrees, debut, fin, base):
#|     si debut >= fin:
#|         retourner Rien
#|     premier = entrees[debut]
#|     si premier["indent"] != base:
#|         _erreur("indentation inattendue", premier["ligne"])
#|     si premier["texte"] == "-" ou premier["texte"].commencer_par("- "):
#|         retourner _analyser_liste(entrees, debut, fin, base)
#|     si _separe_cle(premier["texte"]) == Rien:
#|         si fin - debut > 1:
#|             _erreur("texte superflu après une valeur simple", entrees[debut + 1]["ligne"])
#|         retourner _analyser_scalaire(premier["texte"])
#|     retourner _analyser_mapping(entrees, debut, fin, base)
#|
#|
#| def analyser(texte):
#|     """Analyse un document YAML simple et renvoie listes, dictionnaires et scalaires."""
#|     si type(texte) != type(""):
#|         lever ErreurType("analyser attend une chaîne de caractères")
#|     entrees = _preparer(texte)
#|     si longueur(entrees) == 0:
#|         retourner Rien
#|     si entrees[0]["indent"] != 0:
#|         _erreur("le document doit commencer sans indentation", entrees[0]["ligne"])
#|     retourner _analyser_bloc(entrees, 0, longueur(entrees), 0)
#|
#|
#| def _besoin_guillemets(texte):
#|     si texte == "" ou texte != texte.supprimer_espaces():
#|         retourner Vrai
#|     si texte == "null" ou texte == "~" ou texte == "true" ou texte == "false":
#|         retourner Vrai
#|     si texte == "vrai" ou texte == "faux" ou texte == "True" ou texte == "False":
#|         retourner Vrai
#|     si _est_entier(texte) ou _est_decimal(texte):
#|         retourner Vrai
#|     si texte[0] == "-" ou texte[0] == "?" ou texte[0] == ":":
#|         retourner Vrai
#|     pour c dans texte:
#|         si c dans ":#{}[],&*!|>'\"%@`\\\n\r\t":
#|             retourner Vrai
#|     retourner Faux
#|
#|
#| def _echapper(texte):
#|     morceaux = []
#|     pour c dans texte:
#|         si c == "\\":
#|             morceaux.ajouter("\\\\")
#|         sinonsi c == '"':
#|             morceaux.ajouter('\\"')
#|         sinonsi c == "\n":
#|             morceaux.ajouter("\\n")
#|         sinonsi c == "\r":
#|             morceaux.ajouter("\\r")
#|         sinonsi c == "\t":
#|             morceaux.ajouter("\\t")
#|         sinonsi ordinal(c) < 32:
#|             morceaux.ajouter("\\u" + _hex4(ordinal(c)))
#|         sinon:
#|             morceaux.ajouter(c)
#|     retourner "".joindre(morceaux)
#|
#|
#| def _scalaire_yaml(valeur):
#|     genre = type(valeur)
#|     si genre == type(Rien):
#|         retourner "null"
#|     si genre == type(Vrai):
#|         si valeur:
#|             retourner "true"
#|         retourner "false"
#|     si genre == type(0) ou genre == type(0.0):
#|         retourner chaine(valeur)
#|     si genre == type(""):
#|         si _besoin_guillemets(valeur):
#|             retourner '"' + _echapper(valeur) + '"'
#|         retourner valeur
#|     lever ErreurType("YAML : type non sérialisable « " + chaine(genre) + " »")
#|
#|
#| def _est_bloc(valeur):
#|     genre = type(valeur)
#|     retourner (genre == type({}) ou genre == type([])) et longueur(valeur) > 0
#|
#|
#| def _bloc_yaml(valeur, niveau, pas):
#|     marge = " " * niveau
#|     genre = type(valeur)
#|     si genre == type({}):
#|         si longueur(valeur) == 0:
#|             retourner [marge + "{}"]
#|         lignes = []
#|         pour cle dans valeur.cles():
#|             cle_texte = _scalaire_yaml(chaine(cle))
#|             element = valeur[cle]
#|             si _est_bloc(element):
#|                 lignes.ajouter(marge + cle_texte + ":")
#|                 pour ligne dans _bloc_yaml(element, niveau + pas, pas):
#|                     lignes.ajouter(ligne)
#|             sinon:
#|                 lignes.ajouter(marge + cle_texte + ": " + _scalaire_yaml(element))
#|         retourner lignes
#|     si genre == type([]):
#|         si longueur(valeur) == 0:
#|             retourner [marge + "[]"]
#|         lignes = []
#|         pour element dans valeur:
#|             si type(element) == type({}) et longueur(element) > 0:
#|                 sous = _bloc_yaml(element, niveau + pas, pas)
#|                 lignes.ajouter(marge + "- " + sous[0][niveau + pas:])
#|                 pour j dans intervalle(1, longueur(sous)):
#|                     lignes.ajouter(sous[j])
#|             sinonsi type(element) == type([]) et longueur(element) > 0:
#|                 lignes.ajouter(marge + "-")
#|                 pour ligne dans _bloc_yaml(element, niveau + pas, pas):
#|                     lignes.ajouter(ligne)
#|             sinon:
#|                 lignes.ajouter(marge + "- " + _scalaire_yaml(element))
#|         retourner lignes
#|     retourner [marge + _scalaire_yaml(valeur)]
#|
#|
#| def vers_yaml(valeur, indentation=2):
#|     """Produit un texte YAML lisible à partir de listes, dictionnaires et scalaires."""
#|     si type(indentation) != type(0) ou indentation < 1:
#|         lever ErreurValeur("l'indentation doit être un entier positif")
#|     retourner "\n".joindre(_bloc_yaml(valeur, 0, indentation)) + "\n"
#|
#|
#| def valider(texte):
#|     """Renvoie Vrai si le texte YAML est lisible par ce paquet, Faux sinon."""
#|     essayer:
#|         analyser(texte)
#|         retourner Vrai
#|     sauf ErreurValeur:
#|         retourner Faux
#|     sauf ErreurType:
#|         retourner Faux
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
