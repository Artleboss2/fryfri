importer texte_toml

texte = "# configuration\n titre = \"Frython\"\nversion = \"3.5\"\nactif = true\nport = 8080\nratio = 0.75\nhexa = 0xFF\nliste = [1, 2, 3,]\n\n[serveur]\nhote = \"localhost\"\noptions = { tls = false, essais = 3 }\n\n[[equipes]]\nnom = \"rouge\"\n[[equipes]]\nnom = \"bleue\"\n"
donnees = texte_toml.analyser(texte)
affirmer(donnees["titre"] == "Frython")
affirmer(donnees["actif"] == Vrai)
affirmer(donnees["port"] == 8080)
affirmer(donnees["ratio"] == 0.75)
affirmer(donnees["hexa"] == 255)
affirmer(donnees["liste"] == [1, 2, 3])
affirmer(donnees["serveur"]["options"]["essais"] == 3)
affirmer(non donnees["serveur"]["options"]["tls"])
affirmer(longueur(donnees["equipes"]) == 2)
affirmer(donnees["equipes"][1]["nom"] == "bleue")
complique = texte_toml.analyser("a.b.c = 7\nmultiligne = \"\"\"ligne1\nligne2\"\"\"\nesc = \"a\\tb\\u0041\"\nlitteral = 'dossier:\\test'\ndate = 2026-12-26\n")
affirmer(complique["a"]["b"]["c"] == 7)
affirmer(complique["multiligne"] == "ligne1\nligne2")
affirmer(complique["esc"] == "a\tbA")
affirmer(complique["litteral"] == "dossier:\\test")
affirmer(complique["date"] == "2026-12-26")
sortie = texte_toml.formater(donnees)
relu = texte_toml.analyser(sortie)
affirmer(relu["serveur"]["hote"] == "localhost")
affirmer(relu["equipes"][0]["nom"] == "rouge")
affirmer(relu["equipes"][1]["nom"] == "bleue")
affirmer(relu["ratio"] == 0.75)
essayer:
    texte_toml.analyser("x = 1\nx = 2\n")
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("ligne 2" dans e.message)
essayer:
    texte_toml.analyser("x = \n")
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("ligne 1" dans e.message)
afficher("texte_toml :", donnees["titre"], longueur(donnees["equipes"]), "équipes")
