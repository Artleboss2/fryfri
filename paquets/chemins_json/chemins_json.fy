#@@FRYFRI:PAQUET chemins_json@@
# ==========================================================================
# FRYFRI — paquet « chemins_json »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/chemins_json/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer chemins_json » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_chemins_json():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "chemins_json")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "chemins_json.fy")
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

installer_chemins_json()
afficher("Paquet « chemins_json » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER chemins_json.fy@@
#| """Paquet chemins_json : interrogation de données JSON par chemin.
#|
#| Inspiré de jsonpath-ng. Les chemins commencent par `$` et acceptent les clés
#| (`.nom`, `['nom']`), les indices (`[0]`, `[-1]`), les tranches (`[1:4]`), les
#| jokers (`.*`, `[*]`), la descente récursive (`..nom`, `..*`) et les filtres
#| simples (`[?(@.age >= 18)]`).
#|
#| Utilisation :
#|     importer chemins_json
#|     donnees = {"users": [{"nom": "Ada", "age": 36}, {"nom": "Bob", "age": 12}]}
#|     afficher(chemins_json.interroger(donnees, "$.users[?(@.age >= 18)].nom"))
#| """
#|
#|
#| def _est_entier(valeur):
#|     retourner type(valeur) == type(0)
#|
#|
#| def _verifier_chemin(chemin):
#|     si type(chemin) != type(""):
#|         lever ErreurType("le chemin doit être une chaîne")
#|     si non chemin.commencer_par("$"):
#|         lever ErreurValeur("un chemin JSON doit commencer par $ (reçu " + chemin + ")")
#|
#|
#| def _lire_nom(chemin, i):
#|     debut = i
#|     n = longueur(chemin)
#|     tantque i < n:
#|         c = chemin[i]
#|         si c == "." ou c == "[":
#|             casser
#|         i += 1
#|     si i == debut:
#|         lever ErreurValeur("nom de clé attendu à la position " + chaine(debut))
#|     retourner (chemin[debut:i], i)
#|
#|
#| def analyser_chemin(chemin):
#|     """Découpe un chemin JSON en liste d'étapes."""
#|     _verifier_chemin(chemin)
#|     etapes = []
#|     i = 1
#|     n = longueur(chemin)
#|     tantque i < n:
#|         c = chemin[i]
#|         si c == ".":
#|             si i + 1 < n et chemin[i + 1] == ".":
#|                 i += 2
#|                 si i < n et chemin[i] == "*":
#|                     etapes.ajouter(["recursif", Rien])
#|                     i += 1
#|                 sinon:
#|                     nom, i = _lire_nom(chemin, i)
#|                     etapes.ajouter(["recursif", nom])
#|             sinon:
#|                 i += 1
#|                 si i < n et chemin[i] == "*":
#|                     etapes.ajouter(["joker"])
#|                     i += 1
#|                 sinon:
#|                     nom, i = _lire_nom(chemin, i)
#|                     etapes.ajouter(["cle", nom])
#|         sinonsi c == "[":
#|             i += 1
#|             si i >= n:
#|                 lever ErreurValeur("crochet non fermé")
#|             si chemin[i] == "*":
#|                 etapes.ajouter(["joker"])
#|                 i += 1
#|                 si i >= n ou chemin[i] != "]":
#|                     lever ErreurValeur("] attendu après *")
#|                 i += 1
#|             sinonsi chemin[i] == "'" ou chemin[i] == '"':
#|                 quote = chemin[i]
#|                 i += 1
#|                 debut = i
#|                 tantque i < n et chemin[i] != quote:
#|                     i += 1
#|                 si i >= n:
#|                     lever ErreurValeur("clé entre guillemets non fermée")
#|                 nom = chemin[debut:i]
#|                 i += 1
#|                 si i >= n ou chemin[i] != "]":
#|                     lever ErreurValeur("] attendu après la clé")
#|                 i += 1
#|                 etapes.ajouter(["cle", nom])
#|             sinonsi chemin[i] == "?":
#|                 i += 1
#|                 si i >= n ou chemin[i] != "(":
#|                     lever ErreurValeur("filtre : ( attendu après ?")
#|                 profondeur = 1
#|                 i += 1
#|                 debut = i
#|                 tantque i < n et profondeur > 0:
#|                     si chemin[i] == "(":
#|                         profondeur += 1
#|                     sinonsi chemin[i] == ")":
#|                         profondeur -= 1
#|                     si profondeur > 0:
#|                         i += 1
#|                 si profondeur != 0:
#|                     lever ErreurValeur("filtre non fermé")
#|                 expression = chemin[debut:i]
#|                 i += 1
#|                 si i >= n ou chemin[i] != "]":
#|                     lever ErreurValeur("] attendu après le filtre")
#|                 i += 1
#|                 etapes.ajouter(["filtre", analyser_filtre(expression)])
#|             sinon:
#|                 debut = i
#|                 deux_points = -1
#|                 tantque i < n et chemin[i] != "]":
#|                     si chemin[i] == ":":
#|                         deux_points = i
#|                     i += 1
#|                 si i >= n:
#|                     lever ErreurValeur("crochet non fermé")
#|                 interieur = chemin[debut:i]
#|                 i += 1
#|                 si ":" dans interieur:
#|                     morceaux = interieur.diviser(":")
#|                     si longueur(morceaux) > 3:
#|                         lever ErreurValeur("tranche invalide : " + interieur)
#|                     debut_t = Rien
#|                     fin_t = Rien
#|                     pas_t = Rien
#|                     si longueur(morceaux) > 0 et morceaux[0] != "":
#|                         debut_t = entier(morceaux[0])
#|                     si longueur(morceaux) > 1 et morceaux[1] != "":
#|                         fin_t = entier(morceaux[1])
#|                     si longueur(morceaux) > 2 et morceaux[2] != "":
#|                         pas_t = entier(morceaux[2])
#|                     etapes.ajouter(["tranche", debut_t, fin_t, pas_t])
#|                 sinon:
#|                     etapes.ajouter(["indice", entier(interieur)])
#|         sinon:
#|             lever ErreurValeur("caractère inattendu dans le chemin : " + c)
#|     retourner etapes
#|
#|
#| def analyser_filtre(expression):
#|     """Analyse un filtre simple : @.champ opérateur valeur."""
#|     texte = expression.supprimer_espaces()
#|     operateurs = [">=", "<=", "!=", "==", ">", "<", "="]
#|     choisi = Rien
#|     position = -1
#|     pour op dans operateurs:
#|         p = texte.trouver(op)
#|         si p >= 0:
#|             choisi = op
#|             position = p
#|             casser
#|     si choisi == Rien:
#|         si texte.commencer_par("@."):
#|             retourner {"champ": texte[2:], "op": "existe", "valeur": Rien}
#|         lever ErreurValeur("filtre invalide : " + expression)
#|     gauche = texte[:position].supprimer_espaces()
#|     droite = texte[position + longueur(choisi):].supprimer_espaces()
#|     si gauche.commencer_par("@."):
#|         champ = gauche[2:]
#|     sinon:
#|         champ = gauche
#|     si choisi == "=":
#|         choisi = "=="
#|     retourner {"champ": champ, "op": choisi, "valeur": _lire_litteral(droite)}
#|
#|
#| def _lire_litteral(texte):
#|     si longueur(texte) >= 2 et ((texte[0] == '"' et texte[-1] == '"') or (texte[0] == "'" et texte[-1] == "'")):
#|         retourner texte[1:longueur(texte) - 1]
#|     si texte == "true":
#|         retourner Vrai
#|     si texte == "false":
#|         retourner Faux
#|     si texte == "null":
#|         retourner Rien
#|     essayer:
#|         si "." dans texte or "e" dans texte or "E" dans texte:
#|             retourner decimal(texte)
#|         retourner entier(texte)
#|     sauf Erreur:
#|         retourner texte
#|
#|
#| def _comparer(valeur, filtre):
#|     champ = filtre["champ"]
#|     si non (type(valeur) == type({})) ou non (champ dans valeur):
#|         retourner Faux
#|     actuelle = valeur[champ]
#|     op = filtre["op"]
#|     si op == "existe":
#|         retourner Vrai
#|     cible = filtre["valeur"]
#|     si type(actuelle) != type(cible) et non ((type(actuelle) == type(0) or type(actuelle) == type(0.0)) et (type(cible) == type(0) or type(cible) == type(0.0))):
#|         retourner Faux
#|     si op == "==":
#|         retourner actuelle == cible
#|     si op == "!=":
#|         retourner actuelle != cible
#|     si op == ">":
#|         retourner actuelle > cible
#|     si op == "<":
#|         retourner actuelle < cible
#|     si op == ">=":
#|         retourner actuelle >= cible
#|     si op == "<=":
#|         retourner actuelle <= cible
#|     retourner Faux
#|
#|
#| def _collecter_recursif(valeur, nom, resultat):
#|     si type(valeur) == type({}):
#|         pour cle, element dans valeur.elements():
#|             si nom == Rien ou cle == nom:
#|                 resultat.ajouter(element)
#|             _collecter_recursif(element, nom, resultat)
#|     sinonsi type(valeur) == type([]):
#|         pour element dans valeur:
#|             _collecter_recursif(element, nom, resultat)
#|
#|
#| def _appliquer_etape(noeuds, etape):
#|     genre = etape[0]
#|     resultat = []
#|     si genre == "cle":
#|         nom = etape[1]
#|         pour noeud dans noeuds:
#|             si type(noeud) == type({}) et nom dans noeud:
#|                 resultat.ajouter(noeud[nom])
#|     sinonsi genre == "indice":
#|         indice = etape[1]
#|         pour noeud dans noeuds:
#|             si type(noeud) == type([]):
#|                 position = indice
#|                 si position < 0:
#|                     position += longueur(noeud)
#|                 si position >= 0 et position < longueur(noeud):
#|                     resultat.ajouter(noeud[position])
#|             sinonsi type(noeud) == type("") et indice >= 0 et indice < longueur(noeud):
#|                 resultat.ajouter(noeud[indice])
#|     sinonsi genre == "tranche":
#|         debut = etape[1]
#|         fin = etape[2]
#|         pas = etape[3]
#|         pour noeud dans noeuds:
#|             si type(noeud) == type([]) ou type(noeud) == type(""):
#|                 n = longueur(noeud)
#|                 d = 0 si debut == Rien sinon debut
#|                 f = n si fin == Rien sinon fin
#|                 p = 1 si pas == Rien sinon pas
#|                 si p == 0:
#|                     lever ErreurValeur("le pas d'une tranche ne peut pas être zéro")
#|                 si d < 0:
#|                     d += n
#|                 si f < 0:
#|                     f += n
#|                 si p > 0:
#|                     si d < 0:
#|                         d = 0
#|                     si f > n:
#|                         f = n
#|                     i = d
#|                     tantque i < f:
#|                         resultat.ajouter(noeud[i])
#|                         i += p
#|                 sinon:
#|                     si d >= n:
#|                         d = n - 1
#|                     si f < -1:
#|                         f = -1
#|                     i = d
#|                     tantque i > f:
#|                         resultat.ajouter(noeud[i])
#|                         i += p
#|     sinonsi genre == "joker":
#|         pour noeud dans noeuds:
#|             si type(noeud) == type({}):
#|                 pour valeur dans noeud.valeurs():
#|                     resultat.ajouter(valeur)
#|             sinonsi type(noeud) == type([]):
#|                 pour valeur dans noeud:
#|                     resultat.ajouter(valeur)
#|     sinonsi genre == "recursif":
#|         nom = etape[1]
#|         pour noeud dans noeuds:
#|             _collecter_recursif(noeud, nom, resultat)
#|     sinonsi genre == "filtre":
#|         pour noeud dans noeuds:
#|             si type(noeud) == type([]):
#|                 pour element dans noeud:
#|                     si _comparer(element, etape[1]):
#|                         resultat.ajouter(element)
#|             sinonsi type(noeud) == type({}):
#|                 si _comparer(noeud, etape[1]):
#|                     resultat.ajouter(noeud)
#|     sinon:
#|         lever ErreurValeur("étape de chemin inconnue")
#|     retourner resultat
#|
#|
#| def interroger(donnees, chemin):
#|     """Renvoie la liste des valeurs qui correspondent au chemin."""
#|     etapes = analyser_chemin(chemin)
#|     noeuds = [donnees]
#|     pour etape dans etapes:
#|         noeuds = _appliquer_etape(noeuds, etape)
#|     retourner noeuds
#|
#|
#| def premier(donnees, chemin, defaut=Rien):
#|     """Première valeur correspondant au chemin, ou defaut."""
#|     resultats = interroger(donnees, chemin)
#|     si longueur(resultats) == 0:
#|         retourner defaut
#|     retourner resultats[0]
#|
#|
#| def modifier(donnees, chemin, valeur):
#|     """Remplace toutes les valeurs qui correspondent au chemin ; renvoie le nombre de modifications."""
#|     etapes = analyser_chemin(chemin)
#|     si longueur(etapes) == 0:
#|         lever ErreurValeur("impossible de modifier la racine")
#|     parents = [donnees]
#|     pour i dans intervalle(longueur(etapes) - 1):
#|         parents = _appliquer_etape(parents, etapes[i])
#|     derniere = etapes[longueur(etapes) - 1]
#|     modifications = 0
#|     si derniere[0] == "cle":
#|         pour parent dans parents:
#|             si type(parent) == type({}) et derniere[1] dans parent:
#|                 parent[derniere[1]] = valeur
#|                 modifications += 1
#|     sinonsi derniere[0] == "indice":
#|         pour parent dans parents:
#|             si type(parent) == type([]):
#|                 position = derniere[1]
#|                 si position < 0:
#|                     position += longueur(parent)
#|                 si position >= 0 et position < longueur(parent):
#|                     parent[position] = valeur
#|                     modifications += 1
#|     sinon:
#|         # Un filtre, un joker ou une tranche ne désigne pas une valeur modifiable.
#|         modifications = 0
#|     retourner modifications
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
