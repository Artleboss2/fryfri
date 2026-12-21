"""Paquet d'exemple de la communauté Frython.

Fonctions simples et sans dépendance, utilisées pour montrer la structure
attendue d'un paquet : source/__init__.fy, README.md et demonstration.fy.
"""


def saluer(nom="monde"):
    """Renvoie un message de bienvenue."""
    retourner f"Bonjour {nom} !"


def moyenne(valeurs):
    """Calcule la moyenne d'une liste non vide, sinon renvoie 0."""
    si longueur(valeurs) == 0:
        retourner 0
    retourner somme(valeurs) / longueur(valeurs)
