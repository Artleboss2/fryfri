importer donnees_json

"""Démonstration du paquet donnees_json."""

texte = '{"nom": "Alice", "age": 30, "scores": [12, 15.5, 18], "actif": true, "adresse": null}'
donnees = donnees_json.analyser(texte)
afficher("Nom :", donnees["nom"])
afficher("Âge :", donnees["age"])
afficher("Scores :", donnees["scores"])
afficher("Actif :", donnees["actif"], "| Adresse :", donnees["adresse"])

joli = donnees_json.formater(donnees)
afficher("--- JSON indenté ---")
afficher(joli)

compact = donnees_json.vers_texte(donnees)
afficher("--- JSON compact ---")
afficher(compact)

retour = donnees_json.analyser(joli)
afficher("Aller-retour identique :", retour["nom"] == "Alice" et retour["scores"] == [12, 15.5, 18])

afficher("Valide :", donnees_json.valider('{"a": [1, 2, 3]}'))
afficher("Invalide :", donnees_json.valider('{"a": 1,}'))

echappe = donnees_json.analyser('"Ligne 1\\nLigne 2 \\"citée\\" \\u0041"')
afficher("Chaîne échappée :", echappe)

essayer:
    donnees_json.analyser("[1, 2")
sauf ErreurValeur comme erreur:
    afficher("Erreur détectée :", erreur)
