importer pytorch

"""Démonstration du paquet pytorch (non officiel, écrit par Artleboss2)."""

a = pytorch.Tenseur([[1.0, 2.0], [3.0, 4.0]])
b = pytorch.Tenseur([[10.0], [20.0]])
produit = pytorch.produit_matriciel(a, b)
afficher("Produit matriciel :", pytorch.vers_liste(produit), "forme", pytorch.forme(produit))

# Gradient de moyenne(x²) : le gradient vaut x / 2.
x = pytorch.Tenseur([[2.0, -1.0], [4.0, 3.0]], Vrai)
carres = pytorch.multiplier(x, x)
perte = pytorch.moyenne(carres)
pytorch.retropropager(perte)
afficher("Perte moyenne(x²) :", perte["donnees"][0][0])
afficher("Gradient de x :", x["grad"])
affirmer(absolu(perte["donnees"][0][0] - 7.5) < 1e-9)
affirmer(absolu(x["grad"][0][0] - 1.0) < 1e-9)
affirmer(absolu(x["grad"][1][1] - 1.5) < 1e-9)
pytorch.retropropager(perte)
afficher("Après un second appel :", x["grad"])
affirmer(absolu(x["grad"][0][0] - 2.0) < 1e-9)
affirmer(absolu(x["grad"][1][1] - 3.0) < 1e-9)
pytorch.effacer_grad(x)
affirmer(x["grad"] == Rien)

# Gradient d'un produit matriciel avec biais.
x = pytorch.Tenseur([[1.0, 2.0]], Vrai)
poids = pytorch.Tenseur([[3.0], [-1.0]], Vrai)
biais = pytorch.Tenseur([[0.5]], Vrai)
sortie = pytorch.ajouter(pytorch.produit_matriciel(x, poids), biais)
perte = pytorch.somme(pytorch.relu(sortie))
pytorch.retropropager(perte)
afficher("Sortie :", pytorch.vers_liste(sortie), "gradient de x :", x["grad"])
afficher("Gradient du poids :", poids["grad"], "gradient du biais :", biais["grad"])
affirmer(pytorch.vers_liste(sortie)[0][0] == 1.5)
affirmer(x["grad"][0][0] == 3.0)
affirmer(poids["grad"][1][0] == 2.0)
affirmer(biais["grad"][0][0] == 1.0)

# Softmax et entropie croisée.
logits = pytorch.Tenseur([[2.0, 0.0], [0.0, 1.0]], Vrai)
probabilites = pytorch.softmax(logits)
afficher("Softmax :", pytorch.vers_liste(probabilites))
perte = pytorch.entropie_croisee(logits, [0, 1])
pytorch.retropropager(perte)
afficher("Entropie croisée :", perte["donnees"][0][0])
afficher("Gradient des logits :", logits["grad"])
affirmer(absolu(probabilites["donnees"][0][0] + probabilites["donnees"][0][1] - 1.0) < 1e-9)
affirmer(absolu(logits["grad"][0][0] + logits["grad"][0][1]) < 1e-9)
affirmer(absolu(logits["grad"][1][0] + logits["grad"][1][1]) < 1e-9)
affirmer(logits["grad"][0][0] < 0.0 et logits["grad"][1][1] < 0.0)

# Classification linéaire : points au-dessus ou en dessous de la diagonale.
entrees = [[0.0, 0.0], [0.2, 0.8], [0.8, 0.2], [1.0, 1.0], [0.1, 0.9], [0.9, 0.1]]
cibles = [0, 1, 1, 0, 1, 1]
reseau = pytorch.Sequence([
    pytorch.Lineaire(2, 3, graine=5),
    pytorch.ReLU(),
    pytorch.Lineaire(3, 2, graine=11),
])
resultat = pytorch.entrainer(reseau, entrees, cibles, 200, 0.3, 0.5)
afficher("Perte initiale :", resultat["pertes"][0], "perte finale :", resultat["pertes"][longueur(resultat["pertes"]) - 1])
afficher("Prédictions :", pytorch.predire(reseau, entrees))
afficher("Exactitude :", pytorch.exactitude(reseau, entrees, cibles))
affirmer(resultat["pertes"][longueur(resultat["pertes"]) - 1] < resultat["pertes"][0])
affirmer(pytorch.exactitude(reseau, entrees, cibles) >= 0.8)

# XOR avec un petit réseau à une couche cachée.
x_xor = [[0.0, 0.0], [0.0, 1.0], [1.0, 0.0], [1.0, 1.0]]
y_xor = [0, 1, 1, 0]
reseau_xor = pytorch.Sequence([
    pytorch.Lineaire(2, 8, graine=3),
    pytorch.ReLU(),
    pytorch.Lineaire(8, 2, graine=17),
])
pytorch.entrainer(reseau_xor, x_xor, y_xor, 600, 0.4, 0.9)
afficher("XOR, prédictions :", pytorch.predire(reseau_xor, x_xor))
afficher("XOR, exactitude :", pytorch.exactitude(reseau_xor, x_xor, y_xor))
affirmer(pytorch.exactitude(reseau_xor, x_xor, y_xor) == 1.0)

# Étiquettes texte.
encodage = pytorch.encoder_etiquettes(["chat", "chien", "chat"])
afficher("Étiquettes encodées :", encodage)
affirmer(encodage["indices"] == [0, 1, 0] et encodage["classes"] == ["chat", "chien"])
afficher("pytorch : démonstration OK")
