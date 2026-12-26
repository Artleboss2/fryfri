importer transformers

"""Démonstration du paquet transformers (non officiel, écrit par Artleboss2)."""

corpus = [
    "le chat dort sur le canapé",
    "le chien dort sur le tapis",
    "le chat mange dans la cuisine",
    "le chien joue dans le jardin",
    "la pomme est rouge et sucrée",
    "la poire est douce et juteuse",
    "le fruit est bon pour la santé",
    "le chat et le chien sont des animaux",
]

tokenizer = transformers.Tokenizer(90)
tokenizer.entrainer(corpus)
afficher("Taille du vocabulaire :", tokenizer.taille())
afficher("Fusions apprises :", longueur(tokenizer.fusions_apprises()))
jetons = tokenizer.tokeniser("le chat dort")
afficher("Jetons :", jetons)
identifiants = tokenizer.encoder("le chat dort", Vrai)
afficher("Identifiants :", identifiants)
afficher("Décodage :", tokenizer.decoder(identifiants))
affirmer(tokenizer.decoder(identifiants) == "le chat dort")
affirmer(identifiants[0] == 2 et identifiants[longueur(identifiants) - 1] == 3)
affirmer(tokenizer.taille() >= 8)
affirmer("dort" dans jetons ou "dort</w>" dans jetons)

positions = transformers.encodage_positionnel(5, 6)
afficher("Encodage positionnel (ligne 1) :", positions[1])
affirmer(longueur(positions) == 5 et longueur(positions[0]) == 6)
affirmer(absolu(positions[0][0]) < 1e-9 et absolu(positions[0][1] - 1.0) < 1e-9)

q = [[1.0, 0.0], [0.0, 1.0], [1.0, 1.0]]
k = [[1.0, 0.0], [0.0, 1.0], [1.0, 1.0]]
v = [[1.0, 2.0], [3.0, 4.0], [5.0, 6.0]]
poids = transformers.poids_attention(q, k)
afficher("Poids d'attention (ligne 0) :", poids[0])
affirmer(absolu(somme(poids[0]) - 1.0) < 1e-9)
affirmer(absolu(somme(poids[1]) - 1.0) < 1e-9)
masque = transformers.masque_causal(3)
poids_masques = transformers.poids_attention(q, k, masque)
afficher("Poids masqués (ligne 0) :", poids_masques[0])
affirmer(poids_masques[0][1] == 0.0 et poids_masques[0][2] == 0.0)
affirmer(poids_masques[1][2] == 0.0 et poids_masques[1][0] > 0.0)
sortie_attention = transformers.attention(q, k, v, masque)
afficher("Sortie de l'attention :", sortie_attention)
affirmer(longueur(sortie_attention) == 3 et longueur(sortie_attention[0]) == 2)
affirmer(absolu(sortie_attention[0][0] - 1.0) < 1e-9 et absolu(sortie_attention[0][1] - 2.0) < 1e-9)

normalise = transformers.normalisation_couche([[1.0, 2.0, 3.0], [2.0, 2.0, 2.0]])
afficher("Couche normalisée :", normalise)
affirmer(absolu(somme(normalise[0])) < 1e-9)
affirmer(absolu(normalise[1][0]) < 1e-9)

modele = transformers.ModeleTexte(tokenizer, 8, 2, 1, 42)
etats = modele.vecteurs("le chat dort")
afficher("Forme des états cachés :", longueur(etats), "×", longueur(etats[0]))
affirmer(longueur(etats[0]) == 8)
affirmer(longueur(etats) == longueur(modele.indices("le chat dort")))
vecteur = modele.representer("le chat dort")
afficher("Vecteur du texte :", longueur(vecteur), "valeurs")
affirmer(longueur(vecteur) == 8)
affirmer(absolu(modele.similarite("le chat dort", "le chat dort") - 1.0) < 1e-9)
proches = modele.proches("le chat dort", ["le chien joue", "la pomme est rouge", "le chat mange"])
afficher("Textes proches :", proches)
affirmer(longueur(proches) == 3 et proches[0][1] >= proches[1][1])

classeur = transformers.ClasseurTexte(modele, ["animal", "fruit"], 42)
textes = [
    "le chat dort sur le canapé",
    "le chien dort sur le tapis",
    "le chat mange dans la cuisine",
    "le chien joue dans le jardin",
    "la pomme est rouge et sucrée",
    "la poire est douce et juteuse",
    "le fruit est bon pour la santé",
]
etiquettes = ["animal", "animal", "animal", "animal", "fruit", "fruit", "fruit"]
resultat = classeur.entrainer(textes, etiquettes, 300, 0.5)
afficher("Perte initiale :", resultat["pertes"][0], "perte finale :", resultat["pertes"][longueur(resultat["pertes"]) - 1])
afficher("Prédiction « le chat joue » :", classeur.predire("le chat joue"))
afficher("Prédiction « la pomme est douce » :", classeur.predire("la pomme est douce"))
afficher("Exactitude :", classeur.exactitude(textes, etiquettes))
affirmer(classeur.exactitude(textes, etiquettes) == 1.0)
affirmer(classeur.predire("le chat joue") == "animal")
affirmer(classeur.predire("la pomme est douce") == "fruit")
afficher("transformers : démonstration OK")
