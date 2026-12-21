importer configuration

"""Démonstration du paquet configuration."""

texte = """
# Configuration de l'application
application = Frython
version = 2.4.0

[serveur]
hote = localhost
port = 8080
tls = oui
delai = 1.5
modules = donnees_json, texte_yaml, videos

[journal]
niveau = information ; commentaire de fin de ligne
fichier = "journaux/trace.txt"
actif = true
"""

donnees = configuration.analyser(texte)
afficher("Sections :", configuration.sections(donnees))
afficher("Application :", configuration.obtenir(donnees, "", "application"))
afficher("Hôte :", configuration.obtenir(donnees, "serveur", "hote"))
afficher("Port :", configuration.obtenir_entier(donnees, "serveur", "port"))
afficher("TLS :", configuration.obtenir_booleen(donnees, "serveur", "tls"))
afficher("Délai :", configuration.obtenir_decimal(donnees, "serveur", "delai"))
afficher("Modules :", configuration.obtenir_liste(donnees, "serveur", "modules"))
afficher("Niveau :", configuration.obtenir(donnees, "journal", "niveau"))
afficher("Inconnu :", configuration.obtenir(donnees, "serveur", "absent", "valeur par défaut"))

donnees["serveur"]["port"] = 9090
donnees["journal"]["actif"] = Faux
produit = configuration.vers_ini(donnees)
afficher("--- INI produit ---")
afficher(produit)

relu = configuration.analyser(produit)
afficher("Aller-retour :", configuration.obtenir_entier(relu, "serveur", "port"), configuration.obtenir_booleen(relu, "journal", "actif"))

fusion = configuration.fusionner(donnees, {"serveur": {"hote": "exemple.local"}, "avance": {"mode": "strict"}})
afficher("Fusion hôte :", configuration.obtenir(fusion, "serveur", "hote"))
afficher("Fusion port conservé :", configuration.obtenir_entier(fusion, "serveur", "port"))
afficher("Valide :", configuration.valider("[a]\nx = 1\n"))
afficher("Invalide :", configuration.valider("[a\nx = 1\n"))

essayer:
    configuration.obtenir_entier(donnees, "serveur", "hote")
sauf ErreurValeur comme erreur:
    afficher("Erreur détectée :", erreur)
