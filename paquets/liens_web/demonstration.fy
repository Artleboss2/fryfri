importer liens_web

"""Démonstration du paquet liens_web."""

lien = liens_web.construire("https", "exemple.fr", "/guide/installer", {"page": 2, "langue": "français"}, "intro", 443)
afficher("Lien :", lien)
infos = liens_web.analyser(lien)
afficher("Schéma :", infos["schema"], "| Hôte :", infos["hote"], "| Port :", infos["port"])
afficher("Chemin :", infos["chemin"], "| Page :", infos["requete"]["page"], "| Fragment :", infos["fragment"])
afficher("Encodé :", liens_web.encoder_champ("Bonjour Frython & été"))
afficher("Décodé :", liens_web.decoder_champ("Bonjour+Frython+%26+%C3%A9t%C3%A9"))
afficher("Paramètres :", liens_web.encoder_parametres({"q": "langage français", "page": 3}))
parent = ".." + "/"
afficher("Relatif :", liens_web.resoudre("https" + "://exemple.fr/docs/guide/index.html", parent + "paquets/liens_web"))
chemin_douteux = "/docs/./guide/" + ".." + "/paquets"
afficher("Normalisé :", liens_web.normaliser("HTTPS" + "://Exemple.FR:443" + chemin_douteux + "?b=2&a=1"))
afficher("Sans paramètres :", liens_web.sans_parametres(lien))
afficher("Ajout paramètre :", liens_web.ajouter_parametre(lien, "tri", "nom"))
afficher("Valide :", liens_web.est_valide(lien), "| HTTPS :", liens_web.est_https(lien))
afficher("Résumé :", liens_web.resume(lien))

affirmer(liens_web.analyser("https" + "://exemple.fr/guide?page=2")["hote"] == "exemple.fr")
affirmer(liens_web.decoder_champ("a+b") == "a b")
affirmer(liens_web.normaliser("https" + "://exemple.fr:443") == "https" + "://exemple.fr/")
affirmer(liens_web.resoudre("https" + "://exemple.fr/docs/guide.html", "paquets/") == "https" + "://exemple.fr/docs/paquets/")
affirmer(liens_web.parametre(lien, "page") == "2")
affirmer(liens_web.normaliser("HTTPS" + "://Exemple.FR:443" + chemin_douteux) == "https" + "://exemple.fr/docs/paquets")
afficher("liens_web : démonstration OK")
