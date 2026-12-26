importer automate_mots

a = automate_mots.Automate(["he", "she", "his", "hers"])
trouves = a.chercher("ushers")
affirmer(longueur(trouves) == 3)
noms = []
pour m dans trouves:
    noms.ajouter(m[2])
affirmer("she" dans noms)
affirmer("he" dans noms)
affirmer("hers" dans noms)
affirmer(non ("his" dans noms))
affirmer(a.contient("ushers"))
affirmer(non a.contient("xyz"))
affirmer(a.compter("ushers") == 3)
affirmer(a.premier("ushers")[0] == 1)
affirmer(a.premier("xyz") == Rien)
b = automate_mots.Automate({"chat": "félin", "chien": "canin", "ch": "préfixe"})
r = b.chercher("le chat et le chien")
affirmer(longueur(r) == 4)
affirmer(r[0][0] == 3)
affirmer(r[0][2] == "ch")
affirmer(r[0][3] == "préfixe")
affirmer(b.remplacer("le chat et le chien", "animal") == "le animal et le animal")
affirmer(b.remplacer("chat", lambda motif, valeur: "[" + valeur + "]") == "[félin]")
affirmer(b.remplacer("ch", "X") == "X")
c = automate_mots.Automate(["aa", "a"])
affirmer(c.compter("aaaa", Vrai) == 7)
affirmer(c.compter("aaaa", Faux) == 2)
affirmer(c.remplacer("aaaa", "b") == "bb")
d = automate_mots.Automate()
d.ajouter("mot", 1)
d.ajouter("mot", 2)
affirmer(d.taille() == 1)
affirmer(d.chercher("un mot")[0][3] == 2)
affirmer(automate_mots.rechercher("abcabc", ["ab", "bc"])[0][2] == "ab")
affirmer(automate_mots.compter_occurrences("abcabc", ["ab", "bc"]) == 4)
grand = automate_mots.Automate()
pour i dans intervalle(500):
    grand.ajouter("mot" + chaine(i) + ";")
texte = "mot12; mot499; mot498; mot0;"
affirmer(longueur(grand.chercher(texte)) == 4)
affirmer(grand.remplacer(texte, "X") == "X X X X")
essayer:
    automate_mots.Automate([""])
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
essayer:
    a.ajouter(12)
    affirmer(Faux)
sauf ErreurType:
    affirmer(Vrai)
afficher("automate_mots :", longueur(trouves), "correspondances dans ushers,", grand.taille(), "motifs")
