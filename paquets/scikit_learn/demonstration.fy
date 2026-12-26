importer scikit_learn

"""Démonstration du paquet scikit_learn (non officiel, écrit par Artleboss2)."""

x = [
    [0.0, 0.0], [0.2, 0.1], [0.1, 0.3], [0.3, 0.2], [0.0, 0.4], [0.4, 0.0],
    [1.0, 1.0], [0.8, 0.9], [0.9, 0.7], [0.7, 0.8], [1.0, 0.6], [0.6, 1.0],
]
y = ["A", "A", "A", "A", "A", "A", "B", "B", "B", "B", "B", "B"]

partage = scikit_learn.diviser_apprentissage_test(x, y, 0.25, 42, Vrai)
afficher("Partage :", longueur(partage["x_apprentissage"]), "apprentissage,", longueur(partage["x_test"]), "test")
affirmer(longueur(partage["x_apprentissage"]) == 8 et longueur(partage["x_test"]) == 4)
affirmer(longueur(partage["x_apprentissage"][0]) == 2)

normaliseur = scikit_learn.Normaliseur()
normalises = normaliseur.ajuster_transformer(x)
colonne = [ligne[0] pour ligne dans normalises]
total_colonne = 0.0
carres_colonne = 0.0
pour valeur dans colonne:
    total_colonne += valeur
    carres_colonne += valeur * valeur
moyenne_colonne = total_colonne / longueur(colonne)
ecart_colonne = (carres_colonne / longueur(colonne) - moyenne_colonne * moyenne_colonne) ** 0.5
afficher("Moyenne de la première colonne normalisée :", moyenne_colonne, "écart-type :", ecart_colonne)
affirmer(absolu(moyenne_colonne) < 1e-9)
affirmer(absolu(ecart_colonne - 1.0) < 1e-9)

knn = scikit_learn.KPlusProchesVoisins(3)
knn.ajuster(partage["x_apprentissage"], partage["y_apprentissage"])
afficher("KNN exactitude test :", knn.score(partage["x_test"], partage["y_test"]))
afficher("KNN prédictions :", knn.predire([[0.05, 0.05], [0.95, 0.9]]))
affirmer(knn.score(partage["x_test"], partage["y_test"]) >= 0.66)
affirmer(knn.predire([[0.05, 0.05], [0.95, 0.9]]) == ["A", "B"])

arbre = scikit_learn.ArbreDecision(profondeur_max=4)
arbre.ajuster(x, y)
afficher("Arbre exactitude :", arbre.score(x, y), "profondeur :", arbre.profondeur())
affirmer(arbre.score(x, y) == 1.0)
affirmer(arbre.profondeur() >= 1)
affirmer(arbre.predire([[0.0, 0.1], [0.9, 0.8]]) == ["A", "B"])

foret = scikit_learn.ForetAleatoire(n_arbres=7, profondeur_max=4, graine=42)
foret.ajuster(x, y)
afficher("Forêt exactitude :", foret.score(x, y), "prédictions :", foret.predire([[0.1, 0.1], [0.8, 0.9]]))
affirmer(foret.score(x, y) >= 0.9)
affirmer(foret.predire([[0.1, 0.1], [0.8, 0.9]]) == ["A", "B"])

bayes = scikit_learn.NaifBayesMultinomial(1.0)
bayes.ajuster([[3.0, 1.0, 0.0], [2.0, 2.0, 0.0], [0.0, 1.0, 3.0], [0.0, 0.0, 4.0]], ["sport", "sport", "cuisine", "cuisine"])
afficher("Bayes prédictions :", bayes.predire([[2.0, 2.0, 0.0], [0.0, 1.0, 3.0]]))
affirmer(bayes.predire([[2.0, 2.0, 0.0], [0.0, 1.0, 3.0]]) == ["sport", "cuisine"])

xs = [[1.0], [2.0], [3.0], [4.0], [5.0], [6.0]]
ys = [3.0, 5.0, 7.0, 9.0, 11.0, 13.0]
droite = scikit_learn.RegressionLineaire()
droite.ajuster(xs, ys)
afficher("Droite : pente", droite.coefficients[0], "ordonnée", droite.ordonnee, "R²", droite.score(xs, ys))
affirmer(absolu(droite.coefficients[0] - 2.0) < 1e-9)
affirmer(absolu(droite.ordonnee - 1.0) < 1e-9)
affirmer(absolu(droite.score(xs, ys) - 1.0) < 1e-9)
affirmer(absolu(droite.predire([[10.0]])[0] - 21.0) < 1e-9)

logistique = scikit_learn.RegressionLogistique(0.5, 400, 42)
logistique.ajuster(x, y)
afficher("Logistique exactitude :", logistique.score(x, y))
affirmer(logistique.score(x, y) == 1.0)
probabilites = logistique.probabilites([[0.1, 0.1]])
afficher("Logistique probabilités :", probabilites[0])
affirmer(absolu(probabilites[0][0] + probabilites[0][1] - 1.0) < 1e-9)
affirmer(logistique.predire([[0.1, 0.1], [0.9, 0.9]]) == ["A", "B"])

kmeans = scikit_learn.KMeans(2, 100, 42)
kmeans.ajuster([[0.0, 0.0], [0.1, 0.0], [10.0, 10.0], [10.1, 10.1]])
afficher("KMeans affectations :", kmeans.etiquettes_, "inertie :", kmeans.inertie)
affirmer(kmeans.etiquettes_ == [0, 0, 1, 1])
affirmer(kmeans.inertie < 0.05)
affirmer(kmeans.predire([[9.9, 10.0], [0.05, 0.05]]) == [1, 0])

pipeline = scikit_learn.Pipeline([scikit_learn.Normaliseur(), scikit_learn.KPlusProchesVoisins(3)])
pipeline.ajuster(x, y)
afficher("Pipeline exactitude :", pipeline.score(x, y))
affirmer(pipeline.score(x, y) == 1.0)
affirmer(pipeline.predire([[0.05, 0.2], [0.85, 0.9]]) == ["A", "B"])

reelles = ["A", "B", "A", "B"]
predites = ["A", "A", "A", "B"]
afficher("Exactitude :", scikit_learn.exactitude_score(reelles, predites))
afficher("Précision A :", scikit_learn.precision_score(reelles, predites, "A"))
afficher("Rappel A :", scikit_learn.rappel_score(reelles, predites, "A"))
afficher("F1 A :", scikit_learn.f1_score(reelles, predites, "A"))
afficher("F1 macro :", scikit_learn.f1_score(reelles, predites, Rien, "macro"))
afficher("F1 micro :", scikit_learn.f1_score(reelles, predites, Rien, "micro"))
afficher("Matrice de confusion :", scikit_learn.matrice_confusion(reelles, predites))
affirmer(scikit_learn.exactitude_score(reelles, predites) == 0.75)
affirmer(absolu(scikit_learn.precision_score(reelles, predites, "A") - 2.0 / 3.0) < 1e-9)
affirmer(absolu(scikit_learn.rappel_score(reelles, predites, "A") - 1.0) < 1e-9)
affirmer(absolu(scikit_learn.f1_score(reelles, predites, "A") - 0.8) < 1e-9)
affirmer(scikit_learn.f1_score(reelles, predites, Rien, "micro") == 0.75)
confusion = scikit_learn.matrice_confusion(reelles, predites)
affirmer(confusion["A"]["A"] == 2 et confusion["B"]["A"] == 1 et confusion["B"]["B"] == 1)
affirmer(absolu(scikit_learn.erreur_quadratique_moyenne([1.0, 2.0, 3.0], [1.0, 2.0, 4.0]) - 1.0 / 3.0) < 1e-9)

croisee = scikit_learn.valider_croisee(lambda: scikit_learn.ArbreDecision(4), x, y, 3, 42)
afficher("Validation croisée (arbre) :", croisee["scores"], "moyenne", croisee["moyenne"])
affirmer(croisee["moyenne"] == 1.0)
croisee_reg = scikit_learn.valider_croisee(lambda: scikit_learn.RegressionLineaire(), xs, ys, 3, 42, "r2")
afficher("Validation croisée (régression) :", croisee_reg["scores"], "moyenne", croisee_reg["moyenne"])
affirmer(croisee_reg["moyenne"] > 0.99)
afficher("scikit_learn : démonstration OK")
