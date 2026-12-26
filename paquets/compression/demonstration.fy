importer compression

textes = ["", "a", "bonjour", "abcabcabcabcabcabc", "aaaaaaaaaaaaaaaaaaaa", "Frython est rapide. Frython est français. Frython est libre."]
pour texte dans textes:
    jetons = compression.compresser(texte)
    affirmer(compression.decompresser(jetons) == texte)
texte_long = "le paquet compression compresse le texte répétitif. "
portion = ""
pour i dans intervalle(20):
    portion += texte_long
jetons = compression.compresser(portion)
affirmer(compression.decompresser(jetons) == portion)
affirmer(longueur(jetons) < longueur(portion) // 3)
stats = compression.compter_jetons(jetons)
affirmer(stats["repetitions"] > 0)
affirmer(stats["litteraux"] + stats["repetitions"] == longueur(jetons))
affirmer(compression.taux_compression(portion, jetons) < 0.5)
affirmer(compression.taux_compression("", []) == 0.0)
rle = compression.compresser_rle("aaabbbcccccd")
affirmer(rle == [[3, "a"], [3, "b"], [5, "c"], [1, "d"]])
affirmer(compression.decompresser_rle(rle) == "aaabbbcccccd")
affirmer(compression.decompresser_rle(compression.compresser_rle("éééàà")) == "éééàà")
affirmer(compression.compresser_rle("") == [])
essayer:
    compression.decompresser([(0, 3)])
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
essayer:
    compression.decompresser([(9, 3)])
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
affirmer(compression.decompresser(compression.compresser("aaaaa", 4, 10, 100)) == "aaaaa")
afficher("compression :", longueur(portion), "→", longueur(jetons), "jetons,", compression.taux_compression(portion, jetons))
