#@@FRYFRI:PAQUET file_double@@
# ==========================================================================
# FRYFRI — paquet « file_double »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/file_double/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer file_double » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_file_double():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "file_double")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "file_double.fy")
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

installer_file_double()
afficher("Paquet « file_double » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER file_double.fy@@
#| """Paquet file_double : file à deux extrémités en temps constant.
#|
#| Inspiré de collections.deque. Le tampon circulaire permet d'ajouter et de
#| retirer aux deux extrémités en O(1), sans décaler les autres éléments comme
#| le ferait une liste. La rotation se fait en place en O(n) par triple inversion.
#|
#| Utilisation :
#|     importer file_double
#|     f = file_double.FileDouble()
#|     f.ajouter(1)
#|     f.ajouter_gauche(0)
#|     afficher(f.liste())
#| """
#|
#|
#| class FileDouble:
#|     """File doublement terminée, avec capacité maximale facultative."""
#|
#|     def __init__(soi, elements=Rien, maxlen=Rien):
#|         si maxlen != Rien:
#|             si type(maxlen) != type(0):
#|                 lever ErreurType("maxlen doit être un entier ou Rien")
#|             si maxlen < 0:
#|                 lever ErreurValeur("maxlen doit être positif ou nul")
#|         soi.maxlen = maxlen
#|         soi.tampon = [Rien, Rien, Rien, Rien, Rien, Rien, Rien, Rien]
#|         soi.debut = 0
#|         soi._taille = 0
#|         si elements != Rien:
#|             pour element dans elements:
#|                 soi.ajouter(element)
#|
#|     def _capacite(soi):
#|         retourner longueur(soi.tampon)
#|
#|     def _agrandir(soi, necessaire):
#|         if necessaire <= soi._capacite():
#|             retourner
#|         nouvelle = soi._capacite()
#|         tantque nouvelle < necessaire:
#|             nouvelle *= 2
#|         nouveau_tampon = []
#|         pour i dans intervalle(nouvelle):
#|             nouveau_tampon.ajouter(Rien)
#|         pour i dans intervalle(soi._taille):
#|             nouveau_tampon[i] = soi.tampon[(soi.debut + i) % longueur(soi.tampon)]
#|         soi.tampon = nouveau_tampon
#|         soi.debut = 0
#|
#|     def _borne_maxlen(soi):
#|         si soi.maxlen != Rien et soi._taille > soi.maxlen:
#|             trop = soi._taille - soi.maxlen
#|             soi.debut = (soi.debut + trop) % soi._capacite()
#|             soi._taille = soi.maxlen
#|
#|     def ajouter(soi, valeur):
#|         """Ajoute à droite (équivalent de append)."""
#|         si soi.maxlen == 0:
#|             retourner
#|         si soi.maxlen != Rien et soi._taille == soi.maxlen:
#|             soi._agrandir(soi.maxlen + 1)
#|             position = (soi.debut + soi._taille) % soi._capacite()
#|             soi.tampon[position] = valeur
#|             soi.debut = (soi.debut + 1) % soi._capacite()
#|             retourner
#|         soi._agrandir(soi._taille + 1)
#|         position = (soi.debut + soi._taille) % soi._capacite()
#|         soi.tampon[position] = valeur
#|         soi._taille += 1
#|
#|     def ajouter_gauche(soi, valeur):
#|         """Ajoute à gauche (équivalent de appendleft)."""
#|         si soi.maxlen == 0:
#|             retourner
#|         si soi.maxlen != Rien et soi._taille == soi.maxlen:
#|             soi._agrandir(soi.maxlen + 1)
#|             position = (soi.debut - 1) % soi._capacite()
#|             soi.tampon[position] = valeur
#|             soi.debut = position
#|             retourner
#|         soi._agrandir(soi._taille + 1)
#|         soi.debut = (soi.debut - 1) % soi._capacite()
#|         soi.tampon[soi.debut] = valeur
#|         soi._taille += 1
#|
#|     def retirer(soi):
#|         """Retire et renvoie l'élément de droite ; lève ErreurIndex si vide."""
#|         si soi._taille == 0:
#|             lever ErreurIndex("retirer sur une file vide")
#|         position = (soi.debut + soi._taille - 1) % soi._capacite()
#|         valeur = soi.tampon[position]
#|         soi.tampon[position] = Rien
#|         soi._taille -= 1
#|         retourner valeur
#|
#|     def retirer_gauche(soi):
#|         """Retire et renvoie l'élément de gauche ; lève ErreurIndex si vide."""
#|         si soi._taille == 0:
#|             lever ErreurIndex("retirer_gauche sur une file vide")
#|         valeur = soi.tampon[soi.debut]
#|         soi.tampon[soi.debut] = Rien
#|         soi.debut = (soi.debut + 1) % soi._capacite()
#|         soi._taille -= 1
#|         retourner valeur
#|
#|     def sommet_droite(soi):
#|         si soi._taille == 0:
#|             lever ErreurIndex("file vide")
#|         retourner soi.tampon[(soi.debut + soi._taille - 1) % soi._capacite()]
#|
#|     def sommet_gauche(soi):
#|         si soi._taille == 0:
#|             lever ErreurIndex("file vide")
#|         retourner soi.tampon[soi.debut]
#|
#|     def obtenir(soi, indice):
#|         si type(indice) != type(0):
#|             lever ErreurType("l'indice doit être un entier")
#|         if indice < 0:
#|             indice += soi._taille
#|         si indice < 0 ou indice >= soi._taille:
#|             lever ErreurIndex("indice hors limites (" + chaine(indice) + ")")
#|         retourner soi.tampon[(soi.debut + indice) % soi._capacite()]
#|
#|     def modifier(soi, indice, valeur):
#|         si type(indice) != type(0):
#|             lever ErreurType("l'indice doit être un entier")
#|         if indice < 0:
#|             indice += soi._taille
#|         si indice < 0 ou indice >= soi._taille:
#|             lever ErreurIndex("indice hors limites (" + chaine(indice) + ")")
#|         soi.tampon[(soi.debut + indice) % soi._capacite()] = valeur
#|
#|     def _echanger(soi, i, j):
#|         a = (soi.debut + i) % soi._capacite()
#|         b = (soi.debut + j) % soi._capacite()
#|         temporaire = soi.tampon[a]
#|         soi.tampon[a] = soi.tampon[b]
#|         soi.tampon[b] = temporaire
#|
#|     def _inverser_plage(soi, debut, fin):
#|         gauche = debut
#|         droite = fin
#|         tantque gauche < droite:
#|             soi._echanger(gauche, droite)
#|             gauche += 1
#|             droite -= 1
#|
#|     def rotationner(soi, pas=1):
#|         """Rotation vers la droite de pas positions (négatif : vers la gauche)."""
#|         si soi._taille <= 1:
#|             retourner
#|         k = pas % soi._taille
#|         si k != 0:
#|             soi._inverser_plage(0, soi._taille - 1)
#|             soi._inverser_plage(0, k - 1)
#|             soi._inverser_plage(k, soi._taille - 1)
#|
#|     def etendre(soi, elements):
#|         pour element dans elements:
#|             soi.ajouter(element)
#|
#|     def etendre_gauche(soi, elements):
#|         pour element dans elements:
#|             soi.ajouter_gauche(element)
#|
#|     def inverser(soi):
#|         gauche = 0
#|         droite = soi._taille - 1
#|         tantque gauche < droite:
#|             ig = (soi.debut + gauche) % soi._capacite()
#|             id = (soi.debut + droite) % soi._capacite()
#|             temporaire = soi.tampon[ig]
#|             soi.tampon[ig] = soi.tampon[id]
#|             soi.tampon[id] = temporaire
#|             gauche += 1
#|             droite -= 1
#|
#|     def contient(soi, valeur):
#|         pour i dans intervalle(soi._taille):
#|             si soi.tampon[(soi.debut + i) % soi._capacite()] == valeur:
#|                 retourner Vrai
#|         retourner Faux
#|
#|     def compter(soi, valeur):
#|         total = 0
#|         pour i dans intervalle(soi._taille):
#|             si soi.tampon[(soi.debut + i) % soi._capacite()] == valeur:
#|                 total += 1
#|         retourner total
#|
#|     def liste(soi):
#|         resultat = []
#|         pour i dans intervalle(soi._taille):
#|             resultat.ajouter(soi.tampon[(soi.debut + i) % soi._capacite()])
#|         retourner resultat
#|
#|     def vider(soi):
#|         soi.tampon = [Rien, Rien, Rien, Rien, Rien, Rien, Rien, Rien]
#|         soi.debut = 0
#|         soi._taille = 0
#|
#|     def copier(soi):
#|         retourner FileDouble(soi.liste(), soi.maxlen)
#|
#|     def taille(soi):
#|         retourner soi._taille
#|
#|     def est_vide(soi):
#|         retourner soi._taille == 0
#|
#|     def __len__(soi):
#|         retourner soi._taille
#|
#|     def __str__(soi):
#|         retourner "FileDouble(" + chaine(soi.liste()) + ")"
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
