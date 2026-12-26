importer motifs_noms

affirmer(motifs_noms.correspond("rapport.txt", "*.txt"))
affirmer(non motifs_noms.correspond("rapport.txt", "*.fy"))
affirmer(motifs_noms.correspond("a.txt", "?.txt"))
affirmer(non motifs_noms.correspond("ab.txt", "?.txt"))
affirmer(motifs_noms.correspond("chat", "ch[aeiou]t"))
affirmer(non motifs_noms.correspond("chxt", "ch[aeiou]t"))
affirmer(motifs_noms.correspond("chxt", "ch[!aeiou]t"))
affirmer(non motifs_noms.correspond("chat", "ch[!aeiou]t"))
affirmer(motifs_noms.correspond("note12.log", "note[0-9][0-9].log"))
affirmer(non motifs_noms.correspond("note1x.log", "note[0-9][0-9].log"))
affirmer(motifs_noms.correspond("README.MD", "readme.md", Vrai))
affirmer(non motifs_noms.correspond("README.MD", "readme.md"))
m = motifs_noms.preparer("*.py")
affirmer(m.correspond("main.py"))
affirmer(m.correspond(".py"))
affirmer(non m.correspond("main.pyc"))
affirmer(m.insensible == Faux)
noms = ["a.py", "b.txt", "c.py", "d.pyi", "e.PY"]
affirmer(motifs_noms.filtrer(noms, "*.py") == ["a.py", "c.py"])
affirmer(motifs_noms.filtrer(noms, "*.py", Vrai) == ["a.py", "c.py", "e.PY"])
affirmer(motifs_noms.compter(noms, "*.py") == 2)
affirmer(motifs_noms.premier(noms, "*.py") == "a.py")
affirmer(motifs_noms.premier(noms, "*.doc") == Rien)
affirmer(motifs_noms.valide("a[0-9]*.log"))
affirmer(motifs_noms.est_valide("a[0-9]*.log"))
affirmer(non motifs_noms.valide("a[0-9"))
affirmer(non motifs_noms.valide("a[]"))
affirmer(motifs_noms.correspond("", "*"))
affirmer(motifs_noms.correspond("abc", "*b*"))
affirmer(non motifs_noms.correspond("abc", "*z*"))
affirmer(motifs_noms.correspond("abc", "a**c"))
affirmer(motifs_noms.correspond("abc", "a*c"))
affirmer(non motifs_noms.correspond("abc", "a*d"))
affirmer(motifs_noms.correspond("-", "[a-]"))
affirmer(motifs_noms.correspond("a", "[a-]"))
affirmer(non motifs_noms.correspond("b", "[a-]"))
essayer:
    motifs_noms.correspond("a", "[abc")
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
essayer:
    motifs_noms.filtrer([1, 2], "*")
    affirmer(Faux)
sauf ErreurType:
    affirmer(Vrai)
essayer:
    motifs_noms.correspond(42, "*")
    affirmer(Faux)
sauf ErreurType:
    affirmer(Vrai)
longs = []
pour i dans intervalle(2000):
    longs.ajouter("fichier_" + chaine(i) + ".txt")
affirmer(motifs_noms.compter(longs, "fichier_1*.txt") == 1111)
afficher("motifs_noms :", motifs_noms.compter(noms, "*.py"), "noms .py,", motifs_noms.correspond("archive.tar.gz", "*.tar.?z"), "motif long")
