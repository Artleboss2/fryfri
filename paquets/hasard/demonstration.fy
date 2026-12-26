importer hasard

g = hasard.Generateur(42)
h = hasard.Generateur(42)
affirmer(g.entier(1, 6) == h.entier(1, 6))
affirmer(g.flottant() == h.flottant())
a = hasard.Generateur("bonjour")
b = hasard.Generateur("bonjour")
c = hasard.Generateur("bonsoir")
suite_a = []
suite_c = []
pour i dans intervalle(5):
    suite_a.ajouter(a.entier(0, 1000000))
    suite_c.ajouter(c.entier(0, 1000000))
suite_b = []
pour i dans intervalle(5):
    suite_b.ajouter(b.entier(0, 1000000))
affirmer(suite_a == suite_b)
affirmer(suite_a != suite_c)
pour i dans intervalle(1000):
    x = g.entier(10, 20)
    affirmer(x >= 10 et x <= 20)
    f = g.flottant()
    affirmer(f >= 0.0 et f < 1.0)
base = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
melange = base.copier()
g.melanger(melange)
affirmer(trier(melange) == base)
affirmer(melange != base)
ech = g.echantillon(base, 5)
affirmer(longueur(ech) == 5)
affirmer(longueur(ensemble(ech)) == 5)
pour valeur_ech dans ech:
    affirmer(valeur_ech >= 1 et valeur_ech <= 10)
poids = [0, 0, 1]
pour i dans intervalle(20):
    affirmer(g.choix_poids(["a", "b", "c"], poids) == "c")
z = g.gaussienne(10.0, 2.0)
affirmer(type(z) == type(1.0))
affirmer(longueur(g.octets(16)) == 16)
affirmer(g.bits(0) == 0)
affirmer(g.probabilite(0.0) == Faux)
affirmer(g.probabilite(1.0))
g2 = hasard.Generateur(7)
g2.graine(7)
affirmer(g2.suivant() == hasard.Generateur(7).suivant())
e = hasard.Generateur(1)
affirmer(longueur(e.echantillon([1, 2, 3], 0)) == 0)
essayer:
    g.entier(5, 2)
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
hasard.graine(123)
affirmer(hasard.entier(1, 1) == 1)
affirmer(hasard.choix(["x"]) == "x")
afficher("hasard :", g.entier(1, 100), suite_a[0], z)
