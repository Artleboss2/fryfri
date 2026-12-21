importer texte_yaml

"""Démonstration du paquet texte_yaml."""

document = """
# Configuration d'un projet
nom: "Frython"
version: 2
stable: true
description: Langage natif en français
serveur:
  hote: localhost
  port: 8080
  options: [debug, journal, couleurs]
modules:
  - nom: donnees_json
    actif: true
  - nom: texte_yaml
    actif: true
"""

donnees = texte_yaml.analyser(document)
afficher("Nom :", donnees["nom"])
afficher("Version :", donnees["version"], "| Stable :", donnees["stable"])
afficher("Hôte :", donnees["serveur"]["hote"], "| Port :", donnees["serveur"]["port"])
afficher("Options :", donnees["serveur"]["options"])
afficher("Premier module :", donnees["modules"][0]["nom"])

texte = texte_yaml.vers_yaml(donnees)
afficher("--- YAML produit ---")
afficher(texte)

relu = texte_yaml.analyser(texte)
afficher("Aller-retour identique :", relu["serveur"]["port"] == 8080 et relu["modules"][1]["nom"] == "texte_yaml")
afficher("Valide :", texte_yaml.valider("a: 1\nb: [x, y]\n"))
invalide = """a: 1
  b: 2
"""
afficher("Invalide :", texte_yaml.valider(invalide))

essayer:
    texte_yaml.analyser(invalide)
sauf ErreurValeur comme erreur:
    afficher("Erreur détectée :", erreur)
