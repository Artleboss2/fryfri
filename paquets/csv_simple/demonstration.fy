importer csv_simple

lignes = csv_simple.analyser_texte("nom,ville\nAlice,\"Montréal, QC\"\nBob,\"Québec\"\n")
affirmer(longueur(lignes) == 2)
affirmer(lignes[0]["ville"] == "Montréal, QC")
affirmer(csv_simple.vers_csv([["a", "b,c"], ["1", "2"]]) == "a,\"b,c\"\n1,2")
affirmer(csv_simple.dicts_vers_csv([{"nom": "Alice", "age": 30}], ["nom", "age"]) == "nom,age\nAlice,30")
afficher("csv_simple :", lignes[0]["nom"])
