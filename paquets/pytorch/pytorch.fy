#@@FRYFRI:PAQUET pytorch@@
# ==========================================================================
# FRYFRI — paquet « pytorch »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/pytorch/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer pytorch » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_pytorch():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "pytorch")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "pytorch.fy")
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

installer_pytorch()
afficher("Paquet « pytorch » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER pytorch.fy@@
#| """Paquet pytorch (non officiel) : tenseurs, gradients et réseaux de neurones.
#|
#| Réimplémentation pédagogique en Frython pur, écrite par Arthur Godart
#| (@Artleboss2), inspirée de PyTorch. Ce paquet est un projet NON OFFICIEL :
#| il n'est ni publié, ni approuvé par le projet PyTorch officiel, et il ne
#| provient pas de son dépôt. Aucune dépendance externe n'est utilisée.
#|
#| Un tenseur est une matrice de nombres (liste de lignes). Les opérations
#| ajouter, soustraire, multiplier, produit_matriciel, somme, moyenne, relu,
#| softmax, log_softmax et entropie_croisee construisent un graphe de calcul ;
#| retropropager() calcule les gradients des tenseurs qui ont requires_grad=Vrai.
#|
#| Utilisation :
#|     importer pytorch
#|     x = pytorch.Tenseur([[0.0, 0.0], [1.0, 1.0]])
#|     poids = pytorch.Tenseur([[0.5], [-0.5]], Vrai)
#|     sortie = pytorch.produit_matriciel(x, poids)
#|     perte = pytorch.moyenne(pytorch.relu(sortie))
#|     pytorch.retropropager(perte)
#| """
#|
#| de mathématiques importer exp, log
#|
#| _COMPTEUR = {"prochain": 0}
#|
#|
#| def _est_nombre(valeur):
#|     retourner type(valeur) == type(1) ou type(valeur) == type(1.0)
#|
#|
#| def _verifier_matrice(donnees, nom="donnees"):
#|     si type(donnees) != type([]) ou longueur(donnees) == 0:
#|         lever ErreurValeur(nom + " doit être une liste non vide de lignes")
#|     si type(donnees[0]) != type([]) ou longueur(donnees[0]) == 0:
#|         lever ErreurValeur(nom + " doit contenir des lignes non vides de nombres")
#|     colonnes = longueur(donnees[0])
#|     pour i dans intervalle(longueur(donnees)):
#|         ligne = donnees[i]
#|         si type(ligne) != type([]) ou longueur(ligne) != colonnes:
#|             lever ErreurValeur(nom + " : toutes les lignes doivent avoir la même longueur")
#|         pour j dans intervalle(colonnes):
#|             si non _est_nombre(ligne[j]):
#|                 lever ErreurType(nom + "[" + chaine(i) + "][" + chaine(j) + "] doit être un nombre")
#|     retourner (longueur(donnees), colonnes)
#|
#|
#| def _copier_matrice(m):
#|     retourner [ligne[:] pour ligne dans m]
#|
#|
#| def _zeros_matrice(lignes, colonnes):
#|     retourner [[0.0 pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)]
#|
#|
#| def _uns_matrice(lignes, colonnes):
#|     retourner [[1.0 pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)]
#|
#|
#| def _transposee_matrice(m):
#|     lignes = longueur(m)
#|     colonnes = longueur(m[0])
#|     resultat = _zeros_matrice(colonnes, lignes)
#|     pour i dans intervalle(lignes):
#|         pour j dans intervalle(colonnes):
#|             resultat[j][i] = m[i][j]
#|     retourner resultat
#|
#|
#| def _matmul(a, b):
#|     la = longueur(a)
#|     ca = longueur(a[0])
#|     lb = longueur(b)
#|     cb = longueur(b[0])
#|     si ca != lb:
#|         lever ErreurValeur("produit matriciel impossible : " + chaine(ca) + " colonnes contre " + chaine(lb) + " lignes")
#|     resultat = _zeros_matrice(la, cb)
#|     pour i dans intervalle(la):
#|         pour j dans intervalle(cb):
#|             total = 0.0
#|             pour k dans intervalle(ca):
#|                 total += a[i][k] * b[k][j]
#|             resultat[i][j] = total
#|     retourner resultat
#|
#|
#| def _diffuser_forme(forme_a, forme_b):
#|     la, ca = forme_a
#|     lb, cb = forme_b
#|     si (la != lb et la != 1 et lb != 1) ou (ca != cb et ca != 1 et cb != 1):
#|         lever ErreurValeur(
#|             "formes incompatibles : (" + chaine(la) + ", " + chaine(ca) + ") et ("
#|             + chaine(lb) + ", " + chaine(cb) + ")"
#|         )
#|     lignes = la si la >= lb sinon lb
#|     colonnes = ca si ca >= cb sinon cb
#|     retourner (lignes, colonnes)
#|
#|
#| def _diffuser_matrice(m, lignes, colonnes):
#|     lm = longueur(m)
#|     cm = longueur(m[0])
#|     resultat = _zeros_matrice(lignes, colonnes)
#|     pour i dans intervalle(lignes):
#|         pour j dans intervalle(colonnes):
#|             resultat[i][j] = m[i si lm > 1 sinon 0][j si cm > 1 sinon 0]
#|     retourner resultat
#|
#|
#| def _reduire_grad(g, cible):
#|     lg = longueur(g)
#|     cg = longueur(g[0])
#|     lc = cible[0]
#|     cc = cible[1]
#|     si lc == lg et cc == cg:
#|         retourner _copier_matrice(g)
#|     resultat = _zeros_matrice(lc, cc)
#|     pour i dans intervalle(lg):
#|         pour j dans intervalle(cg):
#|             resultat[i si lc > 1 sinon 0][j si cc > 1 sinon 0] += g[i][j]
#|     retourner resultat
#|
#|
#| def _est_tenseur(valeur):
#|     retourner type(valeur) == type({}) et valeur.obtenir("_tenseur", Faux) == Vrai
#|
#|
#| def _comme_tenseur(valeur):
#|     si _est_tenseur(valeur):
#|         retourner valeur
#|     si _est_nombre(valeur):
#|         retourner Tenseur([[valeur]], Faux)
#|     lever ErreurType("un tenseur ou un nombre est attendu")
#|
#|
#| def Tenseur(donnees, requires_grad=Faux):
#|     """Crée un tenseur (matrice de nombres) avec suivi optionnel du gradient."""
#|     forme = _verifier_matrice(donnees)
#|     _COMPTEUR["prochain"] = _COMPTEUR["prochain"] + 1
#|     retourner {
#|         "_tenseur": Vrai,
#|         "donnees": _copier_matrice(donnees),
#|         "requires_grad": requires_grad,
#|         "grad": Rien,
#|         "_id": _COMPTEUR["prochain"],
#|         "_op": "",
#|         "_parents": [],
#|         "_cache": {},
#|         "_forme": forme,
#|     }
#|
#|
#| def tenseur(donnees, requires_grad=Faux):
#|     """Alias de Tenseur(donnees, requires_grad)."""
#|     retourner Tenseur(donnees, requires_grad)
#|
#|
#| def zeros(lignes, colonnes, requires_grad=Faux):
#|     """Tenseur rempli de zéros."""
#|     si type(lignes) != type(1) ou type(colonnes) != type(1) ou lignes < 1 ou colonnes < 1:
#|         lever ErreurValeur("les dimensions doivent être des entiers strictement positifs")
#|     retourner Tenseur(_zeros_matrice(lignes, colonnes), requires_grad)
#|
#|
#| def uns(lignes, colonnes, requires_grad=Faux):
#|     """Tenseur rempli de uns."""
#|     si type(lignes) != type(1) ou type(colonnes) != type(1) ou lignes < 1 ou colonnes < 1:
#|         lever ErreurValeur("les dimensions doivent être des entiers strictement positifs")
#|     retourner Tenseur(_uns_matrice(lignes, colonnes), requires_grad)
#|
#|
#| def _graine_etat(graine):
#|     si type(graine) != type(1):
#|         lever ErreurType("graine doit être un entier")
#|     etat = (graine * 1103515245 + 12345) % 2147483648
#|     si etat < 0:
#|         etat = -etat
#|     retourner etat
#|
#|
#| def _pas_aleatoire(etat):
#|     retourner (etat * 1103515245 + 12345) % 2147483648
#|
#|
#| def aleatoire(lignes, colonnes, graine=42, echelle=1.0, requires_grad=Faux):
#|     """Tenseur de valeurs pseudo-aléatoires reproductibles entre -echelle et echelle."""
#|     si type(lignes) != type(1) ou type(colonnes) != type(1) ou lignes < 1 ou colonnes < 1:
#|         lever ErreurValeur("les dimensions doivent être des entiers strictement positifs")
#|     si non _est_nombre(echelle) ou echelle < 0:
#|         lever ErreurValeur("echelle doit être un nombre positif ou nul")
#|     etat = _graine_etat(graine)
#|     resultat = _zeros_matrice(lignes, colonnes)
#|     pour i dans intervalle(lignes):
#|         pour j dans intervalle(colonnes):
#|             etat = _pas_aleatoire(etat)
#|             resultat[i][j] = ((etat / 2147483648.0) * 2.0 - 1.0) * echelle
#|     retourner Tenseur(resultat, requires_grad)
#|
#|
#| def _creer(donnees, op, parents, cache, requires_grad):
#|     _COMPTEUR["prochain"] = _COMPTEUR["prochain"] + 1
#|     retourner {
#|         "_tenseur": Vrai,
#|         "donnees": donnees,
#|         "requires_grad": requires_grad,
#|         "grad": Rien,
#|         "_id": _COMPTEUR["prochain"],
#|         "_op": op,
#|         "_parents": parents,
#|         "_cache": cache,
#|         "_forme": (longueur(donnees), longueur(donnees[0])),
#|     }
#|
#|
#| def forme(tenseur):
#|     """Renvoie le couple (nombre de lignes, nombre de colonnes)."""
#|     si non _est_tenseur(tenseur):
#|         lever ErreurType("forme attend un tenseur")
#|     retourner tenseur["_forme"]
#|
#|
#| def vers_liste(tenseur):
#|     """Renvoie une copie de la matrice de nombres du tenseur."""
#|     si non _est_tenseur(tenseur):
#|         lever ErreurType("vers_liste attend un tenseur")
#|     retourner _copier_matrice(tenseur["donnees"])
#|
#|
#| def effacer_grad(tenseur):
#|     """Remet à Rien le gradient accumulé d'un tenseur."""
#|     si non _est_tenseur(tenseur):
#|         lever ErreurType("effacer_grad attend un tenseur")
#|     tenseur["grad"] = Rien
#|
#|
#| def detacher(tenseur):
#|     """Renvoie une copie du tenseur sans suivi de gradient."""
#|     si non _est_tenseur(tenseur):
#|         lever ErreurType("detacher attend un tenseur")
#|     retourner Tenseur(tenseur["donnees"], Faux)
#|
#|
#| def _binaire(a, b, operation):
#|     ta = _comme_tenseur(a)
#|     tb = _comme_tenseur(b)
#|     fa = ta["_forme"]
#|     fb = tb["_forme"]
#|     lignes, colonnes = _diffuser_forme(fa, fb)
#|     da = _diffuser_matrice(ta["donnees"], lignes, colonnes)
#|     db = _diffuser_matrice(tb["donnees"], lignes, colonnes)
#|     resultat = _zeros_matrice(lignes, colonnes)
#|     pour i dans intervalle(lignes):
#|         pour j dans intervalle(colonnes):
#|             si operation == "ajouter":
#|                 resultat[i][j] = da[i][j] + db[i][j]
#|             sinonsi operation == "soustraire":
#|                 resultat[i][j] = da[i][j] - db[i][j]
#|             sinon:
#|                 resultat[i][j] = da[i][j] * db[i][j]
#|     requires = ta["requires_grad"] ou tb["requires_grad"]
#|     cache = {
#|         "forme_a": fa,
#|         "forme_b": fb,
#|         "a": _copier_matrice(ta["donnees"]),
#|         "b": _copier_matrice(tb["donnees"]),
#|     }
#|     retourner _creer(resultat, operation, [ta, tb], cache, requires)
#|
#|
#| def ajouter(a, b):
#|     """Addition de deux tenseurs (diffusion gérée) ou d'un tenseur et d'un nombre."""
#|     retourner _binaire(a, b, "ajouter")
#|
#|
#| def soustraire(a, b):
#|     """Soustraction de deux tenseurs (diffusion gérée) ou d'un nombre."""
#|     retourner _binaire(a, b, "soustraire")
#|
#|
#| def multiplier(a, b):
#|     """Multiplication élément par élément (diffusion gérée) ou par un nombre."""
#|     retourner _binaire(a, b, "multiplier")
#|
#|
#| def produit_matriciel(a, b):
#|     """Produit de deux tenseurs au sens des matrices."""
#|     ta = _comme_tenseur(a)
#|     tb = _comme_tenseur(b)
#|     si ta["_forme"][1] != tb["_forme"][0]:
#|         lever ErreurValeur(
#|             "produit matriciel impossible : " + chaine(ta["_forme"][1]) + " colonnes contre "
#|             + chaine(tb["_forme"][0]) + " lignes"
#|         )
#|     resultat = _matmul(ta["donnees"], tb["donnees"])
#|     cache = {"a": _copier_matrice(ta["donnees"]), "b": _copier_matrice(tb["donnees"])}
#|     retourner _creer(resultat, "produit_matriciel", [ta, tb], cache, ta["requires_grad"] ou tb["requires_grad"])
#|
#|
#| def transposee(a):
#|     """Transposée d'un tenseur."""
#|     ta = _comme_tenseur(a)
#|     resultat = _transposee_matrice(ta["donnees"])
#|     retourner _creer(resultat, "transposee", [ta], {}, ta["requires_grad"])
#|
#|
#| def somme(a):
#|     """Somme de tous les éléments, sous forme de tenseur 1 × 1."""
#|     ta = _comme_tenseur(a)
#|     total = 0.0
#|     pour ligne dans ta["donnees"]:
#|         pour valeur dans ligne:
#|             total += valeur
#|     retourner _creer([[total]], "somme", [ta], {}, ta["requires_grad"])
#|
#|
#| def moyenne(a):
#|     """Moyenne de tous les éléments, sous forme de tenseur 1 × 1."""
#|     ta = _comme_tenseur(a)
#|     total = 0.0
#|     elements = 0
#|     pour ligne dans ta["donnees"]:
#|         pour valeur dans ligne:
#|             total += valeur
#|             elements += 1
#|     retourner _creer([[total / elements]], "moyenne", [ta], {}, ta["requires_grad"])
#|
#|
#| def relu(a):
#|     """Active les valeurs positives et met les autres à zéro."""
#|     ta = _comme_tenseur(a)
#|     lignes, colonnes = ta["_forme"]
#|     resultat = _zeros_matrice(lignes, colonnes)
#|     masque = _zeros_matrice(lignes, colonnes)
#|     pour i dans intervalle(lignes):
#|         pour j dans intervalle(colonnes):
#|             si ta["donnees"][i][j] > 0:
#|                 resultat[i][j] = ta["donnees"][i][j]
#|                 masque[i][j] = 1.0
#|     retourner _creer(resultat, "relu", [ta], {"masque": masque}, ta["requires_grad"])
#|
#|
#| def _softmax_lignes(donnees):
#|     lignes = longueur(donnees)
#|     colonnes = longueur(donnees[0])
#|     resultat = _zeros_matrice(lignes, colonnes)
#|     pour i dans intervalle(lignes):
#|         plus_grand = donnees[i][0]
#|         pour j dans intervalle(1, colonnes):
#|             si donnees[i][j] > plus_grand:
#|                 plus_grand = donnees[i][j]
#|         total = 0.0
#|         pour j dans intervalle(colonnes):
#|             valeur = exp(donnees[i][j] - plus_grand)
#|             resultat[i][j] = valeur
#|             total += valeur
#|         pour j dans intervalle(colonnes):
#|             resultat[i][j] = resultat[i][j] / total
#|     retourner resultat
#|
#|
#| def softmax(a):
#|     """Applique softmax sur chaque ligne d'un tenseur."""
#|     ta = _comme_tenseur(a)
#|     probabilites = _softmax_lignes(ta["donnees"])
#|     retourner _creer(probabilites, "softmax", [ta], {"sortie": _copier_matrice(probabilites)}, ta["requires_grad"])
#|
#|
#| def log_softmax(a):
#|     """Logarithme de softmax, stable numériquement, sur chaque ligne."""
#|     ta = _comme_tenseur(a)
#|     lignes, colonnes = ta["_forme"]
#|     resultat = _zeros_matrice(lignes, colonnes)
#|     for i dans intervalle(lignes):
#|         plus_grand = ta["donnees"][i][0]
#|         pour j dans intervalle(1, colonnes):
#|             si ta["donnees"][i][j] > plus_grand:
#|                 plus_grand = ta["donnees"][i][j]
#|         total = 0.0
#|         pour j dans intervalle(colonnes):
#|             total += exp(ta["donnees"][i][j] - plus_grand)
#|         logarithme = plus_grand + log(total)
#|         pour j dans intervalle(colonnes):
#|             resultat[i][j] = ta["donnees"][i][j] - logarithme
#|     probabilites = _softmax_lignes(ta["donnees"])
#|     retourner _creer(resultat, "log_softmax", [ta], {"sortie": probabilites}, ta["requires_grad"])
#|
#|
#| def entropie_croisee(logits, cibles, reduction="moyenne"):
#|     """Perte d'entropie croisée entre des logits (lot × classes) et des indices de classes."""
#|     si non _est_tenseur(logits):
#|         lever ErreurType("logits doit être un tenseur")
#|     lignes, classes = logits["_forme"]
#|     si type(cibles) != type([]) or longueur(cibles) != lignes:
#|         lever ErreurValeur("cibles doit être une liste de " + chaine(lignes) + " indices de classes")
#|     pour i dans intervalle(lignes):
#|         si type(cibles[i]) != type(1) ou cibles[i] < 0 ou cibles[i] >= classes:
#|             lever ErreurValeur("cible invalide à la ligne " + chaine(i))
#|     si reduction != "moyenne" et reduction != "somme":
#|         lever ErreurValeur("reduction doit valoir « moyenne » ou « somme »")
#|     probabilites = _softmax_lignes(logits["donnees"])
#|     total = 0.0
#|     pour i dans intervalle(lignes):
#|         plus_grand = logits["donnees"][i][0]
#|         pour j dans intervalle(1, classes):
#|             si logits["donnees"][i][j] > plus_grand:
#|                 plus_grand = logits["donnees"][i][j]
#|         total_exp = 0.0
#|         pour j dans intervalle(classes):
#|             total_exp += exp(logits["donnees"][i][j] - plus_grand)
#|         total += (plus_grand + log(total_exp)) - logits["donnees"][i][cibles[i]]
#|     facteur = 1.0 / lignes si reduction == "moyenne" sinon 1.0
#|     perte = [[total * facteur]]
#|     cache = {"probabilites": probabilites, "cibles": cibles[:], "facteur": facteur}
#|     retourner _creer(perte, "entropie_croisee", [logits], cache, logits["requires_grad"])
#|
#|
#| def _accumuler_grad(parent, grad):
#|     si non parent["requires_grad"]:
#|         retourner
#|     si parent["grad"] == Rien:
#|         parent["grad"] = _copier_matrice(grad)
#|     sinon:
#|         pour i dans intervalle(longueur(grad)):
#|             pour j dans intervalle(longueur(grad[0])):
#|                 parent["grad"][i][j] += grad[i][j]
#|
#|
#| def _collecter(noeud, vus, ordre):
#|     cle = noeud["_id"]
#|     si cle dans vus:
#|         retourner
#|     vus[cle] = Vrai
#|     pour parent dans noeud["_parents"]:
#|         _collecter(parent, vus, ordre)
#|     ordre.ajouter(noeud)
#|
#|
#| def _retropropager_noeud(noeud, g):
#|     operation = noeud["_op"]
#|     parents = noeud["_parents"]
#|     cache = noeud["_cache"]
#|     si operation == "ajouter":
#|         _accumuler_grad(parents[0], _reduire_grad(g, cache["forme_a"]))
#|         _accumuler_grad(parents[1], _reduire_grad(g, cache["forme_b"]))
#|     sinonsi operation == "soustraire":
#|         _accumuler_grad(parents[0], _reduire_grad(g, cache["forme_a"]))
#|         negatif = [[-valeur pour valeur dans ligne] pour ligne dans g]
#|         _accumuler_grad(parents[1], _reduire_grad(negatif, cache["forme_b"]))
#|     sinonsi operation == "multiplier":
#|         lignes = longueur(g)
#|         colonnes = longueur(g[0])
#|         da = _diffuser_matrice(cache["a"], lignes, colonnes)
#|         db = _diffuser_matrice(cache["b"], lignes, colonnes)
#|         grad_a = [[g[i][j] * db[i][j] pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)]
#|         grad_b = [[g[i][j] * da[i][j] pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)]
#|         _accumuler_grad(parents[0], _reduire_grad(grad_a, cache["forme_a"]))
#|         _accumuler_grad(parents[1], _reduire_grad(grad_b, cache["forme_b"]))
#|     sinonsi operation == "produit_matriciel":
#|         grad_a = _matmul(g, _transposee_matrice(cache["b"]))
#|         grad_b = _matmul(_transposee_matrice(cache["a"]), g)
#|         _accumuler_grad(parents[0], grad_a)
#|         _accumuler_grad(parents[1], grad_b)
#|     sinonsi operation == "transposee":
#|         _accumuler_grad(parents[0], _transposee_matrice(g))
#|     sinonsi operation == "somme":
#|         parent = parents[0]
#|         lignes, colonnes = parent["_forme"]
#|         valeur = g[0][0]
#|         _accumuler_grad(parent, [[valeur pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)])
#|     sinonsi operation == "moyenne":
#|         parent = parents[0]
#|         lignes, colonnes = parent["_forme"]
#|         valeur = g[0][0] / (lignes * colonnes)
#|         _accumuler_grad(parent, [[valeur pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)])
#|     sinonsi operation == "relu":
#|         masque = cache["masque"]
#|         grad = [[g[i][j] * masque[i][j] pour j dans intervalle(longueur(g[0]))] pour i dans intervalle(longueur(g))]
#|         _accumuler_grad(parents[0], grad)
#|     sinonsi operation == "softmax":
#|         sortie = cache["sortie"]
#|         lignes = longueur(g)
#|         colonnes = longueur(g[0])
#|         grad = _zeros_matrice(lignes, colonnes)
#|         pour i dans intervalle(lignes):
#|             produit = 0.0
#|             pour j dans intervalle(colonnes):
#|                 produit += g[i][j] * sortie[i][j]
#|             pour j dans intervalle(colonnes):
#|                 grad[i][j] = sortie[i][j] * (g[i][j] - produit)
#|         _accumuler_grad(parents[0], grad)
#|     sinonsi operation == "log_softmax":
#|         sortie = cache["sortie"]
#|         lignes = longueur(g)
#|         colonnes = longueur(g[0])
#|         grad = _zeros_matrice(lignes, colonnes)
#|         pour i dans intervalle(lignes):
#|             total = 0.0
#|             pour j dans intervalle(colonnes):
#|                 total += g[i][j]
#|             pour j dans intervalle(colonnes):
#|                 grad[i][j] = g[i][j] - sortie[i][j] * total
#|         _accumuler_grad(parents[0], grad)
#|     sinonsi operation == "entropie_croisee":
#|         probabilites = cache["probabilites"]
#|         cibles = cache["cibles"]
#|         facteur = cache["facteur"]
#|         lignes = longueur(probabilites)
#|         classes = longueur(probabilites[0])
#|         grad = _zeros_matrice(lignes, classes)
#|         pour i dans intervalle(lignes):
#|             pour j dans intervalle(classes):
#|                 cible = 1.0 si j == cibles[i] sinon 0.0
#|                 grad[i][j] = (probabilites[i][j] - cible) * facteur
#|         _accumuler_grad(parents[0], grad)
#|
#|
#| def retropropager(tenseur):
#|     """Calcule les gradients de tous les tenseurs qui ont requires_grad=Vrai.
#|
#|     Les gradients des feuilles s'accumulent entre les appels ; ceux des tenseurs
#|     intermédiaires sont recalculés à chaque appel.
#|     """
#|     si non _est_tenseur(tenseur):
#|         lever ErreurType("retropropager attend un tenseur")
#|     si non tenseur["requires_grad"]:
#|         lever ErreurValeur("ce tenseur n'a pas de gradient (requires_grad=Faux)")
#|     vus = {}
#|     ordre = []
#|     _collecter(tenseur, vus, ordre)
#|     lignes, colonnes = tenseur["_forme"]
#|     pour noeud dans ordre:
#|         si noeud["_op"] != "":
#|             noeud["grad"] = Rien
#|     si tenseur["_op"] == "" et tenseur["grad"] != Rien:
#|         pour i dans intervalle(lignes):
#|             pour j dans intervalle(colonnes):
#|                 tenseur["grad"][i][j] += 1.0
#|     sinon:
#|         tenseur["grad"] = _uns_matrice(lignes, colonnes)
#|     i = longueur(ordre) - 1
#|     tantque i >= 0:
#|         noeud = ordre[i]
#|         si noeud["grad"] != Rien:
#|             _retropropager_noeud(noeud, noeud["grad"])
#|         i -= 1
#|
#|
#| class Lineaire:
#|     """Couche affine : sortie = entrée × poids + biais."""
#|
#|     def __init__(soi, entrees, sorties, graine=42, biais=Vrai, initialisation="he"):
#|         si type(entrees) != type(1) ou type(sorties) != type(1) ou entrees < 1 ou sorties < 1:
#|             lever ErreurValeur("entrees et sorties doivent être des entiers strictement positifs")
#|         si initialisation != "he" et initialisation != "xavier":
#|             lever ErreurValeur("initialisation doit valoir « he » ou « xavier »")
#|         soi.entrees = entrees
#|         soi.sorties = sorties
#|         echelle = ((2.0 si initialisation == "he" sinon 1.0) / entrees) ** 0.5
#|         etat = _graine_etat(graine)
#|         poids = _zeros_matrice(entrees, sorties)
#|         pour i dans intervalle(entrees):
#|             pour j dans intervalle(sorties):
#|                 etat = _pas_aleatoire(etat)
#|                 poids[i][j] = ((etat / 2147483648.0) * 2.0 - 1.0) * echelle
#|         soi.poids = Tenseur(poids, Vrai)
#|         soi.biais = Tenseur(_zeros_matrice(1, sorties), Vrai) si biais sinon Rien
#|
#|     def avancer(soi, x):
#|         """Calcule la sortie de la couche pour un lot de lignes."""
#|         resultat = produit_matriciel(x, soi.poids)
#|         si soi.biais != Rien:
#|             resultat = ajouter(resultat, soi.biais)
#|         retourner resultat
#|
#|     def parametres(soi):
#|         """Renvoie la liste des tenseurs à optimiser."""
#|         si soi.biais != Rien:
#|             retourner [soi.poids, soi.biais]
#|         retourner [soi.poids]
#|
#|
#| class ReLU:
#|     """Couche d'activation ReLU."""
#|
#|     def avancer(soi, x):
#|         """Applique relu à chaque élément."""
#|         retourner relu(x)
#|
#|     def parametres(soi):
#|         """Aucun paramètre à optimiser."""
#|         retourner []
#|
#|
#| class Sequence:
#|     """Enchaînement de couches : la sortie de l'une devient l'entrée de la suivante."""
#|
#|     def __init__(soi, couches):
#|         si type(couches) != type([]) ou longueur(couches) == 0:
#|             lever ErreurValeur("Sequence attend une liste non vide de couches")
#|         soi.couches = couches
#|
#|     def avancer(soi, x):
#|         """Traverse toutes les couches dans l'ordre."""
#|         courant = x
#|         pour couche dans soi.couches:
#|             courant = couche.avancer(courant)
#|         retourner courant
#|
#|     def parametres(soi):
#|         """Renvoie tous les paramètres de toutes les couches."""
#|         resultat = []
#|         pour couche dans soi.couches:
#|             pour parametre dans couche.parametres():
#|                 resultat.ajouter(parametre)
#|         si longueur(resultat) == 0:
#|             lever ErreurValeur("ce modèle n'a aucun paramètre à optimiser")
#|         retourner resultat
#|
#|
#| class SGD:
#|     """Optimiseur de descente de gradient stochastique avec momentum optionnel."""
#|
#|     def __init__(soi, parametres, taux=0.1, momentum=0.0, poids_nul=0.0):
#|         si type(parametres) != type([]) ou longueur(parametres) == 0:
#|             lever ErreurValeur("SGD attend une liste non vide de paramètres")
#|         si non _est_nombre(taux) ou taux <= 0:
#|             lever ErreurValeur("taux doit être strictement positif")
#|         si non _est_nombre(momentum) ou momentum < 0 ou momentum >= 1:
#|             lever ErreurValeur("momentum doit être compris entre 0 et 1 (0 inclus, 1 exclu)")
#|         si non _est_nombre(poids_nul) ou poids_nul < 0:
#|             lever ErreurValeur("poids_nul doit être positif ou nul")
#|         soi.parametres = parametres
#|         soi.taux = taux
#|         soi.momentum = momentum
#|         soi.poids_nul = poids_nul
#|         soi.vitesses = []
#|         pour parametre dans parametres:
#|             si non _est_tenseur(parametre):
#|                 lever ErreurType("SGD attend des tenseurs")
#|             soi.vitesses.ajouter(_zeros_matrice(parametre["_forme"][0], parametre["_forme"][1]))
#|
#|     def zero_grad(soi):
#|         """Efface les gradients de tous les paramètres."""
#|         pour parametre dans soi.parametres:
#|             effacer_grad(parametre)
#|
#|     def pas(soi):
#|         """Met à jour chaque paramètre à partir de son gradient."""
#|         pour index dans intervalle(longueur(soi.parametres)):
#|             parametre = soi.parametres[index]
#|             si parametre["grad"] == Rien:
#|                 continuer
#|             lignes, colonnes = parametre["_forme"]
#|             pour i dans intervalle(lignes):
#|                 pour j dans intervalle(colonnes):
#|                     gradient = parametre["grad"][i][j] + soi.poids_nul * parametre["donnees"][i][j]
#|                     vitesse = soi.momentum * soi.vitesses[index][i][j] + gradient
#|                     soi.vitesses[index][i][j] = vitesse
#|                     parametre["donnees"][i][j] = parametre["donnees"][i][j] - soi.taux * vitesse
#|
#|
#| def _verifier_entrees(entrees, modele):
#|     si type(entrees) != type([]) ou longueur(entrees) == 0:
#|         lever ErreurValeur("entrees doit être une liste non vide de lignes")
#|     _verifier_matrice(entrees, "entrees")
#|     si non appelable(modele.avancer):
#|         lever ErreurType("le modèle doit proposer une méthode avancer")
#|
#|
#| def entrainer(modele, entrees, cibles, epochs=100, taux=0.1, momentum=0.0, poids_nul=0.0):
#|     """Entraîne un modèle de classification par entropie croisée et SGD.
#|
#|     entrees : liste de lignes de nombres (lot × caractéristiques).
#|     cibles : liste d'indices de classes (entiers de 0 à classes - 1).
#|     Renvoie un dictionnaire avec la liste des pertes par époque et l'optimiseur.
#|     """
#|     si type(epochs) != type(1) ou epochs < 1:
#|         lever ErreurValeur("epochs doit être un entier strictement positif")
#|     _verifier_entrees(entrees, modele)
#|     si type(cibles) != type([]) or longueur(cibles) != longueur(entrees):
#|         lever ErreurValeur("cibles doit avoir la même longueur que entrees")
#|     x = Tenseur(entrees, Faux)
#|     optimiseur = SGD(modele.parametres(), taux, momentum, poids_nul)
#|     pertes = []
#|     epoque = 0
#|     tantque epoque < epochs:
#|         optimiseur.zero_grad()
#|         logits = modele.avancer(x)
#|         perte = entropie_croisee(logits, cibles)
#|         retropropager(perte)
#|         optimiseur.pas()
#|         pertes.ajouter(perte["donnees"][0][0])
#|         epoque += 1
#|     retourner {"pertes": pertes, "optimiseur": optimiseur}
#|
#|
#| def probabilites(modele, entrees):
#|     """Renvoie les probabilités de chaque classe pour chaque ligne d'entrée."""
#|     _verifier_entrees(entrees, modele)
#|     sortie = softmax(modele.avancer(Tenseur(entrees, Faux)))
#|     retourner vers_liste(sortie)
#|
#|
#| def predire(modele, entrees):
#|     """Renvoie l'indice de la classe la plus probable pour chaque ligne d'entrée."""
#|     scores = probabilites(modele, entrees)
#|     resultat = []
#|     pour ligne dans scores:
#|         meilleur = 0
#|         pour j dans intervalle(1, longueur(ligne)):
#|             si ligne[j] > ligne[meilleur]:
#|                 meilleur = j
#|         resultat.ajouter(meilleur)
#|     retourner resultat
#|
#|
#| def exactitude(modele, entrees, cibles):
#|     """Proportion de prédictions exactes par rapport aux indices de classes attendus."""
#|     predictions = predire(modele, entrees)
#|     si type(cibles) != type([]) ou longueur(cibles) != longueur(predictions):
#|         lever ErreurValeur("cibles doit avoir la même longueur que entrees")
#|     correctes = 0
#|     pour i dans intervalle(longueur(cibles)):
#|         si predictions[i] == cibles[i]:
#|             correctes += 1
#|     retourner correctes / longueur(cibles)
#|
#|
#| def encoder_etiquettes(etiquettes):
#|     """Convertit des étiquettes en indices de classes triés.
#|
#|     Renvoie {"indices": [...], "classes": [...]}. Les classes sont triées.
#|     """
#|     si type(etiquettes) != type([]) ou longueur(etiquettes) == 0:
#|         lever ErreurValeur("etiquettes doit être une liste non vide")
#|     classes = trier(etiquettes)
#|     uniques = []
#|     pour etiquette dans classes:
#|         si longueur(uniques) == 0 ou uniques[longueur(uniques) - 1] != etiquette:
#|             uniques.ajouter(etiquette)
#|     indices = []
#|     pour etiquette dans etiquettes:
#|         position = 0
#|         pour j dans intervalle(longueur(uniques)):
#|             si uniques[j] == etiquette:
#|                 position = j
#|                 casser
#|         indices.ajouter(position)
#|     retourner {"indices": indices, "classes": uniques}
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
