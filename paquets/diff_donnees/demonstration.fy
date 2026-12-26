importer diff_donnees

ancien = {"nom": "Ada", "age": 36, "langues": ["français", "anglais"], "adresse": {"ville": "Paris", "code": "75001"}, "obsolete": Vrai}
nouveau = {"nom": "Ada", "age": 37, "langues": ["français", "anglais", "frython"], "adresse": {"ville": "Lyon", "pays": "France"}}
rapport = diff_donnees.comparer(ancien, nouveau)
affirmer(non rapport["identique"])
affirmer(rapport["changes"]["age"] == {"ancien": 36, "nouveau": 37})
affirmer(rapport["changes"]["adresse.ville"] == {"ancien": "Paris", "nouveau": "Lyon"})
affirmer(rapport["ajoutes"]["langues[2]"] == "frython")
affirmer(rapport["ajoutes"]["adresse.pays"] == "France")
affirmer(rapport["retires"]["obsolete"] == Vrai)
affirmer(rapport["retires"]["adresse.code"] == "75001")
affirmer(rapport["nombre"] == 6)
reconstruit = diff_donnees.appliquer_correctif(ancien, rapport)
affirmer(reconstruit == nouveau)
affirmer(ancien["age"] == 36)
affirmer(diff_donnees.comparer(ancien, ancien)["identique"])
affirmer(diff_donnees.comparer([1, 2], [1, 2, 3])["ajoutes"]["[2]"] == 3)
affirmer(diff_donnees.comparer([1, 2, 3], [1, 2])["retires"]["[2]"] == 3)
affirmer(diff_donnees.comparer("a", "a")["nombre"] == 0)
affirmer(diff_donnees.comparer("a", "b")["changes"][""] == {"ancien": "a", "nouveau": "b"})
affirmer(diff_donnees.comparer({}, {})["identique"])
s = diff_donnees.similarite({"a": 1, "b": 2}, {"a": 1, "b": 3})
affirmer(s == 0.5)
affirmer(diff_donnees.similarite([1, 2], [1, 2]) == 1.0)
affirmer(diff_donnees.similarite([], []) == 1.0)
affirmer(diff_donnees.similarite({"a": 1}, {"b": 2}) < 0.1)
petit = diff_donnees.comparer({"x": [1, 2]}, {"x": [1, 5]})
corrige = diff_donnees.appliquer_correctif({"x": [1, 2]}, petit)
affirmer(corrige["x"] == [1, 5])
affirmer(diff_donnees.comparer(corrige, {"x": [1, 5]})["identique"])
grand_a = {}
grand_b = {}
pour i dans intervalle(200):
    grand_a["cle" + chaine(i)] = i
    grand_b["cle" + chaine(i)] = i + (1 si i % 10 == 0 sinon 0)
r = diff_donnees.comparer(grand_a, grand_b)
affirmer(r["nombre"] == 20)
affirmer(diff_donnees.appliquer_correctif(grand_a, r) == grand_b)
afficher("diff_donnees :", rapport["nombre"], "différences, similarité", arrondir(s, 2))
