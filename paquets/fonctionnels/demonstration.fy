importer fonctionnels

affirmer(fonctionnels.reduire(lambda a, b: a + b, [1, 2, 3, 4]) == 10)
affirmer(fonctionnels.reduire(lambda a, b: a * b, [2, 3, 4], 10) == 240)
ajouter = fonctionnels.partielle(lambda a, b, c=0: a + b + c, 10, c=5)
affirmer(ajouter(2) == 17)
double = lambda x: x * 2
carre = lambda x: x * x
affirmer(fonctionnels.composer(carre, double)(3) == 36)
affirmer(fonctionnels.composer()(7) == 7)
affirmer(fonctionnels.pipe(3, double, carre, lambda x: x + 1) == 37)
affirmer(fonctionnels.appliquer(carre, [1, 2, 3]) == [1, 4, 9])
groupes = fonctionnels.grouper_par(lambda mot: longueur(mot), ["a", "bb", "cc", "ddd"])
affirmer(groupes[2] == ["bb", "cc"])
affirmer(fonctionnels.compter_par(lambda x: x % 2, [1, 2, 3, 4, 5]) == {1: 3, 0: 2})
affirmer(fonctionnels.indexer_par(lambda x: x[0], ["ab", "ac", "bd"]) == {"a": "ac", "b": "bd"})
affirmer(fonctionnels.uniques_par(lambda x: x[0], ["ab", "ac", "bd"]) == ["ab", "bd"])
affirmer(fonctionnels.complement(lambda x: x > 2)(1))
affirmer(fonctionnels.appliquer_paires(lambda c, v: c + chaine(v), {"a": 1, "b": 2}) == {"a": "a1", "b": "b2"})
affirmer(fonctionnels.filtre_map(carre, lambda x: x % 2 == 0, [1, 2, 3, 4]) == [4, 16])
affirmer(fonctionnels.constant("ok")(1, 2) == "ok")
affirmer(fonctionnels.identite(42) == 42)
afficher("fonctionnels :", groupes[2], fonctionnels.pipe([1, 2, 3], lambda l: fonctionnels.reduire(lambda a, b: a + b, l)))
