#@@FRYFRI:PAQUET scikit_learn@@
# ==========================================================================
# FRYFRI — paquet « scikit_learn »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/scikit_learn/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer scikit_learn » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_scikit_learn():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "scikit_learn")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "scikit_learn.fy")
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

installer_scikit_learn()
afficher("Paquet « scikit_learn » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER scikit_learn.fy@@
#| """Paquet scikit_learn (non officiel) : classification, régression et pipelines.
#|
#| Réimplémentation pédagogique en Frython pur, écrite par Arthur Godart
#| (@Artleboss2), inspirée de scikit-learn. Ce paquet est un projet NON OFFICIEL :
#| il n'est ni publié, ni approuvé par le projet scikit-learn officiel, et il ne
#| provient pas de son dépôt. Aucune dépendance externe n'est utilisée.
#|
#| Modèles fournis : Normaliseur, KPlusProchesVoisins, NaifBayesMultinomial,
#| ArbreDecision, ForetAleatoire, RegressionLineaire, RegressionLogistique,
#| KMeans et Pipeline. Mesures : exactitude_score, matrice_confusion,
#| precision_score, rappel_score, f1_score, erreur_quadratique_moyenne, r2_score.
#| Outils : diviser_apprentissage_test et valider_croisee.
#|
#| Utilisation :
#|     importer scikit_learn
#|     modele = scikit_learn.ArbreDecision(profondeur_max=4)
#|     modele.ajuster([[0.0, 0.0], [1.0, 1.0]], ["A", "B"])
#|     afficher(modele.predire([[0.2, 0.1], [0.9, 1.0]]))
#| """
#|
#| de mathématiques importer exp, log
#|
#|
#| def _est_nombre(valeur):
#|     retourner type(valeur) == type(1) ou type(valeur) == type(1.0)
#|
#|
#| def _verifier_x(x, nom="x"):
#|     si type(x) != type([]) ou longueur(x) == 0:
#|         lever ErreurValeur(nom + " doit être une liste non vide de lignes")
#|     si type(x[0]) != type([]) ou longueur(x[0]) == 0:
#|         lever ErreurValeur(nom + " doit contenir des lignes non vides de nombres")
#|     colonnes = longueur(x[0])
#|     pour i dans intervalle(longueur(x)):
#|         si type(x[i]) != type([]) ou longueur(x[i]) != colonnes:
#|             lever ErreurValeur(nom + " : toutes les lignes doivent avoir la même longueur")
#|         pour j dans intervalle(colonnes):
#|             si non _est_nombre(x[i][j]):
#|                 lever ErreurType(nom + "[" + chaine(i) + "][" + chaine(j) + "] doit être un nombre")
#|     retourner colonnes
#|
#|
#| def _verifier_y(y, n, nom="y"):
#|     si type(y) != type([]) or longueur(y) != n:
#|         lever ErreurValeur(nom + " doit être une liste de " + chaine(n) + " valeurs")
#|     retourner n
#|
#|
#| def _copier(x):
#|     retourner [ligne[:] pour ligne dans x]
#|
#|
#| def _zeros(lignes, colonnes):
#|     retourner [[0.0 pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)]
#|
#|
#| def _transposee(m):
#|     resultat = _zeros(longueur(m[0]), longueur(m))
#|     pour i dans intervalle(longueur(m)):
#|         pour j dans intervalle(longueur(m[0])):
#|             resultat[j][i] = m[i][j]
#|     retourner resultat
#|
#|
#| def _produit(a, b):
#|     la = longueur(a)
#|     ca = longueur(a[0])
#|     lb = longueur(b)
#|     cb = longueur(b[0])
#|     si ca != lb:
#|         lever ErreurValeur("produit matriciel impossible : " + chaine(ca) + " colonnes contre " + chaine(lb) + " lignes")
#|     resultat = _zeros(la, cb)
#|     pour i dans intervalle(la):
#|         pour j dans intervalle(cb):
#|             total = 0.0
#|             pour k dans intervalle(ca):
#|                 total += a[i][k] * b[k][j]
#|             resultat[i][j] = total
#|     retourner resultat
#|
#|
#| def _moyenne(valeurs):
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("moyenne d'une liste vide impossible")
#|     total = 0.0
#|     pour valeur dans valeurs:
#|         total += valeur
#|     retourner total / longueur(valeurs)
#|
#|
#| def _ecart_type(valeurs):
#|     moyenne = _moyenne(valeurs)
#|     total = 0.0
#|     pour valeur dans valeurs:
#|         ecart = valeur - moyenne
#|         total += ecart * ecart
#|     retourner (total / longueur(valeurs)) ** 0.5
#|
#|
#| def _indices_uniques(y):
#|     uniques = []
#|     pour etiquette dans trier(y, key=lambda valeur: chaine(valeur)):
#|         si longueur(uniques) == 0 ou uniques[longueur(uniques) - 1] != etiquette:
#|             uniques.ajouter(etiquette)
#|     retourner uniques
#|
#|
#| def _melanger_indices(n, graine):
#|     indices = []
#|     pour i dans intervalle(n):
#|         indices.ajouter(i)
#|     etat = (graine * 1103515245 + 12345) % 2147483648
#|     si etat < 0:
#|         etat = -etat
#|     i = n - 1
#|     tantque i > 0:
#|         etat = (etat * 1103515245 + 12345) % 2147483648
#|         j = etat % (i + 1)
#|         temporaire = indices[i]
#|         indices[i] = indices[j]
#|         indices[j] = temporaire
#|         i -= 1
#|     retourner indices
#|
#|
#| def _passage_suivant(etat):
#|     retourner (etat * 1103515245 + 12345) % 2147483648
#|
#|
#| def _argmax(ligne):
#|     meilleur = 0
#|     pour j dans intervalle(1, longueur(ligne)):
#|         si ligne[j] > ligne[meilleur]:
#|             meilleur = j
#|     retourner meilleur
#|
#|
#| def _softmax(ligne):
#|     plus_grand = ligne[0]
#|     pour j dans intervalle(1, longueur(ligne)):
#|         si ligne[j] > plus_grand:
#|             plus_grand = ligne[j]
#|     resultat = []
#|     total = 0.0
#|     pour valeur dans ligne:
#|         exponentielle = exp(valeur - plus_grand)
#|         resultat.ajouter(exponentielle)
#|         total += exponentielle
#|     pour j dans intervalle(longueur(resultat)):
#|         resultat[j] = resultat[j] / total
#|     retourner resultat
#|
#|
#| def _majorite(etiquettes):
#|     comptes = {}
#|     pour etiquette dans etiquettes:
#|         comptes[etiquette] = comptes.obtenir(etiquette, 0) + 1
#|     meilleure = Rien
#|     meilleur_compte = -1
#|     pour etiquette dans trier(comptes.cles(), key=lambda valeur: chaine(valeur)):
#|         si comptes[etiquette] > meilleur_compte:
#|             meilleure = etiquette
#|             meilleur_compte = comptes[etiquette]
#|     retourner meilleure
#|
#|
#| class Normaliseur:
#|     """Centre et réduit chaque colonne (moyenne 0, écart-type 1)."""
#|
#|     def __init__(soi):
#|         soi.moyennes = []
#|         soi.ecarts = []
#|         soi.ajuste = Faux
#|
#|     def ajuster(soi, x):
#|         """Calcule la moyenne et l'écart-type de chaque colonne."""
#|         colonnes = _verifier_x(x)
#|         soi.moyennes = []
#|         soi.ecarts = []
#|         pour j dans intervalle(colonnes):
#|             colonne = [x[i][j] pour i dans intervalle(longueur(x))]
#|             moyenne = _moyenne(colonne)
#|             ecart = _ecart_type(colonne)
#|             soi.moyennes.ajouter(moyenne)
#|             soi.ecarts.ajouter(ecart si ecart > 0.0 sinon 1.0)
#|         soi.ajuste = Vrai
#|         retourner soi
#|
#|     def transformer(soi, x):
#|         """Applique la normalisation apprise."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster ou ajuster_transformer avant transformer")
#|         colonnes = _verifier_x(x)
#|         si colonnes != longueur(soi.moyennes):
#|             lever ErreurValeur("x n'a pas le même nombre de colonnes que pendant l'ajustement")
#|         resultat = []
#|         pour i dans intervalle(longueur(x)):
#|             ligne = []
#|             pour j dans intervalle(colonnes):
#|                 ligne.ajouter((x[i][j] - soi.moyennes[j]) / soi.ecarts[j])
#|             resultat.ajouter(ligne)
#|         retourner resultat
#|
#|     def ajuster_transformer(soi, x):
#|         """Ajuste le normaliseur puis transforme x."""
#|         soi.ajuster(x)
#|         retourner soi.transformer(x)
#|
#|
#| class KPlusProchesVoisins:
#|     """Classification par vote majoritaire des k plus proches voisins."""
#|
#|     def __init__(soi, n_voisins=3, metrique="euclidienne"):
#|         si type(n_voisins) != type(1) ou n_voisins < 1:
#|             lever ErreurValeur("n_voisins doit être un entier strictement positif")
#|         si metrique != "euclidienne" et metrique != "manhattan":
#|             lever ErreurValeur("metrique doit valoir « euclidienne » ou « manhattan »")
#|         soi.n_voisins = n_voisins
#|         soi.metrique = metrique
#|         soi.exemples = []
#|         soi.etiquettes = []
#|         soi.ajuste = Faux
#|
#|     def ajuster(soi, x, y):
#|         """Mémorise les exemples et leurs étiquettes."""
#|         _verifier_x(x)
#|         _verifier_y(y, longueur(x))
#|         soi.exemples = _copier(x)
#|         soi.etiquettes = y[:]
#|         soi.ajuste = Vrai
#|         retourner soi
#|
#|     def _distance(soi, a, b):
#|         total = 0.0
#|         si soi.metrique == "manhattan":
#|             pour j dans intervalle(longueur(a)):
#|                 total += absolu(a[j] - b[j])
#|         sinon:
#|             pour j dans intervalle(longueur(a)):
#|                 ecart = a[j] - b[j]
#|                 total += ecart * ecart
#|             total = total ** 0.5
#|         retourner total
#|
#|     def _predire_un(soi, requete):
#|         si longueur(requete) != longueur(soi.exemples[0]):
#|             lever ErreurValeur("la requête n'a pas le bon nombre de colonnes")
#|         voisins = []
#|         pour i dans intervalle(longueur(soi.exemples)):
#|             voisins.ajouter((soi._distance(soi.exemples[i], requete), i))
#|         voisins = trier(voisins, key=lambda paire: (paire[0], paire[1]))
#|         limite = soi.n_voisins si soi.n_voisins < longueur(voisins) sinon longueur(voisins)
#|         comptes = {}
#|         plus_proche = {}
#|         pour rang dans intervalle(limite):
#|             etiquette = soi.etiquettes[voisins[rang][1]]
#|             comptes[etiquette] = comptes.obtenir(etiquette, 0) + 1
#|             si non (etiquette dans plus_proche):
#|                 plus_proche[etiquette] = voisins[rang][0]
#|         meilleure = Rien
#|         meilleur_compte = -1
#|         pour etiquette dans trier(comptes.cles(), key=lambda valeur: chaine(valeur)):
#|             si comptes[etiquette] > meilleur_compte ou (comptes[etiquette] == meilleur_compte et plus_proche[etiquette] < plus_proche[meilleure]):
#|                 meilleure = etiquette
#|                 meilleur_compte = comptes[etiquette]
#|         retourner meilleure
#|
#|     def predire(soi, x):
#|         """Renvoie l'étiquette prédite pour chaque ligne de x."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster avant predire")
#|         _verifier_x(x)
#|         resultat = []
#|         pour ligne dans x:
#|             resultat.ajouter(soi._predire_un(ligne))
#|         retourner resultat
#|
#|     def score(soi, x, y):
#|         """Exactitude des prédictions sur (x, y)."""
#|         _verifier_y(y, longueur(x))
#|         retourner exactitude_score(y, soi.predire(x))
#|
#|
#| class NaifBayesMultinomial:
#|     """Bayes naïf multinomial pour des caractéristiques positives ou nulles."""
#|
#|     def __init__(soi, alpha=1.0):
#|         si non _est_nombre(alpha) ou alpha <= 0:
#|             lever ErreurValeur("alpha doit être strictement positif")
#|         soi.alpha = alpha
#|         soi.classes = []
#|         soi.log_priori = []
#|         soi.log_vraisemblance = []
#|         soi.ajuste = Faux
#|
#|     def ajuster(soi, x, y):
#|         """Estime les probabilités a priori et les vraisemblances par classe."""
#|         colonnes = _verifier_x(x)
#|         _verifier_y(y, longueur(x))
#|         pour i dans intervalle(longueur(x)):
#|             pour j dans intervalle(colonnes):
#|                 si x[i][j] < 0:
#|                     lever ErreurValeur("NaifBayesMultinomial attend des valeurs positives ou nulles")
#|         soi.classes = _indices_uniques(y)
#|         soi.log_priori = []
#|         soi.log_vraisemblance = []
#|         pour categorie dans soi.classes:
#|             indices = [i pour i dans intervalle(longueur(x)) si y[i] == categorie]
#|             soi.log_priori.ajouter(log(longueur(indices) / longueur(x)))
#|             sommes = [0.0 pour j dans intervalle(colonnes)]
#|             total = 0.0
#|             pour i dans indices:
#|                 pour j dans intervalle(colonnes):
#|                     sommes[j] += x[i][j]
#|                     total += x[i][j]
#|             ligne = []
#|             pour j dans intervalle(colonnes):
#|                 ligne.ajouter(log((sommes[j] + soi.alpha) / (total + soi.alpha * colonnes)))
#|             soi.log_vraisemblance.ajouter(ligne)
#|         soi.ajuste = Vrai
#|         retourner soi
#|
#|     def _scores(soi, ligne):
#|         scores = []
#|         pour c dans intervalle(longueur(soi.classes)):
#|             total = soi.log_priori[c]
#|             pour j dans intervalle(longueur(ligne)):
#|                 total += ligne[j] * soi.log_vraisemblance[c][j]
#|             scores.ajouter(total)
#|         retourner scores
#|
#|     def predire(soi, x):
#|         """Classe la plus probable pour chaque ligne de x."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster avant predire")
#|         _verifier_x(x)
#|         resultat = []
#|         pour ligne dans x:
#|             resultat.ajouter(soi.classes[_argmax(soi._scores(ligne))])
#|         retourner resultat
#|
#|     def score(soi, x, y):
#|         """Exactitude des prédictions sur (x, y)."""
#|         _verifier_y(y, longueur(x))
#|         retourner exactitude_score(y, soi.predire(x))
#|
#|
#| def _gini(etiquettes):
#|     si longueur(etiquettes) == 0:
#|         retourner 0.0
#|     comptes = {}
#|     pour etiquette dans etiquettes:
#|         comptes[etiquette] = comptes.obtenir(etiquette, 0) + 1
#|     total = longueur(etiquettes)
#|     impurete = 1.0
#|     pour compte dans comptes.valeurs():
#|         proportion = compte / total
#|         impurete -= proportion * proportion
#|     retourner impurete
#|
#|
#| class ArbreDecision:
#|     """Arbre de décision CART pour la classification, coupures par indice de Gini."""
#|
#|     def __init__(soi, profondeur_max=5, min_elements=1, min_gain=0.0):
#|         si type(profondeur_max) != type(1) or profondeur_max < 0:
#|             lever ErreurValeur("profondeur_max doit être un entier positif ou nul")
#|         si type(min_elements) != type(1) or min_elements < 1:
#|             lever ErreurValeur("min_elements doit être un entier strictement positif")
#|         si non _est_nombre(min_gain) ou min_gain < 0:
#|             lever ErreurValeur("min_gain doit être positif ou nul")
#|         soi.profondeur_max = profondeur_max
#|         soi.min_elements = min_elements
#|         soi.min_gain = min_gain
#|         soi.racine = Rien
#|         soi.ajuste = Faux
#|
#|     def _meilleure_coupe(soi, x, y):
#|         n = longueur(x)
#|         d = longueur(x[0])
#|         impurete_parent = _gini(y)
#|         meilleur = {"colonne": -1, "seuil": 0.0, "gain": 0.0}
#|         pour j dans intervalle(d):
#|             valeurs = []
#|             pour i dans intervalle(n):
#|                 si non (x[i][j] dans valeurs):
#|                     valeurs.ajouter(x[i][j])
#|             valeurs = trier(valeurs)
#|             pour position dans intervalle(longueur(valeurs) - 1):
#|                 seuil = (valeurs[position] + valeurs[position + 1]) / 2.0
#|                 gauche = []
#|                 droite = []
#|                 pour i dans intervalle(n):
#|                     si x[i][j] <= seuil:
#|                         gauche.ajouter(y[i])
#|                     sinon:
#|                         droite.ajouter(y[i])
#|                 si longueur(gauche) == 0 ou longueur(droite) == 0:
#|                     continuer
#|                 impurete = (longueur(gauche) * _gini(gauche) + longueur(droite) * _gini(droite)) / n
#|                 gain = impurete_parent - impurete
#|                 si gain > meilleur["gain"] + 0.000000000001:
#|                     meilleur = {"colonne": j, "seuil": seuil, "gain": gain}
#|         retourner meilleur
#|
#|     def _construire(soi, x, y, profondeur):
#|         etiquettes = []
#|         pour etiquette dans y:
#|             si non (etiquette dans etiquettes):
#|                 etiquettes.ajouter(etiquette)
#|         si longueur(etiquettes) <= 1:
#|             retourner {"feuille": y[0]}
#|         si profondeur >= soi.profondeur_max ou longueur(y) < soi.min_elements * 2:
#|             retourner {"feuille": _majorite(y)}
#|         coupe = soi._meilleure_coupe(x, y)
#|         si coupe["colonne"] < 0 ou coupe["gain"] <= soi.min_gain:
#|             retourner {"feuille": _majorite(y)}
#|         j = coupe["colonne"]
#|         seuil = coupe["seuil"]
#|         xg = []
#|         yg = []
#|         xd = []
#|         yd = []
#|         pour i dans intervalle(longueur(x)):
#|             si x[i][j] <= seuil:
#|                 xg.ajouter(x[i])
#|                 yg.ajouter(y[i])
#|             sinon:
#|                 xd.ajouter(x[i])
#|                 yd.ajouter(y[i])
#|         si longueur(yg) < soi.min_elements ou longueur(yd) < soi.min_elements:
#|             retourner {"feuille": _majorite(y)}
#|         retourner {
#|             "colonne": j,
#|             "seuil": seuil,
#|             "gain": coupe["gain"],
#|             "gauche": soi._construire(xg, yg, profondeur + 1),
#|             "droite": soi._construire(xd, yd, profondeur + 1),
#|         }
#|
#|     def ajuster(soi, x, y):
#|         """Construit l'arbre à partir des exemples (x, y)."""
#|         _verifier_x(x)
#|         _verifier_y(y, longueur(x))
#|         soi.racine = soi._construire(_copier(x), y[:], 0)
#|         soi.ajuste = Vrai
#|         retourner soi
#|
#|     def _predire_noeud(soi, noeud, ligne):
#|         si "feuille" dans noeud:
#|             retourner noeud["feuille"]
#|         si ligne[noeud["colonne"]] <= noeud["seuil"]:
#|             retourner soi._predire_noeud(noeud["gauche"], ligne)
#|         retourner soi._predire_noeud(noeud["droite"], ligne)
#|
#|     def predire(soi, x):
#|         """Renvoie l'étiquette prédite pour chaque ligne de x."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster avant predire")
#|         _verifier_x(x)
#|         resultat = []
#|         pour ligne dans x:
#|             resultat.ajouter(soi._predire_noeud(soi.racine, ligne))
#|         retourner resultat
#|
#|     def score(soi, x, y):
#|         """Exactitude des prédictions sur (x, y)."""
#|         _verifier_y(y, longueur(x))
#|         retourner exactitude_score(y, soi.predire(x))
#|
#|     def profondeur(soi):
#|         """Profondeur maximale de l'arbre appris."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster avant profondeur")
#|         retourner soi._profondeur_noeud(soi.racine)
#|
#|     def _profondeur_noeud(soi, noeud):
#|         si "feuille" dans noeud:
#|             retourner 0
#|         gauche = soi._profondeur_noeud(noeud["gauche"])
#|         droite = soi._profondeur_noeud(noeud["droite"])
#|         retourner 1 + (gauche si gauche >= droite sinon droite)
#|
#|
#| class ForetAleatoire:
#|     """Forêt aléatoire : arbres de décision entraînés sur des tirages bootstrap."""
#|
#|     def __init__(soi, n_arbres=5, profondeur_max=5, graine=42, proportion=1.0):
#|         si type(n_arbres) != type(1) or n_arbres < 1:
#|             lever ErreurValeur("n_arbres doit être un entier strictement positif")
#|         si non _est_nombre(proportion) ou proportion <= 0 ou proportion > 1:
#|             lever ErreurValeur("proportion doit être comprise entre 0 (exclu) et 1")
#|         soi.n_arbres = n_arbres
#|         soi.profondeur_max = profondeur_max
#|         soi.graine = graine
#|         soi.proportion = proportion
#|         soi.arbres = []
#|         soi.ajuste = Faux
#|
#|     def ajuster(soi, x, y):
#|         """Entraîne chaque arbre sur un échantillon bootstrap reproductible."""
#|         _verifier_x(x)
#|         _verifier_y(y, longueur(x))
#|         n = longueur(x)
#|         taille = entier(n * soi.proportion + 0.5)
#|         si taille < 1:
#|             taille = 1
#|         soi.arbres = []
#|         pour t dans intervalle(soi.n_arbres):
#|             etat = (soi.graine + 37 * (t + 1)) * 1103515245 + 12345
#|             etat = etat % 2147483648
#|             x_echantillon = []
#|             y_echantillon = []
#|             pour i dans intervalle(taille):
#|                 etat = _passage_suivant(etat)
#|                 indice = etat % n
#|                 x_echantillon.ajouter(x[indice])
#|                 y_echantillon.ajouter(y[indice])
#|             arbre = ArbreDecision(soi.profondeur_max)
#|             arbre.ajuster(x_echantillon, y_echantillon)
#|             soi.arbres.ajouter(arbre)
#|         soi.ajuste = Vrai
#|         retourner soi
#|
#|     def predire(soi, x):
#|         """Vote majoritaire des arbres pour chaque ligne de x."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster avant predire")
#|         _verifier_x(x)
#|         resultat = []
#|         pour ligne dans x:
#|             votes = []
#|             pour arbre dans soi.arbres:
#|                 votes.ajouter(arbre._predire_noeud(arbre.racine, ligne))
#|             resultat.ajouter(_majorite(votes))
#|         retourner resultat
#|
#|     def score(soi, x, y):
#|         """Exactitude des prédictions sur (x, y)."""
#|         _verifier_y(y, longueur(x))
#|         retourner exactitude_score(y, soi.predire(x))
#|
#|
#| def _resoudre_systeme(a, b):
#|     n = longueur(b)
#|     m = []
#|     pour i dans intervalle(n):
#|         m.ajouter(a[i][:] + [b[i]])
#|     pour col dans intervalle(n):
#|         pivot = col
#|         meilleur = absolu(m[col][col])
#|         pour i dans intervalle(col + 1, n):
#|             si absolu(m[i][col]) > meilleur:
#|                 meilleur = absolu(m[i][col])
#|                 pivot = i
#|         si meilleur < 0.000000000001:
#|             lever ErreurValeur("matrice singulière : impossible de résoudre le système")
#|         si pivot != col:
#|             temporaire = m[col]
#|             m[col] = m[pivot]
#|             m[pivot] = temporaire
#|         diviseur = m[col][col]
#|         pour j dans intervalle(col, n + 1):
#|             m[col][j] = m[col][j] / diviseur
#|         pour i dans intervalle(n):
#|             si i == col:
#|                 continuer
#|             facteur = m[i][col]
#|             si facteur == 0.0:
#|                 continuer
#|             pour j dans intervalle(col, n + 1):
#|                 m[i][j] = m[i][j] - facteur * m[col][j]
#|     retourner [m[i][n] pour i dans intervalle(n)]
#|
#|
#| class RegressionLineaire:
#|     """Régression linéaire par moindres carrés ordinaires (équations normales)."""
#|
#|     def __init__(soi):
#|         soi.coefficients = []
#|         soi.ordonnee = 0.0
#|         soi.ajuste = Faux
#|
#|     def ajuster(soi, x, y):
#|         """Ajuste y = x · coefficients + ordonnée."""
#|         colonnes = _verifier_x(x)
#|         _verifier_y(y, longueur(x))
#|         pour valeur dans y:
#|             si non _est_nombre(valeur):
#|                 lever ErreurType("y doit contenir des nombres")
#|         n = longueur(x)
#|         if n <= colonnes:
#|             lever ErreurValeur("il faut plus d'exemples que de colonnes")
#|         design = []
#|         pour i dans intervalle(n):
#|             design.ajouter(x[i][:] + [1.0])
#|         transposee = _transposee(design)
#|         a = _produit(transposee, design)
#|         b = []
#|         pour i dans intervalle(longueur(transposee)):
#|             total = 0.0
#|             pour j dans intervalle(n):
#|                 total += transposee[i][j] * y[j]
#|             b.ajouter(total)
#|         solution = _resoudre_systeme(a, b)
#|         soi.coefficients = solution[0:colonnes]
#|         soi.ordonnee = solution[colonnes]
#|         soi.ajuste = Vrai
#|         retourner soi
#|
#|     def predire(soi, x):
#|         """Renvoie les valeurs prédites pour chaque ligne de x."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster avant predire")
#|         _verifier_x(x)
#|         si longueur(x[0]) != longueur(soi.coefficients):
#|             lever ErreurValeur("x n'a pas le bon nombre de colonnes")
#|         resultat = []
#|         pour ligne dans x:
#|             total = soi.ordonnee
#|             pour j dans intervalle(longueur(ligne)):
#|                 total += ligne[j] * soi.coefficients[j]
#|             resultat.ajouter(total)
#|         retourner resultat
#|
#|     def score(soi, x, y):
#|         """Coefficient de détermination R² sur (x, y)."""
#|         _verifier_y(y, longueur(x))
#|         retourner r2_score(y, soi.predire(x))
#|
#|
#| class RegressionLogistique:
#|     """Régression logistique multiclasse par descente de gradient (softmax)."""
#|
#|     def __init__(soi, taux=0.2, iterations=200, graine=0):
#|         si non _est_nombre(taux) ou taux <= 0:
#|             lever ErreurValeur("taux doit être strictement positif")
#|         si type(iterations) != type(1) or iterations < 1:
#|             lever ErreurValeur("iterations doit être un entier strictement positif")
#|         soi.taux = taux
#|         soi.iterations = iterations
#|         soi.graine = graine
#|         soi.classes = []
#|         soi.poids = []
#|         soi.biais = []
#|         soi.ajuste = Faux
#|
#|     def ajuster(soi, x, y):
#|         """Entraîne les poids par entropie croisée et descente de gradient."""
#|         colonnes = _verifier_x(x)
#|         _verifier_y(y, longueur(x))
#|         soi.classes = _indices_uniques(y)
#|         classes = longueur(soi.classes)
#|         etat = (soi.graine * 1103515245 + 12345) % 2147483648
#|         soi.poids = _zeros(colonnes, classes)
#|         pour i dans intervalle(colonnes):
#|             pour j dans intervalle(classes):
#|                 etat = _passage_suivant(etat)
#|                 soi.poids[i][j] = ((etat / 2147483648.0) * 2.0 - 1.0) * 0.01
#|         soi.biais = [0.0 pour j dans intervalle(classes)]
#|         n = longueur(x)
#|         cibles = []
#|         pour etiquette dans y:
#|             position = 0
#|             pour c dans intervalle(classes):
#|                 si soi.classes[c] == etiquette:
#|                     position = c
#|                     casser
#|             cibles.ajouter(position)
#|         epoque = 0
#|         tantque epoque < soi.iterations:
#|             grad_poids = _zeros(colonnes, classes)
#|             grad_biais = [0.0 pour j dans intervalle(classes)]
#|             pour exemple dans intervalle(n):
#|                 scores = []
#|                 pour c dans intervalle(classes):
#|                     total = soi.biais[c]
#|                     pour j dans intervalle(colonnes):
#|                         total += x[exemple][j] * soi.poids[j][c]
#|                     scores.ajouter(total)
#|                 probabilites = _softmax(scores)
#|                 pour c dans intervalle(classes):
#|                     delta = probabilites[c] - (1.0 si c == cibles[exemple] sinon 0.0)
#|                     grad_biais[c] += delta
#|                     pour j dans intervalle(colonnes):
#|                         grad_poids[j][c] += x[exemple][j] * delta
#|             pour j dans intervalle(colonnes):
#|                 pour c dans intervalle(classes):
#|                     soi.poids[j][c] = soi.poids[j][c] - soi.taux * grad_poids[j][c] / n
#|             pour c dans intervalle(classes):
#|                 soi.biais[c] = soi.biais[c] - soi.taux * grad_biais[c] / n
#|             epoque += 1
#|         soi.ajuste = Vrai
#|         retourner soi
#|
#|     def probabilites(soi, x):
#|         """Probabilités de chaque classe pour chaque ligne de x."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster avant probabilites")
#|         _verifier_x(x)
#|         resultat = []
#|         pour ligne dans x:
#|             scores = []
#|             pour c dans intervalle(longueur(soi.classes)):
#|                 total = soi.biais[c]
#|                 pour j dans intervalle(longueur(ligne)):
#|                     total += ligne[j] * soi.poids[j][c]
#|                 scores.ajouter(total)
#|             resultat.ajouter(_softmax(scores))
#|         retourner resultat
#|
#|     def predire(soi, x):
#|         """Classe la plus probable pour chaque ligne de x."""
#|         probabilites = soi.probabilites(x)
#|         resultat = []
#|         pour ligne dans probabilites:
#|             resultat.ajouter(soi.classes[_argmax(ligne)])
#|         retourner resultat
#|
#|     def score(soi, x, y):
#|         """Exactitude des prédictions sur (x, y)."""
#|         _verifier_y(y, longueur(x))
#|         retourner exactitude_score(y, soi.predire(x))
#|
#|
#| class KMeans:
#|     """Regroupement en k classes par k-moyennes, initialisation déterministe."""
#|
#|     def __init__(soi, n_clusters=2, iterations_max=100, graine=42):
#|         si type(n_clusters) != type(1) or n_clusters < 1:
#|             lever ErreurValeur("n_clusters doit être un entier strictement positif")
#|         si type(iterations_max) != type(1) or iterations_max < 1:
#|             lever ErreurValeur("iterations_max doit être un entier strictement positif")
#|         soi.n_clusters = n_clusters
#|         soi.iterations_max = iterations_max
#|         soi.graine = graine
#|         soi.centres = []
#|         soi.etiquettes_ = []
#|         soi.inertie = 0.0
#|         soi.ajuste = Faux
#|
#|     def _distance(soi, a, b):
#|         total = 0.0
#|         pour j dans intervalle(longueur(a)):
#|             ecart = a[j] - b[j]
#|             total += ecart * ecart
#|         retourner total ** 0.5
#|
#|     def ajuster(soi, x):
#|         """Calcule les centres et l'affectation de chaque exemple."""
#|         colonnes = _verifier_x(x)
#|         n = longueur(x)
#|         si soi.n_clusters > n:
#|             lever ErreurValeur("n_clusters ne peut pas dépasser le nombre d'exemples")
#|         centres = [x[0][:]]
#|         tantque longueur(centres) < soi.n_clusters:
#|             meilleur_indice = -1
#|             meilleure_distance = -1.0
#|             pour i dans intervalle(n):
#|                 minimale = Rien
#|                 pour centre dans centres:
#|                     distance = soi._distance(x[i], centre)
#|                     si minimale == Rien ou distance < minimale:
#|                         minimale = distance
#|                 si minimale > meilleure_distance:
#|                     meilleure_distance = minimale
#|                     meilleur_indice = i
#|             centres.ajouter(x[meilleur_indice][:])
#|         affectations = [-1 pour i dans intervalle(n)]
#|         iterations = 0
#|         stable = Faux
#|         tantque non stable et iterations < soi.iterations_max:
#|             iterations += 1
#|             nouvelles = []
#|             pour i dans intervalle(n):
#|                 meilleur = 0
#|                 meilleure_distance = soi._distance(x[i], centres[0])
#|                 pour c dans intervalle(1, soi.n_clusters):
#|                     distance = soi._distance(x[i], centres[c])
#|                     si distance < meilleure_distance:
#|                         meilleure_distance = distance
#|                         meilleur = c
#|                 nouvelles.ajouter(meilleur)
#|             si nouvelles == affectations:
#|                 stable = Vrai
#|             sinon:
#|                 affectations = nouvelles
#|                 pour c dans intervalle(soi.n_clusters):
#|                     sommes = [0.0 pour j dans intervalle(colonnes)]
#|                     compte = 0
#|                     pour i dans intervalle(n):
#|                         si affectations[i] == c:
#|                             compte += 1
#|                             pour j dans intervalle(colonnes):
#|                                 sommes[j] += x[i][j]
#|                     si compte > 0:
#|                         centre = []
#|                         pour j dans intervalle(colonnes):
#|                             centre.ajouter(sommes[j] / compte)
#|                         centres[c] = centre
#|         inertie = 0.0
#|         pour i dans intervalle(n):
#|             distance = soi._distance(x[i], centres[affectations[i]])
#|             inertie += distance * distance
#|         soi.centres = centres
#|         soi.etiquettes_ = affectations
#|         soi.inertie = inertie
#|         soi.ajuste = Vrai
#|         retourner soi
#|
#|     def predire(soi, x):
#|         """Indice du centre le plus proche pour chaque ligne de x."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster avant predire")
#|         _verifier_x(x)
#|         resultat = []
#|         pour ligne dans x:
#|             meilleur = 0
#|             meilleure_distance = soi._distance(ligne, soi.centres[0])
#|             pour c dans intervalle(1, longueur(soi.centres)):
#|                 distance = soi._distance(ligne, soi.centres[c])
#|                 si distance < meilleure_distance:
#|                     meilleure_distance = distance
#|                     meilleur = c
#|             resultat.ajouter(meilleur)
#|         retourner resultat
#|
#|
#| class Pipeline:
#|     """Enchaîne des transformateurs puis un modèle final.
#|
#|     Chaque étape sauf la dernière doit proposer ajuster_transformer(x) et
#|     transformer(x) ; la dernière doit proposer ajuster(x, y) et predire(x).
#|     """
#|
#|     def __init__(soi, etapes):
#|         si type(etapes) != type([]) ou longueur(etapes) < 2:
#|             lever ErreurValeur("Pipeline attend au moins deux étapes")
#|         soi.etapes = etapes
#|         soi.ajuste = Faux
#|
#|     def _transformer(soi, x, ajuster):
#|         courant = x
#|         pour i dans intervalle(longueur(soi.etapes) - 1):
#|             etape = soi.etapes[i]
#|             si ajuster:
#|                 courant = etape.ajuster_transformer(courant)
#|             sinon:
#|                 courant = etape.transformer(courant)
#|         retourner courant
#|
#|     def ajuster(soi, x, y):
#|         """Ajuste les transformateurs puis le modèle final."""
#|         _verifier_x(x)
#|         _verifier_y(y, longueur(x))
#|         courant = soi._transformer(x, Vrai)
#|         soi.etapes[longueur(soi.etapes) - 1].ajuster(courant, y)
#|         soi.ajuste = Vrai
#|         retourner soi
#|
#|     def predire(soi, x):
#|         """Transforme x puis renvoie les prédictions du modèle final."""
#|         si non soi.ajuste:
#|             lever ErreurValeur("appelez ajuster avant predire")
#|         _verifier_x(x)
#|         courant = soi._transformer(x, Faux)
#|         retourner soi.etapes[longueur(soi.etapes) - 1].predire(courant)
#|
#|     def score(soi, x, y):
#|         """Exactitude des prédictions sur (x, y)."""
#|         _verifier_y(y, longueur(x))
#|         retourner exactitude_score(y, soi.predire(x))
#|
#|
#| def exactitude_score(y_vrai, y_predit):
#|     """Proportion de prédictions égales aux étiquettes attendues."""
#|     si type(y_vrai) != type([]) ou type(y_predit) != type([]):
#|         lever ErreurType("y_vrai et y_predit doivent être des listes")
#|     if longueur(y_vrai) == 0 ou longueur(y_vrai) != longueur(y_predit):
#|         lever ErreurValeur("y_vrai et y_predit doivent avoir la même longueur non nulle")
#|     correctes = 0
#|     pour i dans intervalle(longueur(y_vrai)):
#|         si y_vrai[i] == y_predit[i]:
#|             correctes += 1
#|     retourner correctes / longueur(y_vrai)
#|
#|
#| def matrice_confusion(y_vrai, y_predit, etiquettes=Rien):
#|     """Table vrai → prédit → nombre de prédictions."""
#|     si type(y_vrai) != type([]) or type(y_predit) != type([]):
#|         lever ErreurType("y_vrai et y_predit doivent être des listes")
#|     if longueur(y_vrai) == 0 ou longueur(y_vrai) != longueur(y_predit):
#|         lever ErreurValeur("y_vrai et y_predit doivent avoir la même longueur non nulle")
#|     liste = []
#|     si etiquettes != Rien:
#|         si type(etiquettes) != type([]):
#|             lever ErreurType("etiquettes doit être une liste")
#|         pour etiquette dans etiquettes:
#|             si non (etiquette dans liste):
#|                 liste.ajouter(etiquette)
#|     pour etiquette dans y_vrai + y_predit:
#|         si non (etiquette dans liste):
#|             liste.ajouter(etiquette)
#|     liste = trier(liste, key=lambda valeur: chaine(valeur))
#|     resultat = {}
#|     pour vraie dans liste:
#|         ligne = {}
#|         pour predite dans liste:
#|             ligne[predite] = 0
#|         resultat[vraie] = ligne
#|     pour i dans intervalle(longueur(y_vrai)):
#|         resultat[y_vrai[i]][y_predit[i]] += 1
#|     retourner resultat
#|
#|
#| def _indicateurs_classe(y_vrai, y_predit, etiquette):
#|     vrais_positifs = 0
#|     faux_positifs = 0
#|     faux_negatifs = 0
#|     pour i dans intervalle(longueur(y_vrai)):
#|         si y_vrai[i] == etiquette et y_predit[i] == etiquette:
#|             vrais_positifs += 1
#|         sinonsi y_vrai[i] != etiquette et y_predit[i] == etiquette:
#|             faux_positifs += 1
#|         sinonsi y_vrai[i] == etiquette et y_predit[i] != etiquette:
#|             faux_negatifs += 1
#|     precision = 0.0
#|     rappel = 0.0
#|     si vrais_positifs + faux_positifs > 0:
#|         precision = vrais_positifs / (vrais_positifs + faux_positifs)
#|     si vrais_positifs + faux_negatifs > 0:
#|         rappel = vrais_positifs / (vrais_positifs + faux_negatifs)
#|     f1 = 0.0
#|     si precision + rappel > 0:
#|         f1 = 2 * precision * rappel / (precision + rappel)
#|     retourner {"precision": precision, "rappel": rappel, "f1": f1}
#|
#|
#| def _verifier_metrics(y_vrai, y_predit):
#|     si type(y_vrai) != type([]) ou type(y_predit) != type([]):
#|         lever ErreurType("y_vrai et y_predit doivent être des listes")
#|     si longueur(y_vrai) == 0 ou longueur(y_vrai) != longueur(y_predit):
#|         lever ErreurValeur("y_vrai et y_predit doivent avoir la même longueur non nulle")
#|
#|
#| def _mesure_classe(y_vrai, y_predit, etiquette, moyenne, cle):
#|     _verifier_metrics(y_vrai, y_predit)
#|     classes = _indices_uniques(y_vrai + y_predit)
#|     si moyenne == "macro":
#|         total = 0.0
#|         pour categorie dans classes:
#|             total += _indicateurs_classe(y_vrai, y_predit, categorie)[cle]
#|         retourner total / longueur(classes)
#|     si moyenne == "micro":
#|         retourner exactitude_score(y_vrai, y_predit)
#|     si etiquette == Rien:
#|         si longueur(classes) != 2:
#|             lever ErreurValeur("précisez etiquette ou moyenne=\"macro\" pour plus de deux classes")
#|         etiquette = classes[1]
#|     retourner _indicateurs_classe(y_vrai, y_predit, etiquette)[cle]
#|
#|
#| def precision_score(y_vrai, y_predit, etiquette=Rien, moyenne="binaire"):
#|     """Précision binaire, macro ou micro."""
#|     retourner _mesure_classe(y_vrai, y_predit, etiquette, moyenne, "precision")
#|
#|
#| def rappel_score(y_vrai, y_predit, etiquette=Rien, moyenne="binaire"):
#|     """Rappel binaire, macro ou micro."""
#|     retourner _mesure_classe(y_vrai, y_predit, etiquette, moyenne, "rappel")
#|
#|
#| def f1_score(y_vrai, y_predit, etiquette=Rien, moyenne="binaire"):
#|     """Score F1 binaire, macro ou micro."""
#|     retourner _mesure_classe(y_vrai, y_predit, etiquette, moyenne, "f1")
#|
#|
#| def erreur_quadratique_moyenne(y_vrai, y_predit):
#|     """Erreur quadratique moyenne entre valeurs réelles et prédites."""
#|     si type(y_vrai) != type([]) or type(y_predit) != type([]):
#|         lever ErreurType("y_vrai et y_predit doivent être des listes")
#|     if longueur(y_vrai) == 0 ou longueur(y_vrai) != longueur(y_predit):
#|         lever ErreurValeur("y_vrai et y_predit doivent avoir la même longueur non nulle")
#|     total = 0.0
#|     pour i dans intervalle(longueur(y_vrai)):
#|         si non _est_nombre(y_vrai[i]) ou non _est_nombre(y_predit[i]):
#|             lever ErreurType("les valeurs doivent être des nombres")
#|         difference = y_vrai[i] - y_predit[i]
#|         total += difference * difference
#|     retourner total / longueur(y_vrai)
#|
#|
#| def r2_score(y_vrai, y_predit):
#|     """Coefficient de détermination R² (1 parfait, 0 comme la moyenne)."""
#|     si type(y_vrai) != type([]) or type(y_predit) != type([]):
#|         lever ErreurType("y_vrai et y_predit doivent être des listes")
#|     if longueur(y_vrai) == 0 ou longueur(y_vrai) != longueur(y_predit):
#|         lever ErreurValeur("y_vrai et y_predit doivent avoir la même longueur non nulle")
#|     for valeur dans y_vrai + y_predit:
#|         si non _est_nombre(valeur):
#|             lever ErreurType("les valeurs doivent être des nombres")
#|     moyenne = _moyenne(y_vrai)
#|     carres_residus = 0.0
#|     carres_totaux = 0.0
#|     pour i dans intervalle(longueur(y_vrai)):
#|         residu = y_vrai[i] - y_predit[i]
#|         carres_residus += residu * residu
#|         ecart = y_vrai[i] - moyenne
#|         carres_totaux += ecart * ecart
#|     si carres_totaux == 0:
#|         retourner 1.0 si carres_residus == 0 else 0.0
#|     retourner 1.0 - carres_residus / carres_totaux
#|
#|
#| def diviser_apprentissage_test(x, y, proportion_test=0.2, graine=42, stratifier=Faux):
#|     """Partage reproductible des exemples en apprentissage et test."""
#|     _verifier_x(x)
#|     _verifier_y(y, longueur(x))
#|     si non _est_nombre(proportion_test) ou proportion_test <= 0 ou proportion_test >= 1:
#|         lever ErreurValeur("proportion_test doit être strictement comprise entre 0 et 1")
#|     si type(graine) != type(1):
#|         lever ErreurType("graine doit être un entier")
#|     n = longueur(x)
#|     si n < 2:
#|         lever ErreurValeur("il faut au moins deux exemples")
#|     nombre_test = entier(n * proportion_test + 0.5)
#|     if nombre_test < 1:
#|         nombre_test = 1
#|     if nombre_test >= n:
#|         nombre_test = n - 1
#|     indices_test = []
#|     si stratifier:
#|         classes = _indices_uniques(y)
#|         pour categorie dans classes:
#|             indices_categorie = [i pour i dans intervalle(n) si y[i] == categorie]
#|             melanges = _melanger_indices(longueur(indices_categorie), graine + 11)
#|             prendre = entier(longueur(indices_categorie) * proportion_test + 0.5)
#|             si prendre < 1 et longueur(indices_categorie) > 1:
#|                 prendre = 1
#|             si prendre >= longueur(indices_categorie):
#|                 prendre = longueur(indices_categorie) - 1
#|             pour position dans intervalle(prendre):
#|                 indices_test.ajouter(indices_categorie[melanges[position]])
#|         si longueur(indices_test) == 0:
#|             indices_test = _melanger_indices(n, graine)[0:nombre_test]
#|     sinon:
#|         melanges = _melanger_indices(n, graine)
#|         indices_test = melanges[0:nombre_test]
#|     xa = []
#|     ya = []
#|     xt = []
#|     yt = []
#|     for i dans intervalle(n):
#|         si i dans indices_test:
#|             xt.ajouter(x[i][:])
#|             yt.ajouter(y[i])
#|         sinon:
#|             xa.ajouter(x[i][:])
#|             ya.ajouter(y[i])
#|     retourner {"x_apprentissage": xa, "y_apprentissage": ya, "x_test": xt, "y_test": yt}
#|
#|
#| def valider_croisee(fabrique, x, y, plis=3, graine=42, metrique="exactitude"):
#|     """Validation croisée k-plis ; fabrique est une fonction qui crée un modèle neuf.
#|
#|     metrique : "exactitude" (classification), "r2" ou "eqm" (régression).
#|     Renvoie {"scores": [...], "moyenne": ..., "ecart_type": ...}.
#|     """
#|     if not appelable(fabrique):
#|         lever ErreurType("fabrique doit être une fonction qui renvoie un nouveau modèle")
#|     _verifier_x(x)
#|     _verifier_y(y, longueur(x))
#|     if type(plis) != type(1) or plis < 2:
#|         lever ErreurValeur("plis doit être un entier supérieur ou égal à 2")
#|     if plis > longueur(x):
#|         lever ErreurValeur("plis ne peut pas dépasser le nombre d'exemples")
#|     if metrique != "exactitude" and metrique != "r2" and metrique != "eqm":
#|         lever ErreurValeur("metrique doit valoir « exactitude », « r2 » ou « eqm »")
#|     indices = _melanger_indices(longueur(x), graine)
#|     n = longueur(x)
#|     nombre_test = n - n // plis
#|     scores = []
#|     pour pli dans intervalle(plis):
#|         debut = pli * (n // plis)
#|         fin = debut + (n // plis) + (1 si pli < n - plis * (n // plis) sinon 0)
#|         indices_test = {}
#|         pour position dans intervalle(debut, fin):
#|             indices_test[indices[position]] = Vrai
#|         xa = []
#|         ya = []
#|         xt = []
#|         yt = []
#|         pour i dans intervalle(n):
#|             si i dans indices_test:
#|                 xt.ajouter(x[i][:])
#|                 yt.ajouter(y[i])
#|             sinon:
#|                 xa.ajouter(x[i][:])
#|                 ya.ajouter(y[i])
#|         modele = fabrique()
#|         modele.ajuster(xa, ya)
#|         predictions = modele.predire(xt)
#|         si metrique == "exactitude":
#|             scores.ajouter(exactitude_score(yt, predictions))
#|         sinonsi metrique == "r2":
#|             scores.ajouter(r2_score(yt, predictions))
#|         sinon:
#|             scores.ajouter(erreur_quadratique_moyenne(yt, predictions))
#|     retourner {"scores": scores, "moyenne": _moyenne(scores), "ecart_type": _ecart_type(scores)}
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
