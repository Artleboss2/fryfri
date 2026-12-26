importer diff_texte

a = "bonjour le monde\nligne deux\nligne trois"
b = "bonjour le monde\nligne modifiée\nligne trois"
ops = diff_texte.difference(a, b)
affirmer(longueur(ops) > 0)
res = diff_texte.resume(a, b)
affirmer(res["modifie"])
affirmer(res["ajouts"] == 1 et res["suppressions"] == 1)
affirmer(diff_texte.similarite("abc", "abc") == 1.0)
affirmer(diff_texte.plus_longue_sous_sequence("bonjour", "bonsoir") == ["b", "o", "n", "o", "r"])
unifie = diff_texte.format_unifie(a, b, 1, "avant.txt", "apres.txt")
affirmer(unifie.commencer_par("--- avant.txt"))
affirmer("@@ -" dans unifie)
mots = diff_texte.resume("le chat dort", "le chien dort", "mots")
affirmer(mots["modifie"])
afficher("diff_texte :", res["similarite"], mots["ajouts"])
