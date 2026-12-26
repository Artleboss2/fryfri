#@@FRYFRI:PAQUET hasard@@
# ==========================================================================
# FRYFRI — paquet « hasard »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/hasard/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer hasard » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_hasard():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "hasard")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "hasard.fy")
    si fichiers.existe(ancien):
        fichiers.effacer(ancien)
    si fichiers.existe(dossier):
        fichiers.effacer(dossier)
    fichiers.creer_dossier(dossier)
    courant = Rien
    contenu = []
    pour ligne dans lignes:
        ligne = ligne.remplacer("\r", "")
        si ligne.commencer_par("#@@FRYFRI:FICHIER "):
            morceau = ligne[18:]
            courant = morceau[0:longueur(morceau) - 2]
            contenu = []
        sinonsi ligne == "#@@FRYFRI:FIN_FICHIER@@":
            si courant != Rien:
                cible = fichiers.joindre(dossier, courant)
                parent = fichiers.dossier_parent(cible)
                si non fichiers.existe(parent):
                    fichiers.creer_dossier(parent)
                fichiers.ecrire_texte(cible, "\n".joindre(contenu) + "\n")
                courant = Rien
                contenu = []
        sinonsi courant != Rien:
            si ligne.commencer_par("#| "):
                contenu.append(ligne[3:])
            sinonsi ligne == "#|":
                contenu.append("")
            sinon:
                contenu.append(ligne)

installer_hasard()
afficher("Paquet « hasard » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER hasard.fy@@
#| """Paquet hasard : générateur pseudo-aléatoire rapide et reproductible.
#|
#| Inspiré de random, avec un moteur xorshift64* en Frython pur. Une graine
#| donnée produit toujours la même suite. Les tirages entier, choix, mélange,
#| échantillon sans remise et gaussienne sont fournis.
#|
#| Utilisation :
#|     importer hasard
#|     g = hasard.Generateur(42)
#|     afficher(g.entier(1, 6), g.echantillon(["a", "b", "c", "d"], 2))
#| """
#|
#| importer math
#|
#| _MASQUE32 = 4294967295
#|
#|
#| def _graine_depuis_texte(texte):
#|     h = 2166136261
#|     pour caractere dans texte:
#|         h = ((h ^ ordinal(caractere)) * 16777619) & _MASQUE32
#|     retourner h
#|
#|
#| class Generateur:
#|     """Générateur pseudo-aléatoire déterministe xorshift64*."""
#|
#|     def __init__(soi, graine=0):
#|         soi.etat = 0
#|         soi.graine(graine)
#|
#|     def graine(soi, valeur):
#|         si type(valeur) == type(""):
#|             depart = _graine_depuis_texte(valeur)
#|         sinonsi type(valeur) == type(0):
#|             depart = valeur & _MASQUE32
#|         sinon:
#|             lever ErreurType("la graine doit être un entier ou une chaîne")
#|         soi.etat = depart & _MASQUE32
#|         si soi.etat == 0:
#|             soi.etat = 2463534242
#|         soi._avancer()
#|
#|     def _avancer(soi):
#|         x = soi.etat & _MASQUE32
#|         x = (x ^ ((x << 13) & _MASQUE32)) & _MASQUE32
#|         x = (x ^ (x >> 17)) & _MASQUE32
#|         x = (x ^ ((x << 5) & _MASQUE32)) & _MASQUE32
#|         soi.etat = x & _MASQUE32
#|         retourner soi.etat
#|
#|     def suivant(soi):
#|         """Prochain entier non signé de 32 bits."""
#|         retourner soi._avancer()
#|
#|     def bits(soi, n):
#|         """Entier non signé de n bits (0 <= n <= 32)."""
#|         si type(n) != type(0) ou n < 0 ou n > 32:
#|             lever ErreurValeur("n doit être compris entre 0 et 32")
#|         si n == 0:
#|             retourner 0
#|         si n == 32:
#|             retourner soi._avancer()
#|         retourner soi._avancer() & ((1 << n) - 1)
#|
#|     def flottant(soi):
#|         """Flottant dans [0, 1), avec 53 bits de précision."""
#|         a = soi._avancer() >> 5
#|         b = soi._avancer() >> 6
#|         retourner (a * 67108864 + b) / 9007199254740992.0
#|
#|     def uniforme(soi, bas, haut):
#|         retourner bas + soi.flottant() * (haut - bas)
#|
#|     def entier(soi, bas, haut):
#|         """Entier dans [bas, haut], bornes incluses, sans biais de modulo."""
#|         si type(bas) != type(0) ou type(haut) != type(0):
#|             lever ErreurType("bas et haut doivent être des entiers")
#|         si haut < bas:
#|             lever ErreurValeur("haut doit être supérieur ou égal à bas")
#|         intervalle_taille = haut - bas + 1
#|         si intervalle_taille == 1:
#|             retourner bas
#|         si intervalle_taille > 4294967296:
#|             lever ErreurValeur("intervalle trop grand pour le générateur 32 bits")
#|         limite = (1 << 32) - ((1 << 32) % intervalle_taille)
#|         tantque Vrai:
#|             x = soi._avancer()
#|             si x < limite:
#|                 retourner bas + (x % intervalle_taille)
#|
#|     def probabilite(soi, p):
#|         si p < 0 ou p > 1:
#|             lever ErreurValeur("p doit être compris entre 0 et 1")
#|         retourner soi.flottant() < p
#|
#|     def choix(soi, elements):
#|         elements = liste(elements)
#|         si longueur(elements) == 0:
#|             lever ErreurIndex("choix sur une séquence vide")
#|         retourner elements[soi.entier(0, longueur(elements) - 1)]
#|
#|     def choix_poids(soi, elements, poids):
#|         elements = liste(elements)
#|         poids = liste(poids)
#|         si longueur(elements) != longueur(poids) or longueur(elements) == 0:
#|             lever ErreurValeur("elements et poids doivent avoir la même longueur non nulle")
#|         total = 0.0
#|         pour p dans poids:
#|             si p < 0:
#|                 lever ErreurValeur("les poids doivent être positifs ou nuls")
#|             total += p
#|         si total <= 0:
#|             lever ErreurValeur("la somme des poids doit être strictement positive")
#|         cible = soi.flottant() * total
#|         cumul = 0.0
#|         pour i dans intervalle(longueur(elements)):
#|             cumul += poids[i]
#|             si cible < cumul:
#|                 retourner elements[i]
#|         retourner elements[longueur(elements) - 1]
#|
#|     def melanger(soi, elements):
#|         """Mélange une liste sur place (Fisher-Yates) et la renvoie."""
#|         n = longueur(elements)
#|         i = n - 1
#|         tantque i > 0:
#|             j = soi.entier(0, i)
#|             temporaire = elements[i]
#|             elements[i] = elements[j]
#|             elements[j] = temporaire
#|             i -= 1
#|         retourner elements
#|
#|     def echantillon(soi, elements, k):
#|         """k éléments distincts sans remise, dans un ordre aléatoire."""
#|         elements = liste(elements)
#|         n = longueur(elements)
#|         si type(k) != type(0):
#|             lever ErreurType("k doit être un entier")
#|         si k < 0 ou k > n:
#|             lever ErreurValeur("k doit être compris entre 0 et " + chaine(n))
#|         if k == 0:
#|             retourner []
#|         reservoir = []
#|         pour i dans intervalle(k):
#|             reservoir.ajouter(elements[i])
#|         pour i dans intervalle(k, n):
#|             j = soi.entier(0, i)
#|             si j < k:
#|                 reservoir[j] = elements[i]
#|         soi.melanger(reservoir)
#|         retourner reservoir
#|
#|     def gaussienne(soi, moyenne=0.0, ecart=1.0):
#|         """Loi normale par transformation de Box-Muller."""
#|         si ecart < 0:
#|             lever ErreurValeur("l'écart-type doit être positif ou nul")
#|         u1 = soi.flottant()
#|         tantque u1 <= 1e-300:
#|             u1 = soi.flottant()
#|         u2 = soi.flottant()
#|         z = math.sqrt(-2.0 * math.log(u1)) * math.cos(6.283185307179586 * u2)
#|         retourner moyenne + ecart * z
#|
#|     def octets(soi, n):
#|         resultat = []
#|         pour i dans intervalle(n):
#|             resultat.ajouter(soi.bits(8))
#|         retourner resultat
#|
#|
#| _DEFAUT = [Rien]
#|
#|
#| def _generateur():
#|     si _DEFAUT[0] == Rien:
#|         _DEFAUT[0] = Generateur(5489)
#|     retourner _DEFAUT[0]
#|
#|
#| def graine(valeur):
#|     _generateur().graine(valeur)
#|
#|
#| def flottant():
#|     retourner _generateur().flottant()
#|
#|
#| def entier(bas, haut):
#|     retourner _generateur().entier(bas, haut)
#|
#|
#| def choix(elements):
#|     retourner _generateur().choix(elements)
#|
#|
#| def melanger(elements):
#|     retourner _generateur().melanger(elements)
#|
#|
#| def echantillon(elements, k):
#|     retourner _generateur().echantillon(elements, k)
#|
#|
#| def gaussienne(moyenne=0.0, ecart=1.0):
#|     retourner _generateur().gaussienne(moyenne, ecart)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
