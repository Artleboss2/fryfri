#@@FRYFRI:PAQUET filtres_probabilistes@@
# ==========================================================================
# FRYFRI — paquet « filtres_probabilistes »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/filtres_probabilistes/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer filtres_probabilistes » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_filtres_probabilistes():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "filtres_probabilistes")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "filtres_probabilistes.fy")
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

installer_filtres_probabilistes()
afficher("Paquet « filtres_probabilistes » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER filtres_probabilistes.fy@@
#| """Paquet filtres_probabilistes : structures compactes pour grands ensembles.
#|
#| Inspiré de pybloom, datasketch et count-min sketch. Filtre de Bloom classique
#| et compteur, esquisse de comptage (Count-Min) et estimation de cardinalité
#| HyperLogLog : la mémoire reste petite et les opérations sont en temps constant.
#|
#| Utilisation :
#|     importer filtres_probabilistes
#|     f = filtres_probabilistes.FiltreBloom(1000, 0.01)
#|     f.ajouter("frython")
#|     afficher(f.contient("frython"))
#| """
#|
#| importer math
#|
#| _MASQUE32 = 4294967295
#|
#|
#| def _hacher(texte, graine=0):
#|     h = (2166136261 ^ (graine & _MASQUE32)) & _MASQUE32
#|     pour c dans texte:
#|         h = ((h ^ ordinal(c)) * 16777619) & _MASQUE32
#|     retourner h
#|
#|
#| def _texte(element):
#|     retourner chaine(element)
#|
#|
#| class FiltreBloom:
#|     """Filtre de Bloom classique, sans faux négatifs."""
#|
#|     def __init__(soi, capacite=1000, taux=0.01):
#|         si type(capacite) != type(0) ou capacite <= 0:
#|             lever ErreurValeur("la capacité doit être un entier strictement positif")
#|         si taux <= 0.0 ou taux >= 1.0:
#|             lever ErreurValeur("le taux de faux positifs doit être strictement entre 0 et 1")
#|         soi.capacite = capacite
#|         soi.taux = taux
#|         soi.bits_par_element = entier(math.plafond(-math.log(taux) / (math.log(2.0) ** 2)))
#|         m = entier(math.plafond(capacite * soi.bits_par_element))
#|         si m < 8:
#|             m = 8
#|         soi.taille_bits = m
#|         soi.nombre_hachages = entier(math.plafond((m / capacite) * math.log(2.0)))
#|         si soi.nombre_hachages < 1:
#|             soi.nombre_hachages = 1
#|         soi.mots = []
#|         nb_mots = (m + 31) // 32
#|         pour i dans intervalle(nb_mots):
#|             soi.mots.ajouter(0)
#|         soi.ajoutes = 0
#|
#|     def _positions(soi, element):
#|         texte = _texte(element)
#|         h1 = _hacher(texte, 0)
#|         h2 = _hacher(texte, 2654435761) | 1
#|         positions = []
#|         pour i dans intervalle(soi.nombre_hachages):
#|             positions.ajouter((h1 + i * h2) % soi.taille_bits)
#|         retourner positions
#|
#|     def _lire(soi, position):
#|         retourner (soi.mots[position // 32] >> (position % 32)) & 1
#|
#|     def _poser(soi, position):
#|         soi.mots[position // 32] = soi.mots[position // 32] | (1 << (position % 32))
#|
#|     def ajouter(soi, element):
#|         pour position dans soi._positions(element):
#|             soi._poser(position)
#|         soi.ajoutes += 1
#|
#|     def contient(soi, element):
#|         pour position dans soi._positions(element):
#|             si soi._lire(position) == 0:
#|                 retourner Faux
#|         retourner Vrai
#|
#|     def ajouter_tout(soi, elements):
#|         pour element dans elements:
#|             soi.ajouter(element)
#|
#|     def probabilite_faux_positif(soi):
#|         si soi.ajoutes == 0:
#|             retourner 0.0
#|         x = 1.0 - math.exp(-soi.nombre_hachages * soi.ajoutes / soi.taille_bits)
#|         retourner x ** soi.nombre_hachages
#|
#|     def remplissage(soi):
#|         total = 0
#|         pour mot dans soi.mots:
#|             total += mot.compter_bits()
#|         retourner total / soi.taille_bits
#|
#|     def union(soi, autre):
#|         si soi.taille_bits != autre.taille_bits ou soi.nombre_hachages != autre.nombre_hachages:
#|             lever ErreurValeur("les filtres doivent avoir la même taille et le même nombre de hachages")
#|         resultat = soi.copier()
#|         pour i dans intervalle(longueur(soi.mots)):
#|             resultat.mots[i] = soi.mots[i] | autre.mots[i]
#|         resultat.ajoutes = soi.ajoutes + autre.ajoutes
#|         retourner resultat
#|
#|     def intersection(soi, autre):
#|         si soi.taille_bits != autre.taille_bits ou soi.nombre_hachages != autre.nombre_hachages:
#|             lever ErreurValeur("les filtres doivent avoir la même taille et le même nombre de hachages")
#|         resultat = soi.copier()
#|         pour i dans intervalle(longueur(soi.mots)):
#|             resultat.mots[i] = soi.mots[i] & autre.mots[i]
#|         retourner resultat
#|
#|     def copier(soi):
#|         autre = FiltreBloom(soi.capacite, soi.taux)
#|         autre.taille_bits = soi.taille_bits
#|         autre.nombre_hachages = soi.nombre_hachages
#|         autre.mots = soi.mots.copier()
#|         autre.ajoutes = soi.ajoutes
#|         retourner autre
#|
#|     def vider(soi):
#|         pour i dans intervalle(longueur(soi.mots)):
#|             soi.mots[i] = 0
#|         soi.ajoutes = 0
#|
#|
#| class FiltreBloomCompteur:
#|     """Filtre de Bloom avec compteurs par position, pour retirer un élément."""
#|
#|     def __init__(soi, capacite=1000, taux=0.01):
#|         modele = FiltreBloom(capacite, taux)
#|         soi.taille_bits = modele.taille_bits
#|         soi.nombre_hachages = modele.nombre_hachages
#|         soi.compteurs = []
#|         pour i dans intervalle(soi.taille_bits):
#|             soi.compteurs.ajouter(0)
#|
#|     def _positions(soi, element):
#|         texte = _texte(element)
#|         h1 = _hacher(texte, 0)
#|         h2 = _hacher(texte, 2654435761) | 1
#|         positions = []
#|         pour i dans intervalle(soi.nombre_hachages):
#|             positions.ajouter((h1 + i * h2) % soi.taille_bits)
#|         retourner positions
#|
#|     def ajouter(soi, element):
#|         pour position dans soi._positions(element):
#|             soi.compteurs[position] += 1
#|
#|     def retirer(soi, element):
#|         positions = soi._positions(element)
#|         pour position dans positions:
#|             si soi.compteurs[position] == 0:
#|                 retourner Faux
#|         pour position dans positions:
#|             soi.compteurs[position] -= 1
#|         retourner Vrai
#|
#|     def contient(soi, element):
#|         pour position dans soi._positions(element):
#|             si soi.compteurs[position] == 0:
#|                 retourner Faux
#|         retourner Vrai
#|
#|     def compter(soi, element):
#|         resultat = Rien
#|         pour position dans soi._positions(element):
#|             valeur = soi.compteurs[position]
#|             si resultat == Rien ou valeur < resultat:
#|                 resultat = valeur
#|         si resultat == Rien:
#|             retourner 0
#|         retourner resultat
#|
#|     def vider(soi):
#|         pour i dans intervalle(soi.taille_bits):
#|             soi.compteurs[i] = 0
#|
#|
#| class EsquisseCompteur:
#|     """Count-Min Sketch : estimation des fréquences avec mémoire bornée."""
#|
#|     def __init__(soi, largeur=2048, profondeur=4):
#|         si type(largeur) != type(0) ou largeur <= 0:
#|             lever ErreurValeur("largeur doit être strictement positive")
#|         si type(profondeur) != type(0) ou profondeur <= 0:
#|             lever ErreurValeur("profondeur doit être strictement positive")
#|         soi.largeur = largeur
#|         soi.profondeur = profondeur
#|         soi.table = []
#|         pour i dans intervalle(profondeur):
#|             ligne = []
#|             pour j dans intervalle(largeur):
#|                 ligne.ajouter(0)
#|             soi.table.ajouter(ligne)
#|         soi.total = 0
#|
#|     def _colonnes(soi, element):
#|         texte = _texte(element)
#|         colonnes = []
#|         pour i dans intervalle(soi.profondeur):
#|             graine = (i * 2246822519) & _MASQUE32
#|             colonnes.ajouter(_hacher(texte, graine) % soi.largeur)
#|         retourner colonnes
#|
#|     def ajouter(soi, element, n=1):
#|         colonnes = soi._colonnes(element)
#|         pour i dans intervalle(soi.profondeur):
#|             soi.table[i][colonnes[i]] += n
#|         soi.total += n
#|
#|     def estimer(soi, element):
#|         colonnes = soi._colonnes(element)
#|         resultat = Rien
#|         pour i dans intervalle(soi.profondeur):
#|             valeur = soi.table[i][colonnes[i]]
#|             si resultat == Rien ou valeur < resultat:
#|                 resultat = valeur
#|         retourner resultat
#|
#|     def fusionner(soi, autre):
#|         si soi.largeur != autre.largeur ou soi.profondeur != autre.profondeur:
#|             lever ErreurValeur("les esquisses doivent avoir les mêmes dimensions")
#|         pour i dans intervalle(soi.profondeur):
#|             pour j dans intervalle(soi.largeur):
#|                 soi.table[i][j] += autre.table[i][j]
#|         soi.total += autre.total
#|
#|     def vider(soi):
#|         pour i dans intervalle(soi.profondeur):
#|             pour j dans intervalle(soi.largeur):
#|                 soi.table[i][j] = 0
#|         soi.total = 0
#|
#|
#| class HyperLogLog:
#|     """Estimateur de cardinalité HyperLogLog sur des chaînes ou nombres."""
#|
#|     def __init__(soi, precision=10):
#|         si type(precision) != type(0) ou precision < 4 ou precision > 16:
#|             lever ErreurValeur("precision doit être comprise entre 4 et 16")
#|         soi.precision = precision
#|         soi.nombre_registres = 1 << precision
#|         soi.registres = []
#|         pour i dans intervalle(soi.nombre_registres):
#|             soi.registres.ajouter(0)
#|         soi.ajouts = 0
#|
#|     def _indice_et_rang(soi, element):
#|         h = _hacher(_texte(element), 0)
#|         indice = h & (soi.nombre_registres - 1)
#|         reste = h >> soi.precision
#|         bits_restants = 32 - soi.precision
#|         rang = 1
#|         masque = 1 << (bits_restants - 1)
#|         tantque rang <= bits_restants et (reste & masque) == 0:
#|             rang += 1
#|             masque = masque >> 1
#|         si rang > bits_restants:
#|             rang = bits_restants + 1
#|         retourner (indice, rang)
#|
#|     def ajouter(soi, element):
#|         indice, rang = soi._indice_et_rang(element)
#|         si rang > soi.registres[indice]:
#|             soi.registres[indice] = rang
#|         soi.ajouts += 1
#|
#|     def estimer(soi):
#|         m = soi.nombre_registres
#|         alpha = 0.7213 / (1.0 + 1.079 / m)
#|         si m == 16:
#|             alpha = 0.673
#|         sinonsi m == 32:
#|             alpha = 0.697
#|         sinonsi m == 64:
#|             alpha = 0.709
#|         somme = 0.0
#|         zeros = 0
#|         pour registre dans soi.registres:
#|             somme += 2.0 ** (-registre)
#|             si registre == 0:
#|                 zeros += 1
#|         estimation = alpha * m * m / somme
#|         si estimation <= 2.5 * m et zeros > 0:
#|             estimation = m * math.log(m / zeros)
#|         retourner estimation
#|
#|     def fusionner(soi, autre):
#|         si soi.nombre_registres != autre.nombre_registres:
#|             lever ErreurValeur("les estimateurs doivent avoir la même précision")
#|         pour i dans intervalle(soi.nombre_registres):
#|             si autre.registres[i] > soi.registres[i]:
#|                 soi.registres[i] = autre.registres[i]
#|         soi.ajouts += autre.ajouts
#|
#|     def vider(soi):
#|         pour i dans intervalle(soi.nombre_registres):
#|             soi.registres[i] = 0
#|         soi.ajouts = 0
#|
#|
#| class MinHash:
#|     """Signature MinHash pour estimer la similarité de Jaccard entre ensembles."""
#|
#|     def __init__(soi, nombre=128):
#|         si type(nombre) != type(0) ou nombre <= 0:
#|             lever ErreurValeur("nombre doit être strictement positif")
#|         soi.nombre = nombre
#|         soi.infini = 4611686018427387904
#|         soi.signature = []
#|         pour i dans intervalle(nombre):
#|             soi.signature.ajouter(soi.infini)
#|         soi.elements = {}
#|         soi.ajoutes = 0
#|
#|     def ajouter(soi, element):
#|         texte = _texte(element)
#|         si texte dans soi.elements:
#|             retourner
#|         soi.elements[texte] = Vrai
#|         soi.ajoutes += 1
#|         pour i dans intervalle(soi.nombre):
#|             graine = (i * 2654435761) & _MASQUE32
#|             h = _hacher(texte, graine)
#|             si h < soi.signature[i]:
#|                 soi.signature[i] = h
#|
#|     def similarite(soi, autre):
#|         si soi.nombre != autre.nombre:
#|             lever ErreurValeur("les signatures doivent avoir la même taille")
#|         si soi.ajoutes == 0 et autre.ajoutes == 0:
#|             retourner 1.0
#|         egales = 0
#|         pour i dans intervalle(soi.nombre):
#|             si soi.signature[i] == autre.signature[i]:
#|                 egales += 1
#|         retourner egales / soi.nombre
#|
#|     def vider(soi):
#|         pour i dans intervalle(soi.nombre):
#|             soi.signature[i] = soi.infini
#|         soi.elements = {}
#|         soi.ajoutes = 0
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
