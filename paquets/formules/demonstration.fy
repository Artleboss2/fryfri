importer formules

affirmer(formules.calculer("1 + 2 * 3") == 7)
affirmer(formules.calculer("(1 + 2) * 3") == 9)
affirmer(formules.calculer("2 ^ 3 ^ 2") == 512)
affirmer(formules.calculer("-2 ^ 2") == -4)
affirmer(formules.calculer("2 * -3") == -6)
affirmer(formules.calculer("10 % 3") == 1)
affirmer(formules.calculer("--5") == 5)
affirmer(formules.calculer("1 < 2 et 3 >= 3"))
affirmer(formules.calculer("non (1 > 2)"))
affirmer(formules.calculer("2 == 2") == Vrai)
affirmer(formules.calculer("2 != 3") == Vrai)
f = formules.preparer("2 * pi * rayon + sin(0)")
affirmer(f.variables == ["rayon"])
affirmer(absolu(f.calculer({"rayon": 3}) - 18.84955592153876) < 1e-12)
affirmer(absolu(f.calculer({"rayon": 1}) - 6.283185307179586) < 1e-12)
affirmer(formules.calculer("sqrt(16) + abs(-2) + plancher(2.9) + plafond(2.1)") == 11)
affirmer(formules.calculer("minimum(3, 1, 2)") == 1)
affirmer(formules.calculer("maximum(3, 1, 2)") == 3)
affirmer(formules.calculer("pow(2, 10)") == 1024)
affirmer(formules.calculer("hypot(3, 4)") == 5.0)
affirmer(formules.calculer("arrondir(2.6)") == 3)
affirmer(formules.calculer("log10(1000)") == 3.0)
affirmer(formules.calculer("exp(0) + cos(0) + tan(0)") == 2.0)
affirmer(formules.calculer("x * y + 1", {"x": 3, "y": 4}) == 13)
g = formules.preparer("2 * 3 + x * 10")
affirmer(g.variables == ["x"])
affirmer(g.calculer({"x": 2}) == 26)
essayer:
    formules.calculer("1 / 0")
    affirmer(Faux)
sauf ErreurDivisionZero:
    affirmer(Vrai)
essayer:
    formules.calculer("x + 1")
    affirmer(Faux)
sauf ErreurNom comme e:
    affirmer("x" dans e.message)
essayer:
    formules.preparer("inconnue(2)")
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("inconnue" dans e.message)
essayer:
    formules.preparer("(1 + 2")
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
essayer:
    formules.preparer("1 + $")
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
somme = 0.0
h = formules.preparer("a * x + b")
pour i dans intervalle(1000):
    somme += h.calculer({"a": 2, "x": i, "b": 1})
affirmer(somme == 1000000.0)
afficher("formules :", f.calculer({"rayon": 2}), formules.calculer("(3 + 4) * 2"))
