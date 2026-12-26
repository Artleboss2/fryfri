#@@FRYFRI:PAQUET encodage_texte@@
# ==========================================================================
# FRYFRI — paquet « encodage_texte »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/encodage_texte/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer encodage_texte » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_encodage_texte():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "encodage_texte")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "encodage_texte.fy")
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

installer_encodage_texte()
afficher("Paquet « encodage_texte » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER encodage_texte.fy@@
#| """Paquet encodage_texte : encodages, détection et réparation du texte.
#|
#| Inspiré de chardet et ftfy. Le paquet décode et encode UTF-8 (validation
#| stricte avec position de l'erreur), UTF-16, ASCII, Latin-1 et Windows-1252,
#| détecte l'encodage probable d'octets et répare les textes mal décodés
#| (mojibake, par exemple « FranÃ§ais »).
#|
#| Utilisation :
#|     importer encodage_texte
#|     afficher(encodage_texte.reparer_mojibake("FranÃ§ais"))
#| """
#|
#| _CP1252_HAUT = {
#|     128: 8364, 130: 8218, 131: 402, 132: 8222, 133: 8230, 134: 8224, 135: 8225,
#|     136: 710, 137: 8240, 138: 352, 139: 8249, 140: 338, 142: 381, 145: 8216,
#|     146: 8217, 147: 8220, 148: 8221, 149: 8226, 150: 8211, 151: 8212, 152: 732,
#|     153: 8482, 154: 353, 155: 8250, 156: 339, 158: 382, 159: 376,
#| }
#|
#| _CODE_VERS_CP1252 = {}
#|
#|
#| def _table_inverse():
#|     si longueur(_CODE_VERS_CP1252) == 0:
#|         pour octet, code dans _CP1252_HAUT.elements():
#|             _CODE_VERS_CP1252[code] = octet
#|     retourner _CODE_VERS_CP1252
#|
#|
#| def _octets_liste(donnees):
#|     resultat = []
#|     pour element dans donnees:
#|         si type(element) != type(0) or element < 0 ou element > 255:
#|             lever ErreurValeur("un octet doit être un entier entre 0 et 255")
#|         resultat.ajouter(element)
#|     retourner resultat
#|
#|
#| def _hex2(valeur):
#|     symboles = "0123456789abcdef"
#|     retourner symboles[valeur // 16] + symboles[valeur % 16]
#|
#|
#| def decoder_utf8(donnees):
#|     """Décode UTF-8 strictement, avec la position exacte d'une erreur."""
#|     octets_liste = _octets_liste(donnees)
#|     morceaux = []
#|     i = 0
#|     n = longueur(octets_liste)
#|     tantque i < n:
#|         b = octets_liste[i]
#|         si b < 128:
#|             morceaux.ajouter(caractere(b))
#|             i += 1
#|             continuer
#|         besoin = 0
#|         code = 0
#|         si b >= 194 et b <= 223:
#|             besoin = 1
#|             code = b & 31
#|         sinonsi b >= 224 et b <= 239:
#|             besoin = 2
#|             code = b & 15
#|         sinonsi b >= 240 et b <= 244:
#|             besoin = 3
#|             code = b & 7
#|         sinon:
#|             lever ErreurValeur("UTF-8 invalide : octet 0x" + _hex2(b) + " à la position " + chaine(i))
#|         si i + besoin >= n:
#|             lever ErreurValeur("UTF-8 tronqué à la position " + chaine(i))
#|         pour k dans intervalle(1, besoin + 1):
#|             suivant = octets_liste[i + k]
#|             si (suivant & 192) != 128:
#|                 lever ErreurValeur("UTF-8 invalide : octet de continuation 0x" + _hex2(suivant) + " à la position " + chaine(i + k))
#|             code = (code << 6) | (suivant & 63)
#|         si besoin == 2 et code < 2048:
#|             lever ErreurValeur("UTF-8 invalide : séquence trop longue à la position " + chaine(i))
#|         si besoin == 3 et code < 65536:
#|             lever ErreurValeur("UTF-8 invalide : séquence trop longue à la position " + chaine(i))
#|         si code >= 55296 et code <= 57343:
#|             lever ErreurValeur("UTF-8 invalide : demi-couple UTF-16 à la position " + chaine(i))
#|         si code > 1114111:
#|             lever ErreurValeur("UTF-8 invalide : code au-delà de U+10FFFF à la position " + chaine(i))
#|         morceaux.ajouter(caractere(code))
#|         i += besoin + 1
#|     retourner "".joindre(morceaux)
#|
#|
#| def decoder_utf16(donnees, petit_boutisme=Vrai):
#|     """Décode UTF-16 LE ou BE avec gestion des paires de substitution."""
#|     octets_liste = _octets_liste(donnees)
#|     si longueur(octets_liste) % 2 != 0:
#|         lever ErreurValeur("UTF-16 invalide : nombre impair d'octets")
#|     morceaux = []
#|     i = 0
#|     tantque i < longueur(octets_liste):
#|         a = octets_liste[i]
#|         b = octets_liste[i + 1]
#|         si petit_boutisme:
#|             unite = a + b * 256
#|         sinon:
#|             unite = a * 256 + b
#|         si unite >= 55296 et unite <= 56319:
#|             si i + 3 >= longueur(octets_liste):
#|                 lever ErreurValeur("UTF-16 tronqué à la position " + chaine(i))
#|             c = octets_liste[i + 2]
#|             d = octets_liste[i + 3]
#|             si petit_boutisme:
#|                 bas = c + d * 256
#|             sinon:
#|                 bas = c * 256 + d
#|             si bas < 56320 ou bas > 57343:
#|                 lever ErreurValeur("UTF-16 invalide : paire de substitution incorrecte à la position " + chaine(i))
#|             code = 65536 + ((unite - 55296) * 1024) + (bas - 56320)
#|             morceaux.ajouter(caractere(code))
#|             i += 4
#|         sinonsi unite >= 56320 et unite <= 57343:
#|             lever ErreurValeur("UTF-16 invalide : substitution basse isolée à la position " + chaine(i))
#|         sinon:
#|             morceaux.ajouter(caractere(unite))
#|             i += 2
#|     retourner "".joindre(morceaux)
#|
#|
#| def decoder_cp1252(donnees):
#|     morceaux = []
#|     pour octet dans _octets_liste(donnees):
#|         si octet >= 128 et octet <= 159:
#|             si octet dans _CP1252_HAUT:
#|                 morceaux.ajouter(caractere(_CP1252_HAUT[octet]))
#|             sinon:
#|                 morceaux.ajouter(caractere(octet))
#|         sinon:
#|             morceaux.ajouter(caractere(octet))
#|     retourner "".joindre(morceaux)
#|
#|
#| def decoder_latin1(donnees):
#|     morceaux = []
#|     pour octet dans _octets_liste(donnees):
#|         morceaux.ajouter(caractere(octet))
#|     retourner "".joindre(morceaux)
#|
#|
#| def decoder_ascii(donnees):
#|     morceaux = []
#|     pour i dans intervalle(longueur(donnees)):
#|         octet = donnees[i]
#|         si octet > 127:
#|             lever ErreurValeur("ASCII invalide : octet 0x" + _hex2(octet) + " à la position " + chaine(i))
#|         morceaux.ajouter(caractere(octet))
#|     retourner "".joindre(morceaux)
#|
#|
#| def _normaliser_encodage(encodage):
#|     retourner encodage.majuscule().remplacer("_", "-")
#|
#|
#| def decoder_octets(donnees, encodage=Rien):
#|     """Décode des octets selon l'encodage donné, ou détecté s'il est omis."""
#|     octets_liste = _octets_liste(donnees)
#|     si encodage == Rien:
#|         encodage = detecter_encodage(octets_liste)
#|     nom = _normaliser_encodage(encodage)
#|     si nom == "UTF-8" ou nom == "UTF8":
#|         retourner decoder_utf8(octets_liste)
#|     si nom == "UTF-8-SIG":
#|         si longueur(octets_liste) >= 3 et octets_liste[0] == 239 et octets_liste[1] == 187 et octets_liste[2] == 191:
#|             retourner decoder_utf8(octets_liste[3:])
#|         retourner decoder_utf8(octets_liste)
#|     si nom == "UTF-16-LE" ou nom == "UTF16LE":
#|         si longueur(octets_liste) >= 2 et octets_liste[0] == 255 et octets_liste[1] == 254:
#|             octets_liste = octets_liste[2:]
#|         retourner decoder_utf16(octets_liste, Vrai)
#|     si nom == "UTF-16-BE" ou nom == "UTF16BE":
#|         si longueur(octets_liste) >= 2 et octets_liste[0] == 254 et octets_liste[1] == 255:
#|             octets_liste = octets_liste[2:]
#|         retourner decoder_utf16(octets_liste, Faux)
#|     si nom == "ASCII" ou nom == "US-ASCII":
#|         retourner decoder_ascii(octets_liste)
#|     si nom == "LATIN-1" ou nom == "ISO-8859-1":
#|         retourner decoder_latin1(octets_liste)
#|     si nom == "CP1252" ou nom == "WINDOWS-1252" ou nom == "WIN1252":
#|         retourner decoder_cp1252(octets_liste)
#|     lever ErreurValeur("encodage non pris en charge : " + chaine(encodage))
#|
#|
#| def encoder_texte(texte, encodage="utf-8"):
#|     """Encode une chaîne en liste d'octets."""
#|     si type(texte) != type(""):
#|         lever ErreurType("encoder_texte attend une chaîne")
#|     nom = _normaliser_encodage(encodage)
#|     resultat = []
#|     si nom == "UTF-8" ou nom == "UTF8":
#|         donnees = texte.encoder("utf-8")
#|         pour octet dans donnees:
#|             resultat.ajouter(octet)
#|         retourner resultat
#|     si nom == "UTF-8-SIG":
#|         resultat.ajouter(239)
#|         resultat.ajouter(187)
#|         resultat.ajouter(191)
#|         donnees = texte.encoder("utf-8")
#|         pour octet dans donnees:
#|             resultat.ajouter(octet)
#|         retourner resultat
#|     si nom == "UTF-16-LE" ou nom == "UTF16LE" ou nom == "UTF-16-BE" or nom == "UTF16BE":
#|         petit = nom == "UTF-16-LE" ou nom == "UTF16LE"
#|         pour c dans texte:
#|             code = ordinal(c)
#|             unites = []
#|             si code <= 65535:
#|                 unites.ajouter(code)
#|             sinon:
#|                 code -= 65536
#|                 unites.ajouter(55296 + (code // 1024))
#|                 unites.ajouter(56320 + (code % 1024))
#|             pour unite dans unites:
#|                 si petit:
#|                     resultat.ajouter(unite & 255)
#|                     resultat.ajouter(unite // 256)
#|                 sinon:
#|                     resultat.ajouter(unite // 256)
#|                     resultat.ajouter(unite & 255)
#|         retourner resultat
#|     si nom == "ASCII" ou nom == "US-ASCII":
#|         pour i dans intervalle(longueur(texte)):
#|             code = ordinal(texte[i])
#|             si code > 127:
#|                 lever ErreurValeur("caractère non ASCII à la position " + chaine(i) + " : " + texte[i])
#|             resultat.ajouter(code)
#|         retourner resultat
#|     si nom == "LATIN-1" ou nom == "ISO-8859-1":
#|         pour i dans intervalle(longueur(texte)):
#|             code = ordinal(texte[i])
#|             si code > 255:
#|                 lever ErreurValeur("caractère hors Latin-1 à la position " + chaine(i) + " : " + texte[i])
#|             resultat.ajouter(code)
#|         retourner resultat
#|     si nom == "CP1252" ou nom == "WINDOWS-1252" ou nom == "WIN1252":
#|         inverse = _table_inverse()
#|         pour i dans intervalle(longueur(texte)):
#|             code = ordinal(texte[i])
#|             si code <= 255 and non (code >= 128 et code <= 159):
#|                 resultat.ajouter(code)
#|             sinonsi code dans inverse:
#|                 resultat.ajouter(inverse[code])
#|             sinon:
#|                 lever ErreurValeur("caractère hors Windows-1252 à la position " + chaine(i) + " : " + texte[i])
#|         retourner resultat
#|     lever ErreurValeur("encodage non pris en charge : " + chaine(encodage))
#|
#|
#| def valider_utf8(donnees):
#|     """Vrai si les octets forment un texte UTF-8 valide."""
#|     essayer:
#|         decoder_utf8(donnees)
#|         retourner Vrai
#|     sauf ErreurValeur:
#|         retourner Faux
#|
#|
#| def detecter_encodage(donnees):
#|     """Devine l'encodage probable : utf-8-sig, utf-16-le/be, ascii, utf-8, cp1252 ou latin-1."""
#|     octets_liste = _octets_liste(donnees)
#|     si longueur(octets_liste) >= 3 et octets_liste[0] == 239 et octets_liste[1] == 187 et octets_liste[2] == 191:
#|         retourner "utf-8-sig"
#|     si longueur(octets_liste) >= 2 et octets_liste[0] == 255 et octets_liste[1] == 254:
#|         retourner "utf-16-le"
#|     si longueur(octets_liste) >= 2 et octets_liste[0] == 254 et octets_liste[1] == 255:
#|         retourner "utf-16-be"
#|     tous_ascii = Vrai
#|     contient_haut = Faux
#|     contient_cp1252 = Faux
#|     pour octet dans octets_liste:
#|         si octet >= 128:
#|             tous_ascii = Faux
#|             contient_haut = Vrai
#|             si octet >= 128 et octet <= 159:
#|                 contient_cp1252 = Vrai
#|     si tous_ascii:
#|         retourner "ascii"
#|     si valider_utf8(octets_liste):
#|         retourner "utf-8"
#|     si contient_cp1252:
#|         retourner "cp1252"
#|     si contient_haut:
#|         retourner "latin-1"
#|     retourner "ascii"
#|
#|
#| def reparer_mojibake(texte, essais=3):
#|     """Répare un texte UTF-8 décodé à tort en Windows-1252/Latin-1."""
#|     si type(texte) != type(""):
#|         lever ErreurType("reparer_mojibake attend une chaîne")
#|     courant = texte
#|     pour tentative dans intervalle(essais):
#|         octets_liste = []
#|         possible = Vrai
#|         pour c dans courant:
#|             code = ordinal(c)
#|             si code <= 255 and non (code >= 128 et code <= 159):
#|                 octets_liste.ajouter(code)
#|             sinonsi code dans _table_inverse():
#|                 octets_liste.ajouter(_table_inverse()[code])
#|             sinon:
#|                 possible = Faux
#|                 casser
#|         si non possible:
#|             casser
#|         contient_haut = Faux
#|         pour octet dans octets_liste:
#|             si octet >= 128:
#|                 contient_haut = Vrai
#|                 casser
#|         si non contient_haut:
#|             casser
#|         essayer:
#|             repare = decoder_utf8(octets_liste)
#|         sauf ErreurValeur:
#|             casser
#|         si repare == courant:
#|             casser
#|         courant = repare
#|     retourner courant
#|
#|
#| def analyser_octets(donnees):
#|     """Résumé : longueur, BOM, validité UTF-8 et encodage détecté."""
#|     octets_liste = _octets_liste(donnees)
#|     bom = "aucun"
#|     si longueur(octets_liste) >= 3 et octets_liste[0] == 239 et octets_liste[1] == 187 et octets_liste[2] == 191:
#|         bom = "utf-8"
#|     sinonsi longueur(octets_liste) >= 2 et octets_liste[0] == 255 et octets_liste[1] == 254:
#|         bom = "utf-16-le"
#|     sinonsi longueur(octets_liste) >= 2 et octets_liste[0] == 254 et octets_liste[1] == 255:
#|         bom = "utf-16-be"
#|     retourner {
#|         "longueur": longueur(octets_liste),
#|         "bom": bom,
#|         "utf8_valide": valider_utf8(octets_liste),
#|         "encodage": detecter_encodage(octets_liste),
#|     }
#|
#|
#| def nettoyer_texte(texte, remplacement=" "):
#|     """Remplace les caractères de contrôle et retire le BOM U+FEFF."""
#|     resultat = []
#|     pour c dans texte:
#|         code = ordinal(c)
#|         si code == 65279:
#|             continuer
#|         si (code < 32 et c != "\n" et c != "\r" et c != "\t") or code == 127:
#|             resultat.ajouter(remplacement)
#|         sinon:
#|             resultat.ajouter(c)
#|     retourner "".joindre(resultat)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
