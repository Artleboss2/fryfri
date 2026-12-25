importer requetes_sql

"""Démonstration du paquet requetes_sql."""

afficher("Création :", requetes_sql.construire_creation("clients", {"id": "INTEGER PRIMARY KEY", "nom": "TEXT NOT NULL", "ville": "TEXT", "solde": "REAL DEFAULT 0"}))
afficher("Insertion :", requetes_sql.construire_insertion("clients", {"nom": "O'Neil", "ville": "Lyon", "solde": 12.5}))
afficher("Insertion multiple :", requetes_sql.construire_insertion("clients", [["Alice", "Paris"], ["Bob", "Lille"]], ["nom", "ville"]))
afficher("Sélection :", requetes_sql.construire_select("clients", ["nom", "ville"], {"ville": "Lyon", "solde": [10, 20]}, [("nom", "ASC")], 10, 0))
afficher("Distinct :", requetes_sql.construire_select("clients", "ville", distinct=Vrai))
afficher("Mise à jour :", requetes_sql.construire_mise_a_jour("clients", {"solde": 20}, {"nom": "O'Neil"}))
afficher("Suppression :", requetes_sql.construire_suppression("clients", {"id": 3}))
afficher("Paramétrée :", requetes_sql.parametrer("SELECT * FROM clients WHERE id = ? AND nom = ?", [7, "O'Neil"]))
afficher("Nommée :", requetes_sql.parametrer_nomme("SELECT * FROM clients WHERE ville = :ville AND actif = :actif", {"ville": "Lyon", "actif": Vrai}))
afficher("Conditions :", requetes_sql.conditions_sql({"a": Rien, "b": [1, 2]}))

affirmer(requetes_sql.formater_valeur("O'Neil") == "'O''Neil'")
affirmer(requetes_sql.formater_valeur(Rien) == "NULL")
affirmer(requetes_sql.formater_valeur(Vrai) == "TRUE")
affirmer(requetes_sql.entourer_identifiant("clients.nom") == '"clients"."nom"')
affirmer(requetes_sql.construire_select("t", ["a"], {"b": 1}) == 'SELECT "a" FROM "t" WHERE "b" = 1;')
affirmer(requetes_sql.parametrer("SELECT ?", ["x"]) == "SELECT 'x'")
affirmer(requetes_sql.parametrer_nomme("SELECT :a, ':b'", {"a": 1, "b": 2}) == "SELECT 1, ':b'")
afficher("requetes_sql : démonstration OK")
