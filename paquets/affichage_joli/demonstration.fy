importer affichage_joli

affirmer(affichage_joli.joli([1, 2, 3]) == "[1, 2, 3]")
affirmer(affichage_joli.joli((1,)) == "(1,)")
affirmer(affichage_joli.joli({"b": 2, "a": 1}, 80, 2, Rien, Vrai) == '{"a": 1, "b": 2}')
affirmer(affichage_joli.joli("a\nb") == '"a\\nb"')
affirmer(affichage_joli.joli(Rien) == "Rien")
affirmer(affichage_joli.joli(Vrai) == "Vrai")
affirmer(affichage_joli.joli({"x": [1, 2]}) == '{"x": [1, 2]}')
donnees = {"nom": "Frython", "versions": [3, 5, 0], "details": {"rapide": Vrai, "libre": Vrai}, "liste": intervalle(12)}
texte = affichage_joli.joli(donnees, 30)
affirmer("\n" dans texte)
affirmer("Frython" dans texte)
affirmer(texte.compter("\n") > 3)
compact = affichage_joli.joli(donnees, 30, 2, Rien, Faux, Vrai)
affirmer(compact == affichage_joli.joli(donnees, 500))
limite = affichage_joli.joli({"a": [1, 2, 3, 4, 5]}, 80, 2, 1)
affirmer("[...]" dans limite)
affirmer(affichage_joli.joli([]) == "[]")
affirmer(affichage_joli.joli({}) == "{}")
affirmer(affichage_joli.joli((1, 2)) == "(1, 2)")
affirmer(affichage_joli.formater([1, 2], largeur=80) == "[1, 2]")
essayer:
    affichage_joli.joli([], 2)
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
grand = {"clés": []}
pour i dans intervalle(8):
    grand["clés"].ajouter({"indice": i, "valeurs": [i, i * 2, i * 3, i * 4]})
sortie = affichage_joli.joli(grand, 50, 2, Rien, Vrai)
affirmer(sortie.compter("\n") > 3)
afficher("affichage_joli :", sortie.compter("\n"), "lignes pour", longueur(grand["clés"]), "entrées")
