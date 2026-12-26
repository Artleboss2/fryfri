#@@FRYFRI:PAQUET tableau_bits@@
# ==========================================================================
# FRYFRI — paquet « tableau_bits »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/tableau_bits/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer tableau_bits » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_tableau_bits():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "tableau_bits")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "tableau_bits.fy")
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

installer_tableau_bits()
afficher("Paquet « tableau_bits » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER tableau_bits.fy@@
#| """Paquet tableau_bits : tableaux de bits compacts par mots de 32 bits.
#|
#| Inspiré de bitarray et bitset. Chaque mot stocke 32 bits dans un entier ;
#| les opérations ET, OU, XOR et inversion traitent 32 bits à la fois, ce qui
#| les rend environ 32 fois plus rapides qu'une boucle bit par bit. Le paquet
#| n'utilise jamais d'entier au-delà de 32 bits, ce qui le rend sûr sur toute
#| plateforme.
#|
#| Utilisation :
#|     importer tableau_bits
#|     t = tableau_bits.TableauBits(64)
#|     t.definir(3)
#|     t.definir(40)
#|     afficher(t.compter(), t.vers_chaine())
#| """
#|
#| _MASQUE32 = 4294967295
#|
#| _BITS_OCTET = []
#| pour _valeur_octet dans intervalle(256):
#|     _x = _valeur_octet
#|     _compte = 0
#|     tantque _x != 0:
#|         _x = _x & (_x - 1)
#|         _compte += 1
#|     _BITS_OCTET.ajouter(_compte)
#|
#|
#| class TableauBits:
#|     """Tableau de bits de taille fixe, stocké en mots de 32 bits."""
#|
#|     def __init__(soi, taille=0, initial=Rien):
#|         si type(taille) != type(0):
#|             lever ErreurType("taille doit être un entier")
#|         si taille < 0:
#|             lever ErreurValeur("taille doit être positive ou nulle")
#|         soi._taille = taille
#|         soi._mots = []
#|         nombre_mots = (taille + 31) // 32
#|         pour i dans intervalle(nombre_mots):
#|             soi._mots.ajouter(0)
#|         si initial != Rien:
#|             si type(initial) == type(""):
#|                 si longueur(initial) > taille:
#|                     lever ErreurValeur("le texte initial dépasse la taille du tableau")
#|                 pour i dans intervalle(longueur(initial)):
#|                     c = initial[i]
#|                     si c == "1":
#|                         soi.definir(i, Vrai)
#|                     sinonsi c == "0":
#|                         soi.definir(i, Faux)
#|                     sinon:
#|                         lever ErreurValeur("caractère invalide dans le texte initial : " + c)
#|             sinonsi type(initial) == type([]) ou type(initial) == type(()):
#|                 si longueur(initial) > taille:
#|                     lever ErreurValeur("la liste initiale dépasse la taille du tableau")
#|                 pour i dans intervalle(longueur(initial)):
#|                     si initial[i]:
#|                         soi.definir(i, Vrai)
#|             sinon:
#|                 lever ErreurType("initial doit être un texte de 0/1, une liste de booléens ou Rien")
#|
#|     def taille(soi):
#|         retourner soi._taille
#|
#|     def _verifier_indice(soi, indice):
#|         si type(indice) != type(0):
#|             lever ErreurType("indice doit être un entier")
#|         si indice < 0 ou indice >= soi._taille:
#|             lever ErreurValeur("indice " + chaine(indice) + " hors limites (taille " + chaine(soi._taille) + ")")
#|
#|     def _masque_dernier(soi):
#|         reste = soi._taille % 32
#|         si reste == 0:
#|             retourner _MASQUE32
#|         retourner (1 << reste) - 1
#|
#|     def obtenir(soi, indice):
#|         soi._verifier_indice(indice)
#|         mot = soi._mots[indice // 32]
#|         retourner ((mot >> (indice % 32)) & 1) == 1
#|
#|     def definir(soi, indice, valeur=Vrai):
#|         soi._verifier_indice(indice)
#|         position = indice % 32
#|         numero = indice // 32
#|         si valeur:
#|             soi._mots[numero] = (soi._mots[numero] | (1 << position)) & _MASQUE32
#|         sinon:
#|             soi._mots[numero] = soi._mots[numero] & (_MASQUE32 ^ (1 << position))
#|
#|     def basculer(soi, indice):
#|         soi._verifier_indice(indice)
#|         position = indice % 32
#|         numero = indice // 32
#|         soi._mots[numero] = (soi._mots[numero] ^ (1 << position)) & _MASQUE32
#|
#|     def compter(soi):
#|         total = 0
#|         table = _BITS_OCTET
#|         pour mot dans soi._mots:
#|             total += table[mot & 255] + table[(mot >> 8) & 255] + table[(mot >> 16) & 255] + table[(mot >> 24) & 255]
#|         retourner total
#|
#|     def vider(soi):
#|         pour i dans intervalle(longueur(soi._mots)):
#|             soi._mots[i] = 0
#|
#|     def copier(soi):
#|         copie = TableauBits(soi._taille)
#|         copie._mots = soi._mots.copier()
#|         retourner copie
#|
#|     def _verifier_autre(soi, autre):
#|         si non estinstance(autre, TableauBits):
#|             lever ErreurType("l'opérande doit être un TableauBits")
#|         si autre._taille != soi._taille:
#|             lever ErreurValeur("les tableaux doivent avoir la même taille (" + chaine(soi._taille) + " et " + chaine(autre._taille) + ")")
#|
#|     def intersection(soi, autre):
#|         soi._verifier_autre(autre)
#|         resultat = TableauBits(soi._taille)
#|         pour i dans intervalle(longueur(soi._mots)):
#|             resultat._mots[i] = soi._mots[i] & autre._mots[i]
#|         retourner resultat
#|
#|     def union(soi, autre):
#|         soi._verifier_autre(autre)
#|         resultat = TableauBits(soi._taille)
#|         pour i dans intervalle(longueur(soi._mots)):
#|             resultat._mots[i] = (soi._mots[i] | autre._mots[i]) & _MASQUE32
#|         retourner resultat
#|
#|     def difference_symetrique(soi, autre):
#|         soi._verifier_autre(autre)
#|         resultat = TableauBits(soi._taille)
#|         pour i dans intervalle(longueur(soi._mots)):
#|             resultat._mots[i] = (soi._mots[i] ^ autre._mots[i]) & _MASQUE32
#|         retourner resultat
#|
#|     def difference(soi, autre):
#|         """Renvoie les bits présents dans soi mais absents de autre."""
#|         soi._verifier_autre(autre)
#|         resultat = TableauBits(soi._taille)
#|         pour i dans intervalle(longueur(soi._mots)):
#|             resultat._mots[i] = (soi._mots[i] & (_MASQUE32 ^ autre._mots[i])) & _MASQUE32
#|         si longueur(resultat._mots) > 0:
#|             resultat._mots[longueur(resultat._mots) - 1] = resultat._mots[longueur(resultat._mots) - 1] & soi._masque_dernier()
#|         retourner resultat
#|
#|     def inverser(soi):
#|         """Renvoie un nouveau tableau dont tous les bits sont inversés."""
#|         resultat = TableauBits(soi._taille)
#|         pour i dans intervalle(longueur(soi._mots)):
#|             resultat._mots[i] = (_MASQUE32 ^ soi._mots[i]) & _MASQUE32
#|         si longueur(resultat._mots) > 0:
#|             resultat._mots[longueur(resultat._mots) - 1] = resultat._mots[longueur(resultat._mots) - 1] & soi._masque_dernier()
#|         retourner resultat
#|
#|     def positions(soi, valeur=Vrai):
#|         """Indices de tous les bits à Vrai (ou à Faux si valeur vaut Faux)."""
#|         resultat = []
#|         pour numero dans intervalle(longueur(soi._mots)):
#|             mot = soi._mots[numero]
#|             base = numero * 32
#|             pour bit dans intervalle(32):
#|                 position = base + bit
#|                 si position >= soi._taille:
#|                     casser
#|                 actif = ((mot >> bit) & 1) == 1
#|                 si (actif et valeur) ou (non actif et non valeur):
#|                     resultat.ajouter(position)
#|         retourner resultat
#|
#|     def premier(soi, valeur=Vrai):
#|         """Premier indice dont le bit vaut la valeur demandée, ou -1."""
#|         pour numero dans intervalle(longueur(soi._mots)):
#|             mot = soi._mots[numero]
#|             base = numero * 32
#|             pour bit dans intervalle(32):
#|                 position = base + bit
#|                 si position >= soi._taille:
#|                     retourner -1
#|                 actif = ((mot >> bit) & 1) == 1
#|                 si (actif et valeur) ou (non actif et non valeur):
#|                     retourner position
#|         retourner -1
#|
#|     def vers_chaine(soi):
#|         """Texte de 0 et de 1 dans l'ordre des indices (indice 0 en premier)."""
#|         morceaux = []
#|         pour i dans intervalle(soi._taille):
#|             si soi.obtenir(i):
#|                 morceaux.ajouter("1")
#|             sinon:
#|                 morceaux.ajouter("0")
#|         retourner "".joindre(morceaux)
#|
#|     def __str__(soi):
#|         retourner soi.vers_chaine()
#|
#|
#| def depuis_chaine(texte):
#|     """Crée un TableauBits à partir d'un texte de 0 et de 1."""
#|     si type(texte) != type(""):
#|         lever ErreurType("depuis_chaine attend une chaîne")
#|     retourner TableauBits(longueur(texte), texte)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
