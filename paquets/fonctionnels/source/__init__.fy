"""Paquet fonctionnels : réduction, composition et application partielle.

Inspiré de functools et toolz. Écrit en Frython pur ; les fonctions renvoyées
sont des fermetures légères, sans évaluation dynamique.

Utilisation :
    importer fonctionnels
    ajouter_dix = fonctionnels.partielle(lambda a, b: a + b, 10)
    afficher(ajouter_dix(5))
"""


def _verifier_appelable(fonction, nom="fonction"):
    si non appelable(fonction):
        lever ErreurType(nom + " doit être appelable")


def identite(valeur):
    """Renvoie la valeur sans modification."""
    retourner valeur


def constant(valeur):
    """Renvoie une fonction qui retourne toujours valeur."""
    def enveloppe(*args, **kwargs):
        retourner valeur
    retourner enveloppe


def reduire(fonction, elements, accumulateur=Rien):
    """Réduit un itérable de gauche à droite avec une fonction à deux arguments."""
    _verifier_appelable(fonction)
    elements = liste(elements)
    si longueur(elements) == 0:
        si accumulateur == Rien:
            lever ErreurType("reduire d'une séquence vide sans valeur initiale")
        retourner accumulateur
    if accumulateur == Rien:
        courant = elements[0]
        debut = 1
    sinon:
        courant = accumulateur
        debut = 0
    pour i dans intervalle(debut, longueur(elements)):
        courant = fonction(courant, elements[i])
    retourner courant


def partielle(fonction, *args_fixes, **kwargs_fixes):
    """Fixe des arguments positionnels et nommés d'une fonction."""
    _verifier_appelable(fonction)
    def enveloppe(*args, **kwargs):
        arguments = liste(args_fixes)
        pour valeur dans args:
            arguments.ajouter(valeur)
        options = {}
        pour cle dans kwargs_fixes:
            options[cle] = kwargs_fixes[cle]
        pour cle dans kwargs:
            options[cle] = kwargs[cle]
        retourner fonction(*arguments, **options)
    retourner enveloppe


def composer(*fonctions):
    """Compose des fonctions de droite à gauche : composer(f, g)(x) == f(g(x))."""
    pour f dans fonctions:
        _verifier_appelable(f)
    liste_fonctions = liste(fonctions)
    def enveloppe(*args, **kwargs):
        si longueur(liste_fonctions) == 0:
            si longueur(args) == 1 et longueur(kwargs) == 0:
                retourner args[0]
            lever ErreurType("composer sans fonction attend une seule valeur")
        resultat = liste_fonctions[longueur(liste_fonctions) - 1](*args, **kwargs)
        i = longueur(liste_fonctions) - 2
        tantque i >= 0:
            resultat = liste_fonctions[i](resultat)
            i -= 1
        retourner resultat
    retourner enveloppe


def pipe(valeur, *fonctions):
    """Applique les fonctions de gauche à droite à une valeur."""
    resultat = valeur
    pour fonction dans fonctions:
        _verifier_appelable(fonction)
        resultat = fonction(resultat)
    retourner resultat


def appliquer(fonction, elements):
    """Applique une fonction à chaque élément et renvoie une liste."""
    _verifier_appelable(fonction)
    resultat = []
    pour element dans elements:
        resultat.ajouter(fonction(element))
    retourner resultat


def grouper_par(cle, elements):
    """Regroupe les éléments dans un dictionnaire clé -> liste."""
    _verifier_appelable(cle)
    groupes = {}
    pour element dans elements:
        k = cle(element)
        si k dans groupes:
            groupes[k].ajouter(element)
        sinon:
            groupes[k] = [element]
    retourner groupes


def compter_par(cle, elements):
    """Compte les éléments par clé."""
    _verifier_appelable(cle)
    compteurs = {}
    pour element dans elements:
        k = cle(element)
        si k dans compteurs:
            compteurs[k] += 1
        sinon:
            compteurs[k] = 1
    retourner compteurs


def indexer_par(cle, elements):
    """Construit un dictionnaire clé -> élément ; le dernier élément gagne."""
    _verifier_appelable(cle)
    index = {}
    pour element dans elements:
        index[cle(element)] = element
    retourner index


def uniques_par(cle, elements):
    """Conserve le premier élément rencontré pour chaque clé."""
    _verifier_appelable(cle)
    vus = {}
    resultat = []
    pour element dans elements:
        k = cle(element)
        si non (k dans vus):
            vus[k] = Vrai
            resultat.ajouter(element)
    retourner resultat


def complement(predicat):
    """Renvoie la négation d'un prédicat."""
    _verifier_appelable(predicat)
    def enveloppe(*args, **kwargs):
        retourner non predicat(*args, **kwargs)
    retourner enveloppe


def appliquer_paires(fonction, elements):
    """Applique fonction(cle, valeur) aux paires d'un dictionnaire ou d'une séquence."""
    _verifier_appelable(fonction)
    paires = elements
    si type(elements) == type({}):
        paires = elements.elements()
    resultat = {}
    pour cle, valeur dans paires:
        resultat[cle] = fonction(cle, valeur)
    retourner resultat


def filtre_map(fonction, predicat, elements):
    """Filtre puis transforme en un seul passage."""
    _verifier_appelable(fonction)
    _verifier_appelable(predicat)
    resultat = []
    pour element dans elements:
        si predicat(element):
            resultat.ajouter(fonction(element))
    retourner resultat
