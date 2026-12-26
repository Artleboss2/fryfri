"""Paquet cache_lru : cache en mémoire avec éviction du moins récemment utilisé.

Utilisation :
    importer cache_lru
    cache = cache_lru.CacheLRU(128)
    cache.ranger("cle", 42)
    afficher(cache.obtenir("cle"))
"""


class CacheLRU:
    """Cache LRU de capacité fixe.

    Les clés peuvent être des chaînes, des entiers ou tout objet hachable.
    L'ordre conserve les clés du moins récemment utilisé au plus récemment
    utilisé. Les statistiques comptent les succès, les manques, les évictions
    et les rangements.
    """

    def __init__(soi, capacite=128):
        si type(capacite) != type(0):
            lever ErreurType("la capacité du cache doit être un entier")
        si capacite <= 0:
            lever ErreurValeur(
                "la capacité du cache doit être strictement positive (reçu "
                + chaine(capacite)
                + ")"
            )
        soi.capacite = capacite
        soi.donnees = {}
        soi.ordre = []
        soi.succes = 0
        soi.manques = 0
        soi.evictions = 0
        soi.rangements = 0

    def _toucher(soi, cle):
        soi.ordre.retirer(cle)
        soi.ordre.ajouter(cle)

    def contient(soi, cle):
        """Vrai si la clé est présente, sans modifier les statistiques."""
        retourner cle dans soi.donnees

    def taille(soi):
        """Nombre d'entrées actuellement rangées."""
        retourner longueur(soi.donnees)

    def est_vide(soi):
        """Vrai si le cache ne contient aucune entrée."""
        retourner longueur(soi.donnees) == 0

    def obtenir(soi, cle):
        """Renvoie la valeur associée à la clé.

        Lève ErreurValeur si la clé est absente du cache.
        """
        si non soi.contient(cle):
            soi.manques += 1
            lever ErreurValeur("clé absente du cache : « " + chaine(cle) + " »")
        soi.succes += 1
        soi._toucher(cle)
        retourner soi.donnees[cle]

    def obtenir_ou(soi, cle, defaut=Rien):
        """Renvoie la valeur associée à la clé, ou defaut si elle est absente."""
        si non soi.contient(cle):
            soi.manques += 1
            retourner defaut
        soi.succes += 1
        soi._toucher(cle)
        retourner soi.donnees[cle]

    def ranger(soi, cle, valeur):
        """Range une valeur et la marque comme la plus récemment utilisée.

        Si le cache est plein, l'entrée la moins récemment utilisée est évincée.
        """
        soi.rangements += 1
        si soi.contient(cle):
            soi.donnees[cle] = valeur
            soi._toucher(cle)
            retourner
        si longueur(soi.donnees) >= soi.capacite:
            ancienne = soi.ordre.extraire(0)
            soi.donnees.extraire(ancienne)
            soi.evictions += 1
        soi.donnees[cle] = valeur
        soi.ordre.ajouter(cle)

    def retirer(soi, cle):
        """Retire la clé si elle existe et renvoie Vrai, sinon Faux."""
        si non soi.contient(cle):
            retourner Faux
        soi.donnees.extraire(cle)
        soi.ordre.retirer(cle)
        retourner Vrai

    def vider(soi):
        """Vide les entrées sans remettre les compteurs à zéro."""
        soi.donnees = {}
        soi.ordre = []

    def cles(soi):
        """Liste des clés, de la moins à la plus récemment utilisée."""
        retourner soi.ordre.copier()

    def statistiques(soi):
        """Dictionnaire des compteurs et du taux de succès."""
        total = soi.succes + soi.manques
        taux = 0.0
        si total > 0:
            taux = soi.succes / total
        retourner {
            "capacite": soi.capacite,
            "taille": longueur(soi.donnees),
            "succes": soi.succes,
            "manques": soi.manques,
            "evictions": soi.evictions,
            "rangements": soi.rangements,
            "taux_succes": taux,
        }

    def instantane(soi):
        """Liste de paires [cle, valeur], de la plus ancienne à la plus récente."""
        paires = []
        pour cle dans soi.ordre:
            paires.ajouter([cle, soi.donnees[cle]])
        retourner paires

    def __len__(soi):
        retourner longueur(soi.donnees)

    def __str__(soi):
        retourner (
            "CacheLRU("
            + chaine(longueur(soi.donnees))
            + "/"
            + chaine(soi.capacite)
            + ")"
        )


def memoise(fonction, capacite=128):
    """Renvoie une version mémorisée de fonction.

    Les arguments positionnels et nommés sont convertis en clé texte.
    Le cache est interne ; il n'est pas exposé par un attribut.
    """
    si non appelable(fonction):
        lever ErreurType("memoise attend une fonction appelable")
    cache = CacheLRU(capacite)

    def enveloppe(*args, **kwargs):
        cle = chaine(args) + "|" + chaine(kwargs)
        si cache.contient(cle):
            retourner cache.obtenir(cle)
        resultat = fonction(*args, **kwargs)
        cache.ranger(cle, resultat)
        retourner resultat

    retourner enveloppe
