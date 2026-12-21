importer structures

p = structures.Pile()
p.empiler(1)
p.empiler(2)
affirmer(p.depiler() == 2)
f = structures.File()
f.enfiler("a")
affirmer(f.defiler() == "a")
lc = structures.ListeChainee()
lc.ajouter(2)
lc.ajouter(1)
affirmer(lc.vers_liste() == [1, 2])
afficher("structures :", p.taille() + f.taille() + lc.longueur())
