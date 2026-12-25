importer arguments_cli

"""Démonstration du paquet arguments_cli."""

specification = {
    "sortie": {"alias": "-s", "defaut": "resultat.txt", "description": "Fichier de sortie", "valeur": "CHEMIN"},
    "nombre": {"alias": "-n", "type": "entier", "defaut": 10, "description": "Nombre de lignes"},
    "verbeux": {"alias": "-v", "drapeau": Vrai, "description": "Afficher les détails"},
    "format": {"alias": [], "choix": ["texte", "json"], "defaut": "texte", "description": "Format de sortie"},
    "etiquette": {"alias": "-e", "multiple": Vrai, "description": "Étiquette à ajouter", "valeur": "MOT"}
}

ligne = '--sortie "mon document.txt" -n 5 --verbeux --format=json -e urgent -e client data.csv'
jetons = arguments_cli.decouper_ligne(ligne)
afficher("Jetons :", jetons)
resultat = arguments_cli.analyser(jetons, specification, 1)
afficher("Sortie :", resultat["sortie"])
afficher("Nombre :", resultat["nombre"], "| Verbeux :", resultat["verbeux"], "| Format :", resultat["format"])
afficher("Étiquettes :", resultat["etiquette"], "| Positionnels :", resultat["positionnels"])
afficher(arguments_cli.formater_aide(specification, "Traite un jeu de données.", "traiter"))

defauts = arguments_cli.analyser([], specification)
afficher("Par défaut :", defauts["sortie"], defauts["nombre"], defauts["verbeux"], defauts["format"], defauts["etiquette"])
avec_fin = arguments_cli.analyser(["--", "--litteral", "-x"], specification)
afficher("Après -- :", avec_fin["positionnels"])

affirmer(resultat["sortie"] == "mon document.txt")
affirmer(resultat["nombre"] == 5)
affirmer(resultat["verbeux"] == Vrai)
affirmer(resultat["format"] == "json")
affirmer(resultat["etiquette"] == ["urgent", "client"])
affirmer(resultat["positionnels"] == ["data.csv"])
affirmer(defauts["sortie"] == "resultat.txt" et defauts["nombre"] == 10)
affirmer(avec_fin["positionnels"] == ["--litteral", "-x"])
erreur = Faux
essayer:
    arguments_cli.analyser(["--inconnue"], specification)
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
erreur = Faux
essayer:
    arguments_cli.analyser(["--format", "xml"], specification)
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
afficher("arguments_cli : démonstration OK")
