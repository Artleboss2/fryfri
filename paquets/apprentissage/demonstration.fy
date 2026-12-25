importer apprentissage

"""Démonstration du paquet apprentissage."""

exemples = [[1, 1], [1, 2], [2, 1], [8, 8], [8, 9], [9, 8]]
etiquettes = ["A", "A", "A", "B", "B", "B"]
afficher("Voisins de [2, 2] :", apprentissage.plus_proches_voisins(exemples, etiquettes, [2, 2], 3))
afficher("Classe de [2, 2] :", apprentissage.classer_knn(exemples, etiquettes, [2, 2], 3))
afficher("Classe de [7, 7] :", apprentissage.classer_knn(exemples, etiquettes, [7, 7], 3))
afficher("Distance euclidienne [0, 0] → [3, 4] :", apprentissage.distance_euclidienne([0, 0], [3, 4]))
afficher("Distance de Manhattan [0, 0] → [3, 4] :", apprentissage.distance_manhattan([0, 0], [3, 4]))
afficher("Régression kNN en 4 :", apprentissage.regression_knn([[1], [2], [3]], [2, 4, 6], [4], 2))

groupes = apprentissage.centroides([[0, 0], [0.1, 0.1], [10, 10], [10.1, 10.1]], 2)
afficher("K-moyennes : affectations =", groupes["affectations"], ", itérations =", groupes["iterations"])
afficher("Centroïdes :", groupes["centroides"])

modele = apprentissage.entrainer_lineaire([1, 2, 3], [3, 5, 7])
afficher("Régression linéaire :", modele, "→ prédiction en 4 :", apprentissage.predire_lineaire(modele, 4))
afficher("Erreur quadratique moyenne :", apprentissage.erreur_quadratique_moyenne([1, 2, 3], [1, 2, 4]))

reelles = ["A", "B", "A", "B"]
predites = ["A", "A", "A", "B"]
afficher("Matrice de confusion :", apprentissage.matrice_confusion(reelles, predites))
afficher("Exactitude :", apprentissage.exactitude(reelles, predites))
afficher("Précision/rappel (A) :", apprentissage.precision_rappel(reelles, predites, "A"))
afficher("Colonnes normalisées :", apprentissage.normaliser_colonnes([[1, 10], [2, 20], [3, 30]]))

donnees = [[i] for i dans intervalle(10)]
etiquettes_donnees = ["paire" si i % 2 == 0 sinon "impaire" pour i dans intervalle(10)]
partage = apprentissage.diviser_train_test(donnees, etiquettes_donnees, 0.2, 42)
afficher("Partage :", longueur(partage["entrainement"]["exemples"]), "entraînement,", longueur(partage["test"]["exemples"]), "test")

affirmer(apprentissage.distance_euclidienne([0, 0], [3, 4]) == 5.0)
affirmer(apprentissage.distance_manhattan([0, 0], [3, 4]) == 7)
affirmer(apprentissage.classer_knn(exemples, etiquettes, [2, 2], 3) == "A")
affirmer(apprentissage.classer_knn(exemples, etiquettes, [7, 7], 3) == "B")
affirmer(apprentissage.regression_knn([[1], [2], [3]], [2, 4, 6], [4], 2) == 5.0)
affirmer(groupes["affectations"] == [0, 0, 1, 1])
affirmer(absolu(groupes["centroides"][0][0] - 0.05) < 1e-9)
affirmer(absolu(modele["pente"] - 2) < 1e-9 et absolu(modele["ordonnee"] - 1) < 1e-9)
affirmer(apprentissage.predire_lineaire(modele, 4) == 9.0)
affirmer(apprentissage.erreur_quadratique_moyenne([1, 2, 3], [1, 2, 3]) == 0.0)
confusion = apprentissage.matrice_confusion(reelles, predites)
affirmer(confusion["A"]["A"] == 2 et confusion["B"]["A"] == 1 et confusion["B"]["B"] == 1)
affirmer(apprentissage.exactitude(reelles, predites) == 0.75)
mesures = apprentissage.precision_rappel(reelles, predites, "A")
affirmer(absolu(mesures["precision"] - 2 / 3) < 1e-9)
affirmer(absolu(mesures["rappel"] - 1.0) < 1e-9)
affirmer(absolu(mesures["f1"] - 0.8) < 1e-9)
normalisees = apprentissage.normaliser_colonnes([[1, 10], [2, 20], [3, 30]])
affirmer(absolu(normalisees[0][0] + normalisees[1][0] + normalisees[2][0]) < 1e-9)
affirmer(longueur(partage["test"]["exemples"]) == 2 et longueur(partage["entrainement"]["exemples"]) == 8)
afficher("apprentissage : démonstration OK")
