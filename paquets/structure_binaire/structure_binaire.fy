#@@FRYFRI:PAQUET structure_binaire@@
# ==========================================================================
# FRYFRI — paquet « structure_binaire »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/structure_binaire/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer structure_binaire » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_structure_binaire():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "structure_binaire")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "structure_binaire.fy")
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

installer_structure_binaire()
afficher("Paquet « structure_binaire » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER structure_binaire.fy@@
#| """Paquet structure_binaire : entiers, flottants et varints en octets.
#|
#| Inspiré de struct. Les entiers sont codés en grand ou petit-boutisme avec
#| signe optionnel, les varints utilisent LEB128, et les flottants suivent IEEE
#| 754 (32 et 64 bits). Les données circulent sous forme de listes d'octets ou
#| d'objets octets, sans accès disque.
#|
#| Utilisation :
#|     importer structure_binaire
#|     octets = structure_binaire.encoder_entier(258, 2, "grand")
#|     afficher(structure_binaire.decoder_entier(octets, "grand"))
#| """
#|
#| importer math
#|
#|
#| def _octets_liste(donnees):
#|     si type(donnees) == type([]):
#|         pour element dans donnees:
#|             si type(element) != type(0) ou element < 0 ou element > 255:
#|                 lever ErreurValeur("un octet doit être un entier entre 0 et 255")
#|         retourner donnees
#|     resultat = []
#|     pour element dans donnees:
#|         si type(element) != type(0) ou element < 0 ou element > 255:
#|             lever ErreurValeur("un octet doit être un entier entre 0 et 255")
#|         resultat.ajouter(element)
#|     retourner resultat
#|
#|
#| def encoder_entier(valeur, taille=4, ordre="grand", signe=Vrai):
#|     """Code un entier sur taille octets (grand ou petit-boutisme), sans dépasser 64 bits."""
#|     si type(valeur) != type(0):
#|         lever ErreurType("valeur doit être un entier")
#|     si type(taille) != type(0) ou taille <= 0 ou taille > 8:
#|         lever ErreurValeur("taille doit être un entier compris entre 1 et 8")
#|     si ordre != "grand" et ordre != "petit":
#|         lever ErreurValeur("ordre doit être « grand » ou « petit »")
#|     si signe:
#|         si taille < 8:
#|             minimum = -(1 << (8 * taille - 1))
#|             maximum = (1 << (8 * taille - 1)) - 1
#|             si valeur < minimum ou valeur > maximum:
#|                 lever ErreurValeur("entier signé hors limites pour " + chaine(taille) + " octet(s)")
#|     sinon:
#|         si valeur < 0:
#|             lever ErreurValeur("un entier non signé ne peut pas être négatif")
#|         si taille < 8 et valeur >= (1 << (8 * taille)):
#|             lever ErreurValeur("entier non signé hors limites pour " + chaine(taille) + " octet(s)")
#|     octets = []
#|     si valeur >= 0:
#|         reste = valeur
#|         pour i dans intervalle(taille):
#|             octets.ajouter(reste % 256)
#|             reste = reste // 256
#|     sinon:
#|         # Complément à deux sans jamais manipuler 2^64 : on code -valeur - 1 puis on inverse.
#|         reste = -(valeur + 1)
#|         pour i dans intervalle(taille):
#|             octets.ajouter(reste % 256)
#|             reste = reste // 256
#|         pour i dans intervalle(taille):
#|             octets[i] = 255 - octets[i]
#|     si ordre == "grand":
#|         octets.inverser()
#|     retourner octets
#|
#|
#| def decoder_entier(donnees, ordre="grand", signe=Faux):
#|     """Décode un entier depuis des octets (1 à 8 octets)."""
#|     octets_liste = _octets_liste(donnees)
#|     n = longueur(octets_liste)
#|     si n == 0:
#|         lever ErreurValeur("au moins un octet est nécessaire")
#|     si n > 8:
#|         lever ErreurValeur("un entier sur plus de 8 octets n'est pas pris en charge")
#|     si ordre != "grand" et ordre != "petit":
#|         lever ErreurValeur("ordre doit être « grand » ou « petit »")
#|     octets = octets_liste
#|     si ordre == "grand":
#|         octets = octets_liste[::-1]
#|     negatif = signe et (octets[n - 1] & 128) != 0
#|     si negatif:
#|         valeur = 0
#|         facteur = 1
#|         pour i dans intervalle(n):
#|             octet = 255 - octets[i]
#|             si i == n - 1:
#|                 octet = octet & 127
#|             valeur += octet * facteur
#|             si i < n - 1:
#|                 facteur = facteur * 256
#|         si valeur == 9223372036854775807:
#|             retourner -9223372036854775807 - 1
#|         retourner -(valeur + 1)
#|     valeur = 0
#|     facteur = 1
#|     dernier = n - 1
#|     pour i dans intervalle(n):
#|         octet = octets[i]
#|         si i == dernier et n == 8 et octet >= 128:
#|             lever ErreurValeur("entier non signé trop grand pour Frython sur 8 octets")
#|         valeur += octet * facteur
#|         si i < dernier:
#|             facteur = facteur * 256
#|     retourner valeur
#|
#|
#| def encoder_entiers(valeurs, taille=4, ordre="grand", signe=Vrai):
#|     resultat = []
#|     pour valeur dans valeurs:
#|         pour octet dans encoder_entier(valeur, taille, ordre, signe):
#|             resultat.ajouter(octet)
#|     retourner resultat
#|
#|
#| def decoder_entiers(donnees, taille=4, ordre="grand", signe=Faux):
#|     octets_liste = _octets_liste(donnees)
#|     si taille <= 0:
#|         lever ErreurValeur("taille doit être strictement positive")
#|     si longueur(octets_liste) % taille != 0:
#|         lever ErreurValeur("le nombre d'octets n'est pas un multiple de la taille")
#|     resultat = []
#|     i = 0
#|     tantque i < longueur(octets_liste):
#|         resultat.ajouter(decoder_entier(octets_liste[i:i + taille], ordre, signe))
#|         i += taille
#|     retourner resultat
#|
#|
#| def encoder_varint(valeur):
#|     """Code un entier positif ou nul en LEB128 non signé."""
#|     si type(valeur) != type(0) or valeur < 0:
#|         lever ErreurValeur("un varint non signé doit être un entier positif ou nul")
#|     resultat = []
#|     tantque Vrai:
#|         octet = valeur & 127
#|         valeur = valeur >> 7
#|         si valeur != 0:
#|             resultat.ajouter(octet | 128)
#|         sinon:
#|             resultat.ajouter(octet)
#|             retourner resultat
#|
#|
#| def decoder_varint(donnees, position=0):
#|     """Décode un varint et renvoie (valeur, position_suivante)."""
#|     octets_liste = _octets_liste(donnees)
#|     si position < 0 ou position >= longueur(octets_liste):
#|         lever ErreurValeur("position hors limites")
#|     valeur = 0
#|     decalage = 0
#|     tantque Vrai:
#|         si position >= longueur(octets_liste):
#|             lever ErreurValeur("varint tronqué")
#|         octet = octets_liste[position]
#|         position += 1
#|         valeur = valeur | ((octet & 127) << decalage)
#|         si (octet & 128) == 0:
#|             retourner (valeur, position)
#|         decalage += 7
#|         si decalage > 63:
#|             lever ErreurValeur("varint trop long")
#|
#|
#| def encoder_zigzag(valeur):
#|     """Transforme un entier signé en entier non signé (0, -1, 1, -2...)."""
#|     si valeur >= 0:
#|         retourner valeur * 2
#|     retourner -valeur * 2 - 1
#|
#|
#| def decoder_zigzag(valeur):
#|     si valeur & 1:
#|         retourner -((valeur + 1) // 2)
#|     retourner valeur // 2
#|
#|
#| def hexadecimal(donnees, separateur=""):
#|     """Convertit des octets en texte hexadécimal minuscule."""
#|     octets_liste = _octets_liste(donnees)
#|     symboles = "0123456789abcdef"
#|     morceaux = []
#|     pour i dans intervalle(longueur(octets_liste)):
#|         octet = octets_liste[i]
#|         morceaux.ajouter(symboles[octet // 16] + symboles[octet % 16])
#|     retourner separateur.joindre(morceaux)
#|
#|
#| def depuis_hexadecimal(texte):
#|     """Convertit un texte hexadécimal (espaces tolérés) en liste d'octets."""
#|     si type(texte) != type(""):
#|         lever ErreurType("depuis_hexadecimal attend une chaîne")
#|     propre = []
#|     pour c dans texte:
#|         si c != " " et c != "\n" et c != "\t" et c != ":" et c != "-":
#|             propre.ajouter(c)
#|     si longueur(propre) % 2 != 0:
#|         lever ErreurValeur("un nombre pair de chiffres hexadécimaux est attendu")
#|     resultat = []
#|     i = 0
#|     tantque i < longueur(propre):
#|         valeur = 0
#|         pour j dans intervalle(2):
#|             c = ordinal(propre[i + j])
#|             d = -1
#|             si c >= 48 et c <= 57:
#|                 d = c - 48
#|             sinonsi c >= 65 et c <= 70:
#|                 d = c - 55
#|             sinonsi c >= 97 et c <= 102:
#|                 d = c - 87
#|             si d < 0:
#|                 lever ErreurValeur("caractère hexadécimal invalide : " + propre[i + j])
#|             valeur = valeur * 16 + d
#|         resultat.ajouter(valeur)
#|         i += 2
#|     retourner resultat
#|
#|
#| def _octets_flottant32(total):
#|     retourner [(total >> 24) & 255, (total >> 16) & 255, (total >> 8) & 255, total & 255]
#|
#|
#| def encoder_flottant32(x):
#|     """Code un flottant IEEE 754 simple précision en 4 octets (grand-boutisme)."""
#|     si type(x) != type(0) and type(x) != type(0.0):
#|         lever ErreurType("un nombre est attendu")
#|     x = decimal(x)
#|     signe = 0
#|     si x < 0:
#|         signe = 1
#|         x = -x
#|     si x != x:
#|         retourner _octets_flottant32((signe << 31) | (255 << 23) | (1 << 22))
#|     si x > 3.4e38:
#|         retourner _octets_flottant32((signe << 31) | (255 << 23))
#|     si x == 0.0:
#|         retourner _octets_flottant32(signe << 31)
#|     e = math.plancher(math.log(x) / math.log(2.0))
#|     tantque x >= 2.0 ** (e + 1):
#|         e += 1
#|     tantque x < 2.0 ** e:
#|         e -= 1
#|     exposant = e + 127
#|     si exposant <= 0:
#|         mantisse = math.plancher(x / (2.0 ** -126) * (1 << 23) + 0.5)
#|         exposant = 0
#|     sinon:
#|         mantisse = math.plancher((x / (2.0 ** e) - 1.0) * (1 << 23) + 0.5)
#|         si mantisse >= (1 << 23):
#|             mantisse = 0
#|             exposant += 1
#|     si exposant >= 255:
#|         exposant = 255
#|         mantisse = 0
#|     retourner _octets_flottant32((signe << 31) | (exposant << 23) | mantisse)
#|
#|
#| def decoder_flottant32(donnees):
#|     """Décode un flottant IEEE 754 simple précision depuis 4 octets."""
#|     octets = _octets_liste(donnees)
#|     si longueur(octets) != 4:
#|         lever ErreurValeur("un flottant 32 bits fait exactement 4 octets")
#|     total = (octets[0] << 24) | (octets[1] << 16) | (octets[2] << 8) | octets[3]
#|     signe = (total >> 31) & 1
#|     exposant = (total >> 23) & 255
#|     mantisse = total & 8388607
#|     si exposant == 255:
#|         si mantisse == 0:
#|             si signe == 1:
#|                 retourner -math.inf
#|             retourner math.inf
#|         retourner math.nan
#|     si exposant == 0:
#|         valeur = (mantisse / 8388608.0) * (2.0 ** -126)
#|     sinon:
#|         valeur = (1.0 + mantisse / 8388608.0) * (2.0 ** (exposant - 127))
#|     si signe == 1:
#|         retourner -valeur
#|     retourner valeur
#|
#|
#| def _octets_flottant64(signe, exposant, mantisse):
#|     octets = []
#|     octets.ajouter((signe << 7) | ((exposant >> 4) & 127))
#|     octets.ajouter(((exposant & 15) << 4) | ((mantisse >> 48) & 15))
#|     decalages = [40, 32, 24, 16, 8, 0]
#|     pour d dans decalages:
#|         octets.ajouter((mantisse >> d) & 255)
#|     retourner octets
#|
#|
#| def encoder_flottant64(x):
#|     """Code un flottant IEEE 754 double précision en 8 octets (grand-boutisme)."""
#|     si type(x) != type(0) and type(x) != type(0.0):
#|         lever ErreurType("un nombre est attendu")
#|     x = decimal(x)
#|     signe = 0
#|     si x < 0:
#|         signe = 1
#|         x = -x
#|     si x != x:
#|         retourner _octets_flottant64(signe, 2047, 1 << 51)
#|     si x > 1.7e308:
#|         retourner _octets_flottant64(signe, 2047, 0)
#|     si x == 0.0:
#|         retourner _octets_flottant64(signe, 0, 0)
#|     e = math.plancher(math.log(x) / math.log(2.0))
#|     tantque x >= 2.0 ** (e + 1):
#|         e += 1
#|     tantque x < 2.0 ** e:
#|         e -= 1
#|     exposant = e + 1023
#|     si exposant <= 0:
#|         mantisse = math.plancher(x / (2.0 ** -1022) * (1 << 52) + 0.5)
#|         exposant = 0
#|     sinon:
#|         mantisse = math.plancher((x / (2.0 ** e) - 1.0) * (1 << 52) + 0.5)
#|         si mantisse >= (1 << 52):
#|             mantisse = 0
#|             exposant += 1
#|     si exposant >= 2047:
#|         exposant = 2047
#|         mantisse = 0
#|     retourner _octets_flottant64(signe, exposant, mantisse)
#|
#|
#| def decoder_flottant64(donnees):
#|     """Décode un flottant IEEE 754 double précision depuis 8 octets."""
#|     octets = _octets_liste(donnees)
#|     si longueur(octets) != 8:
#|         lever ErreurValeur("un flottant 64 bits fait exactement 8 octets")
#|     signe = (octets[0] >> 7) & 1
#|     exposant = ((octets[0] & 127) << 4) | ((octets[1] >> 4) & 15)
#|     mantisse = octets[1] & 15
#|     pour i dans intervalle(2, 8):
#|         mantisse = (mantisse << 8) | octets[i]
#|     si exposant == 2047:
#|         si mantisse == 0:
#|             si signe == 1:
#|                 retourner -math.inf
#|             retourner math.inf
#|         retourner math.nan
#|     si exposant == 0:
#|         valeur = (mantisse / 4503599627370496.0) * (2.0 ** -1022)
#|     sinon:
#|         valeur = (1.0 + mantisse / 4503599627370496.0) * (2.0 ** (exposant - 1023))
#|     si signe == 1:
#|         retourner -valeur
#|     retourner valeur
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
