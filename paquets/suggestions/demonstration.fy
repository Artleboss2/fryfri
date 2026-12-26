importer suggestions

affirmer(suggestions.distance("chat", "chien") == 3)
affirmer(suggestions.distance("kitten", "sitting") == 3)
affirmer(suggestions.ratio("bonjour", "bonjour") == 1.0)
affirmer(suggestions.ratio("abc", "xyz") == 0.0)
mots = ["couleur", "couleurs", "calque", "doublure"]
proches = suggestions.proches("coulour", mots, 2, 40)
affirmer(longueur(proches) >= 1)
affirmer(proches[0]["terme"] == "couleur" ou proches[0]["terme"] == "couleurs")
m = suggestions.meilleur("coulour", mots)
affirmer(m != Rien)
affirmer(suggestions.vouliez_vous_dire("coulour", ["couleur"], 40).commencer_par("Vouliez-vous dire"))
affirmer(suggestions.vouliez_vous_dire("zzzz", ["couleur"], 80) == "")
affirmer(suggestions.meilleur("zzzz", [], 0) == Rien)
afficher("suggestions :", suggestions.vouliez_vous_dire("coulour", mots))
