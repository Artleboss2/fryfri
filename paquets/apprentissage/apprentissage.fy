#@@FRYFRI:PAQUET apprentissage@@
# ==========================================================================
# FRYFRI — paquet « apprentissage »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/apprentissage/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer apprentissage » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_apprentissage():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "apprentissage")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "apprentissage.fy")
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

installer_apprentissage()
afficher("Paquet « apprentissage » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER apprentissage.fy@@
#| """Paquet apprentissage : classification, régression et regroupement.
#|
#| Inspiré de scikit-learn, écrit en Frython pur. Aucune dépendance externe :
#| k plus proches voisins, k-moyennes, régression linéaire, matrice de confusion
#| et mesures de qualité.
#|
#| Utilisation :
#|     importer apprentissage
#|     etiquette = apprentissage.classer_knn([[1, 1], [8, 8]], ["A", "B"], [1, 2], 1)
#| """
#|
#|
#| def _est_nombre(valeur):
#|     retourner type(valeur) == type(1) ou type(valeur) == type(1.0)
#|
#|
#| def _verifier_nombre(valeur, nom):
#|     si non _est_nombre(valeur):
#|         lever ErreurType(nom + " doit être un nombre")
#|
#|
#| def _verifier_points(points):
#|     si type(points) != type([]) or longueur(points) == 0:
#|         lever ErreurValeur("la liste de points ne peut pas être vide")
#|     premier = points[0]
#|     si type(premier) != type([]) or longueur(premier) == 0:
#|         lever ErreurValeur("chaque point doit être une liste non vide de nombres")
#|     dimension = longueur(premier)
#|     pour i dans intervalle(longueur(points)):
#|         point = points[i]
#|         si type(point) != type([]) or longueur(point) != dimension:
#|             lever ErreurValeur("tous les points doivent avoir la même dimension (" + chaine(dimension) + ")")
#|         pour j dans intervalle(dimension):
#|             _verifier_nombre(point[j], "points[" + chaine(i) + "][" + chaine(j) + "]")
#|     retourner dimension
#|
#|
#| def _verifier_requete(requete, dimension):
#|     si type(requete) != type([]) or longueur(requete) != dimension:
#|         lever ErreurValeur("la requête doit être une liste de " + chaine(dimension) + " nombres")
#|     pour i dans intervalle(dimension):
#|         _verifier_nombre(requete[i], "requete[" + chaine(i) + "]")
#|
#|
#| def _verifier_exemples(exemples, etiquettes):
#|     dimension = _verifier_points(exemples)
#|     si type(etiquettes) != type([]) or longueur(etiquettes) != longueur(exemples):
#|         lever ErreurValeur("etiquettes et exemples doivent avoir la même longueur")
#|     retourner dimension
#|
#|
#| def _verifier_cibles(cibles, nombre):
#|     si type(cibles) != type([]) or longueur(cibles) != nombre:
#|         lever ErreurValeur("cibles et exemples doivent avoir la même longueur")
#|     pour i dans intervalle(nombre):
#|         _verifier_nombre(cibles[i], "cibles[" + chaine(i) + "]")
#|
#|
#| def _verifier_etiquettes(reelles, predites):
#|     si type(reelles) != type([]) or type(predites) != type([]):
#|         lever ErreurType("reelles et predites doivent être des listes")
#|     si longueur(reelles) != longueur(predites):
#|         lever ErreurValeur("reelles et predites doivent avoir la même longueur")
#|     si longueur(reelles) == 0:
#|         lever ErreurValeur("les listes d'étiquettes ne peuvent pas être vides")
#|
#|
#| def distance_euclidienne(a, b):
#|     """Distance euclidienne entre deux points de même dimension."""
#|     si type(a) != type([]) or type(b) != type([]) or longueur(a) != longueur(b) or longueur(a) == 0:
#|         lever ErreurValeur("deux points de même dimension non nulle sont attendus")
#|     total = 0.0
#|     pour i dans intervalle(longueur(a)):
#|         _verifier_nombre(a[i], "a[" + chaine(i) + "]")
#|         _verifier_nombre(b[i], "b[" + chaine(i) + "]")
#|         difference = a[i] - b[i]
#|         total += difference * difference
#|     retourner total ** 0.5
#|
#|
#| def distance_manhattan(a, b):
#|     """Distance de Manhattan entre deux points de même dimension."""
#|     si type(a) != type([]) or type(b) != type([]) or longueur(a) != longueur(b) or longueur(a) == 0:
#|         lever ErreurValeur("deux points de même dimension non nulle sont attendus")
#|     total = 0.0
#|     pour i dans intervalle(longueur(a)):
#|         _verifier_nombre(a[i], "a[" + chaine(i) + "]")
#|         _verifier_nombre(b[i], "b[" + chaine(i) + "]")
#|         total += absolu(a[i] - b[i])
#|     retourner total
#|
#|
#| def _distance_nommee(a, b, metrique):
#|     si metrique == "euclidienne":
#|         retourner distance_euclidienne(a, b)
#|     si metrique == "manhattan":
#|         retourner distance_manhattan(a, b)
#|     lever ErreurValeur("métrique inconnue : « " + chaine(metrique) + " » (euclidienne ou manhattan)")
#|
#|
#| def plus_proches_voisins(exemples, etiquettes, requete, k=3, metrique="euclidienne"):
#|     """Renvoie les k voisins les plus proches, triés par distance croissante."""
#|     dimension = _verifier_exemples(exemples, etiquettes)
#|     _verifier_requete(requete, dimension)
#|     si type(k) != type(1) ou k < 1:
#|         lever ErreurValeur("k doit être un entier strictement positif")
#|     resultats = []
#|     pour i dans intervalle(longueur(exemples)):
#|         distance = _distance_nommee(exemples[i], requete, metrique)
#|         resultats.ajouter({"etiquette": etiquettes[i], "distance": distance, "indice": i})
#|     resultats = trier(resultats, key=lambda voisin: voisin["distance"])
#|     limite = k
#|     si limite > longueur(resultats):
#|         limite = longueur(resultats)
#|     retenus = []
#|     pour i dans intervalle(limite):
#|         retenus.ajouter(resultats[i])
#|     retourner retenus
#|
#|
#| def classer_knn(exemples, etiquettes, requete, k=3, metrique="euclidienne"):
#|     """Classe une requête par vote majoritaire parmi les k plus proches voisins."""
#|     voisins = plus_proches_voisins(exemples, etiquettes, requete, k, metrique)
#|     comptes = {}
#|     meilleures_distances = {}
#|     pour voisin dans voisins:
#|         etiquette = voisin["etiquette"]
#|         comptes[etiquette] = comptes.obtenir(etiquette, 0) + 1
#|         si non (etiquette dans meilleures_distances) ou voisin["distance"] < meilleures_distances[etiquette]:
#|             meilleures_distances[etiquette] = voisin["distance"]
#|     meilleure = Rien
#|     meilleur_compte = -1
#|     meilleure_distance = Rien
#|     pour etiquette dans comptes.cles():
#|         compte = comptes[etiquette]
#|         distance = meilleures_distances[etiquette]
#|         si compte > meilleur_compte ou (compte == meilleur_compte et distance < meilleure_distance):
#|             meilleure = etiquette
#|             meilleur_compte = compte
#|             meilleure_distance = distance
#|     retourner meilleure
#|
#|
#| def regression_knn(exemples, cibles, requete, k=3, metrique="euclidienne"):
#|     """Prédit une valeur numérique : moyenne des cibles des k plus proches voisins."""
#|     dimension = _verifier_points(exemples)
#|     _verifier_cibles(cibles, longueur(exemples))
#|     _verifier_requete(requete, dimension)
#|     si type(k) != type(1) ou k < 1:
#|         lever ErreurValeur("k doit être un entier strictement positif")
#|     resultats = []
#|     pour i dans intervalle(longueur(exemples)):
#|         distance = _distance_nommee(exemples[i], requete, metrique)
#|         resultats.ajouter({"distance": distance, "indice": i})
#|     resultats = trier(resultats, key=lambda voisin: voisin["distance"])
#|     limite = k
#|     si limite > longueur(resultats):
#|         limite = longueur(resultats)
#|     total = 0.0
#|     pour i dans intervalle(limite):
#|         total += cibles[resultats[i]["indice"]]
#|     retourner total / limite
#|
#|
#| def centroides(points, k, iterations_max=100):
#|     """Regroupe des points en k classes par l'algorithme des k-moyennes."""
#|     dimension = _verifier_points(points)
#|     si type(k) != type(1) or k < 1:
#|         lever ErreurValeur("k doit être un entier strictement positif")
#|     if k > longueur(points):
#|         lever ErreurValeur("k ne peut pas dépasser le nombre de points")
#|     si type(iterations_max) != type(1) ou iterations_max < 1:
#|         lever ErreurValeur("iterations_max doit être un entier strictement positif")
#|     centres = [points[0].copier()]
#|     tantque longueur(centres) < k:
#|         meilleur_indice = -1
#|         meilleure_distance = -1.0
#|         pour i dans intervalle(longueur(points)):
#|             distance_minimale = Rien
#|             pour centre dans centres:
#|                 distance = distance_euclidienne(points[i], centre)
#|                 si distance_minimale == Rien ou distance < distance_minimale:
#|                     distance_minimale = distance
#|             si distance_minimale > meilleure_distance:
#|                 meilleure_distance = distance_minimale
#|                 meilleur_indice = i
#|         centres.ajouter(points[meilleur_indice].copier())
#|     affectations = []
#|     pour i dans intervalle(longueur(points)):
#|         affectations.ajouter(-1)
#|     iterations = 0
#|     stable = Faux
#|     tantque non stable et iterations < iterations_max:
#|         iterations += 1
#|         nouvelles = []
#|         pour i dans intervalle(longueur(points)):
#|             meilleur = 0
#|             meilleure_distance = distance_euclidienne(points[i], centres[0])
#|             pour c dans intervalle(1, k):
#|                 distance = distance_euclidienne(points[i], centres[c])
#|                 si distance < meilleure_distance:
#|                     meilleure_distance = distance
#|                     meilleur = c
#|             nouvelles.ajouter(meilleur)
#|         si nouvelles == affectations:
#|             stable = Vrai
#|         sinon:
#|             affectations = nouvelles
#|             pour c dans intervalle(k):
#|                 sommes = []
#|                 pour j dans intervalle(dimension):
#|                     sommes.ajouter(0.0)
#|                 compte = 0
#|                 pour i dans intervalle(longueur(points)):
#|                     si affectations[i] == c:
#|                         compte += 1
#|                         pour j dans intervalle(dimension):
#|                             sommes[j] += points[i][j]
#|                 si compte > 0:
#|                     centre = []
#|                     pour j dans intervalle(dimension):
#|                         centre.ajouter(sommes[j] / compte)
#|                     centres[c] = centre
#|     retourner {"centroides": centres, "affectations": affectations, "iterations": iterations}
#|
#|
#| def entrainer_lineaire(xs, ys):
#|     """Ajuste une droite y = pente·x + ordonnee par moindres carrés."""
#|     si type(xs) != type([]) or type(ys) != type([]):
#|         lever ErreurType("xs et ys doivent être des listes")
#|     si longueur(xs) != longueur(ys):
#|         lever ErreurValeur("xs et ys doivent avoir la même longueur")
#|     si longueur(xs) < 2:
#|         lever ErreurValeur("il faut au moins deux points")
#|     for i dans intervalle(longueur(xs)):
#|         _verifier_nombre(xs[i], "xs[" + chaine(i) + "]")
#|         _verifier_nombre(ys[i], "ys[" + chaine(i) + "]")
#|     n = longueur(xs)
#|     moyenne_x = somme(xs) / n
#|     moyenne_y = somme(ys) / n
#|     numerateur = 0.0
#|     denominateur = 0.0
#|     pour i dans intervalle(n):
#|         dx = xs[i] - moyenne_x
#|         numerateur += dx * (ys[i] - moyenne_y)
#|         denominateur += dx * dx
#|     si denominateur == 0:
#|         lever ErreurValeur("impossible d'ajuster une droite : valeurs de x identiques")
#|     pente = numerateur / denominateur
#|     ordonnee = moyenne_y - pente * moyenne_x
#|     retourner {"pente": pente, "ordonnee": ordonnee}
#|
#|
#| def predire_lineaire(modele, x):
#|     """Prédit y = pente·x + ordonnee à partir d'un modèle linéaire."""
#|     si type(modele) != type({}) ou non ("pente" dans modele) ou non ("ordonnee" dans modele):
#|         lever ErreurValeur("le modèle doit contenir « pente » et « ordonnee »")
#|     _verifier_nombre(x, "x")
#|     _verifier_nombre(modele["pente"], "pente")
#|     _verifier_nombre(modele["ordonnee"], "ordonnee")
#|     retourner modele["pente"] * x + modele["ordonnee"]
#|
#|
#| def erreur_quadratique_moyenne(reelles, predites):
#|     """Erreur quadratique moyenne entre valeurs réelles et valeurs prédites."""
#|     si type(reelles) != type([]) or type(predites) != type([]):
#|         lever ErreurType("reelles et predites doivent être des listes")
#|     si longueur(reelles) != longueur(predites):
#|         lever ErreurValeur("reelles et predites doivent avoir la même longueur")
#|     si longueur(reelles) == 0:
#|         lever ErreurValeur("les listes ne peuvent pas être vides")
#|     total = 0.0
#|     pour i dans intervalle(longueur(reelles)):
#|         _verifier_nombre(reelles[i], "reelles[" + chaine(i) + "]")
#|         _verifier_nombre(predites[i], "predites[" + chaine(i) + "]")
#|         difference = reelles[i] - predites[i]
#|         total += difference * difference
#|     retourner total / longueur(reelles)
#|
#|
#| def matrice_confusion(reelles, predites, etiquettes=Rien):
#|     """Compte les paires (vraie étiquette, étiquette prédite)."""
#|     _verifier_etiquettes(reelles, predites)
#|     vues = {}
#|     si etiquettes != Rien:
#|         si type(etiquettes) != type([]):
#|             lever ErreurType("etiquettes doit être une liste")
#|         pour etiquette dans etiquettes:
#|             vues[etiquette] = Vrai
#|     pour etiquette dans reelles:
#|         vues[etiquette] = Vrai
#|     pour etiquette dans predites:
#|         vues[etiquette] = Vrai
#|     liste_etiquettes = trier(vues.cles())
#|     resultat = {}
#|     pour vraie dans liste_etiquettes:
#|         ligne = {}
#|         pour predite dans liste_etiquettes:
#|             ligne[predite] = 0
#|         resultat[vraie] = ligne
#|     pour i dans intervalle(longueur(reelles)):
#|         resultat[reelles[i]][predites[i]] += 1
#|     retourner resultat
#|
#|
#| def exactitude(reelles, predites):
#|     """Proportion de prédictions exactes."""
#|     _verifier_etiquettes(reelles, predites)
#|     correctes = 0
#|     pour i dans intervalle(longueur(reelles)):
#|         si reelles[i] == predites[i]:
#|             correctes += 1
#|     retourner correctes / longueur(reelles)
#|
#|
#| def precision_rappel(reelles, predites, etiquette):
#|     """Précision, rappel et F1 pour une étiquette donnée."""
#|     _verifier_etiquettes(reelles, predites)
#|     vrais_positifs = 0
#|     faux_positifs = 0
#|     faux_negatifs = 0
#|     pour i dans intervalle(longueur(reelles)):
#|         si reelles[i] == etiquette et predites[i] == etiquette:
#|             vrais_positifs += 1
#|         sinonsi reelles[i] != etiquette et predites[i] == etiquette:
#|             faux_positifs += 1
#|         sinonsi reelles[i] == etiquette et predites[i] != etiquette:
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
#| def normaliser_colonnes(points):
#|     """Centre et réduit chaque colonne (moyenne 0, écart-type 1)."""
#|     dimension = _verifier_points(points)
#|     n = longueur(points)
#|     colonnes = []
#|     pour j dans intervalle(dimension):
#|         colonne = []
#|         pour i dans intervalle(n):
#|             colonne.ajouter(points[i][j])
#|         moyenne = somme(colonne) / n
#|         total = 0.0
#|         pour valeur dans colonne:
#|             ecart = valeur - moyenne
#|             total += ecart * ecart
#|         ecart_type_colonne = (total / n) ** 0.5
#|         normalisee = []
#|         pour valeur dans colonne:
#|             si ecart_type_colonne == 0:
#|                 normalisee.ajouter(0.0)
#|             sinon:
#|                 normalisee.ajouter((valeur - moyenne) / ecart_type_colonne)
#|         colonnes.ajouter(normalisee)
#|     resultat = []
#|     pour i dans intervalle(n):
#|         ligne = []
#|         pour j dans intervalle(dimension):
#|             ligne.ajouter(colonnes[j][i])
#|         resultat.ajouter(ligne)
#|     retourner resultat
#|
#|
#| def diviser_train_test(exemples, etiquettes, proportion_test=0.2, graine=42):
#|     """Mélange les données et les sépare en entraînement et test."""
#|     _verifier_exemples(exemples, etiquettes)
#|     _verifier_nombre(proportion_test, "proportion_test")
#|     si proportion_test <= 0 ou proportion_test >= 1:
#|         lever ErreurValeur("proportion_test doit être strictement comprise entre 0 et 1")
#|     si type(graine) != type(1):
#|         lever ErreurType("graine doit être un entier")
#|     n = longueur(exemples)
#|     si n < 2:
#|         lever ErreurValeur("il faut au moins deux exemples")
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
#|     nombre_test = entier(n * proportion_test + 0.5)
#|     si nombre_test < 1:
#|         nombre_test = 1
#|     si nombre_test >= n:
#|         nombre_test = n - 1
#|     exemples_train = []
#|     etiquettes_train = []
#|     exemples_test = []
#|     etiquettes_test = []
#|     pour position dans intervalle(n):
#|         indice = indices[position]
#|         si position < n - nombre_test:
#|             exemples_train.ajouter(exemples[indice])
#|             etiquettes_train.ajouter(etiquettes[indice])
#|         sinon:
#|             exemples_test.ajouter(exemples[indice])
#|             etiquettes_test.ajouter(etiquettes[indice])
#|     retourner {
#|         "entrainement": {"exemples": exemples_train, "etiquettes": etiquettes_train},
#|         "test": {"exemples": exemples_test, "etiquettes": etiquettes_test}
#|     }
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
