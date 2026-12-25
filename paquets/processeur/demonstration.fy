importer processeur

"""Démonstration du paquet processeur."""

# Somme des entiers de 1 à 10
programme = [
    ("copier", "rcx", 10),
    ("copier", "rax", 0),
    ("ajouter", "rax", "rcx"),
    ("soustraire", "rcx", 1),
    ("comparer", "rcx", 0),
    ("sauter_si_different", 2),
    ("arreter",)
]
machine = processeur.Processeur()
machine.charger(programme)
pas = machine.lancer()
afficher("Somme 1..10 :", machine.lire_registre("rax"), "en", pas, "pas")
afficher("État final :", machine.etat()["drapeaux"], "rip =", machine.lire_registre("rip"))

# Mémoire et opérandes indirectes
machine2 = processeur.Processeur()
machine2.charger([
    ("copier", "rax", 99),
    ("enregistrer", 500, "rax"),
    ("copier", "rax", 0),
    ("charger", "rax", 500),
    ("copier", "rbx", 600),
    ("copier", "rdx", 7),
    ("mov", "[rbx]", "rdx"),
    ("copier", "rsi", "[rbx]"),
    ("arreter",)
])
machine2.lancer()
afficher("Mémoire[500] :", machine2.lire_memoire(500), "| rax =", machine2.lire_registre("rax"), "| rsi =", machine2.lire_registre("rsi"))

# Pile, appel de sous-programme et retour
machine3 = processeur.Processeur()
machine3.charger([
    ("copier", "rax", 7),
    ("empiler", "rax"),
    ("copier", "rax", 0),
    ("depiler", "rbx"),
    ("comparer", "rbx", 7),
    ("sauter_si_egal", 7),
    ("arreter",),
    ("appeler", 9),
    ("arreter",),
    ("ajouter", "rbx", "rbx"),
    ("retourner",)
])
machine3.lancer()
afficher("Après appel : rbx =", machine3.lire_registre("rbx"), "| rsp =", machine3.lire_registre("rsp"))

# Division et boucle avec saut inconditionnel
machine4 = processeur.Processeur()
machine4.charger([
    ("copier", "rax", 100),
    ("diviser", "rax", 7),
    ("reste", "rax", 7),
    ("sauter", 5),
    ("copier", "rax", 999),
    ("arreter",)
])
machine4.lancer()
afficher("100 // 7 % 7 :", machine4.lire_registre("rax"))

affirmer(machine.lire_registre("rax") == 55)
affirmer(pas == 43)
affirmer(machine.lire_registre("rcx") == 0)
affirmer(machine.lire_drapeau("zero") == Vrai)
affirmer(machine2.lire_memoire(500) == 99)
affirmer(machine2.lire_registre("rax") == 99)
affirmer(machine2.lire_memoire(600) == 7)
affirmer(machine2.lire_registre("rsi") == 7)
affirmer(machine3.lire_registre("rbx") == 14)
affirmer(machine3.lire_registre("rsp") == 1024)
affirmer(machine4.lire_registre("rax") == 0)
erreur = Faux
essayer:
    machine5 = processeur.Processeur()
    machine5.charger([("copier", "rax", 1), ("diviser", "rax", 0), ("arreter",)])
    machine5.lancer()
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
erreur = Faux
essayer:
    machine6 = processeur.Processeur()
    machine6.charger([("sauter", 3)])
    machine6.lancer()
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
afficher("processeur : démonstration OK")
