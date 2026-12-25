#@@FRYFRI:PAQUET chiffrement@@
# ==========================================================================
# FRYFRI — paquet « chiffrement »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/chiffrement/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer chiffrement » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_chiffrement():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "chiffrement")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "chiffrement.fy")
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

installer_chiffrement()
afficher("Paquet « chiffrement » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER chiffrement.fy@@
#| """Paquet chiffrement : encodages, chiffres classiques et signatures.
#|
#| Inspiré de cryptography, écrit en Frython pur avec le module natif empreintes
#| pour SHA-256. Les fonctions couvrent Base64, l'hexadécimal, César, Vigenère,
#| XOR à flux répété, empreinte, signature à clé partagée et dérivation de clé.
#| Ces algorithmes sont pédagogiques : ils ne remplacent pas une bibliothèque
#| cryptographique éprouvée pour protéger de vrais secrets.
#|
#| Utilisation :
#|     importer chiffrement
#|     texte = chiffrement.chiffrer_cesar("Bonjour", 3)
#|     afficher(chiffrement.dechiffrer_cesar(texte, 3))
#| """
#|
#| importer empreintes
#|
#| _BASE64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
#| _HEX = "0123456789abcdef"
#|
#|
#| def _index_symbole(symbole, table):
#|     pour i dans intervalle(longueur(table)):
#|         si table[i] == symbole:
#|             retourner i
#|     retourner -1
#|
#|
#| def _valeur_hex(c):
#|     code = ordinal(c)
#|     si code >= 48 et code <= 57:
#|         retourner code - 48
#|     si code >= 97 et code <= 102:
#|         retourner code - 87
#|     si code >= 65 et code <= 70:
#|         retourner code - 55
#|     retourner -1
#|
#|
#| def _hex_octet(valeur):
#|     retourner _HEX[entier(valeur / 16)] + _HEX[valeur % 16]
#|
#|
#| def _decaler_lettre(c, decalage):
#|     code = ordinal(c)
#|     si code >= 65 et code <= 90:
#|         retourner caractere(65 + (code - 65 + decalage) % 26)
#|     si code >= 97 et code <= 122:
#|         retourner caractere(97 + (code - 97 + decalage) % 26)
#|     retourner c
#|
#|
#| def encoder_base64(texte):
#|     """Encode un texte UTF-8 en Base64 standard avec remplissage « = »."""
#|     si type(texte) != type(""):
#|         lever ErreurType("encoder_base64 attend une chaîne")
#|     donnees = texte.encoder("utf-8")
#|     liste = []
#|     pour b dans donnees:
#|         liste.ajouter(b)
#|     morceaux = []
#|     i = 0
#|     n = longueur(liste)
#|     tantque i < n:
#|         reste = n - i
#|         b0 = liste[i]
#|         b1 = 0
#|         b2 = 0
#|         si reste >= 2:
#|             b1 = liste[i + 1]
#|         si reste >= 3:
#|             b2 = liste[i + 2]
#|         morceaux.ajouter(_BASE64[entier(b0 / 4)])
#|         morceaux.ajouter(_BASE64[(b0 % 4) * 16 + entier(b1 / 16)])
#|         si reste >= 2:
#|             morceaux.ajouter(_BASE64[(b1 % 16) * 4 + entier(b2 / 64)])
#|         sinon:
#|             morceaux.ajouter("=")
#|         si reste >= 3:
#|             morceaux.ajouter(_BASE64[b2 % 64])
#|         sinon:
#|             morceaux.ajouter("=")
#|         i += 3
#|     retourner "".joindre(morceaux)
#|
#|
#| def decoder_base64(texte):
#|     """Décode un texte Base64 standard en chaîne UTF-8."""
#|     si type(texte) != type(""):
#|         lever ErreurType("decoder_base64 attend une chaîne")
#|     propres = []
#|     pour c dans texte:
#|         si c == " " ou c == "\n" ou c == "\r" ou c == "\t":
#|             continuer
#|         propres.ajouter(c)
#|     si longueur(propres) == 0:
#|         retourner ""
#|     si longueur(propres) % 4 != 0:
#|         lever ErreurValeur("texte Base64 invalide : longueur incorrecte")
#|     liste = []
#|     i = 0
#|     n = longueur(propres)
#|     tantque i < n:
#|         c0 = propres[i]
#|         c1 = propres[i + 1]
#|         c2 = propres[i + 2]
#|         c3 = propres[i + 3]
#|         n0 = _index_symbole(c0, _BASE64)
#|         n1 = _index_symbole(c1, _BASE64)
#|         si n0 < 0 ou n1 < 0:
#|             lever ErreurValeur("texte Base64 invalide : caractère inconnu")
#|         i += 4
#|         si c2 == "=":
#|             si c3 != "=" ou i != n:
#|                 lever ErreurValeur("texte Base64 invalide : remplissage incorrect")
#|             liste.ajouter(n0 * 4 + entier(n1 / 16))
#|         sinonsi c3 == "=":
#|             si i != n:
#|                 lever ErreurValeur("texte Base64 invalide : remplissage incorrect")
#|             n2 = _index_symbole(c2, _BASE64)
#|             si n2 < 0:
#|                 lever ErreurValeur("texte Base64 invalide : caractère inconnu")
#|             liste.ajouter(n0 * 4 + entier(n1 / 16))
#|             liste.ajouter((n1 % 16) * 16 + entier(n2 / 4))
#|         sinon:
#|             n2 = _index_symbole(c2, _BASE64)
#|             n3 = _index_symbole(c3, _BASE64)
#|             si n2 < 0 ou n3 < 0:
#|                 lever ErreurValeur("texte Base64 invalide : caractère inconnu")
#|             liste.ajouter(n0 * 4 + entier(n1 / 16))
#|             liste.ajouter((n1 % 16) * 16 + entier(n2 / 4))
#|             liste.ajouter((n2 % 4) * 64 + n3)
#|     essayer:
#|         retourner octets(liste).decoder("utf-8")
#|     sauf Erreur:
#|         lever ErreurValeur("texte Base64 invalide : octets UTF-8 incorrects")
#|
#|
#| def encoder_hexadecimal(texte):
#|     """Encode un texte UTF-8 en hexadécimal minuscule."""
#|     si type(texte) != type(""):
#|         lever ErreurType("encoder_hexadecimal attend une chaîne")
#|     retourner texte.encoder("utf-8").hexadecimal()
#|
#|
#| def decoder_hexadecimal(texte):
#|     """Décode un texte hexadécimal en chaîne UTF-8."""
#|     si type(texte) != type(""):
#|         lever ErreurType("decoder_hexadecimal attend une chaîne")
#|     si longueur(texte) % 2 != 0:
#|         lever ErreurValeur("texte hexadécimal invalide : longueur impaire")
#|     liste = []
#|     i = 0
#|     tantque i < longueur(texte):
#|         haut = _valeur_hex(texte[i])
#|         bas = _valeur_hex(texte[i + 1])
#|         si haut < 0 ou bas < 0:
#|             lever ErreurValeur("texte hexadécimal invalide : caractère inconnu")
#|         liste.ajouter(haut * 16 + bas)
#|         i += 2
#|     essayer:
#|         retourner octets(liste).decoder("utf-8")
#|     sauf Erreur:
#|         lever ErreurValeur("texte hexadécimal invalide : octets UTF-8 incorrects")
#|
#|
#| def chiffrer_cesar(texte, cle=3):
#|     """Décale chaque lettre de l'alphabet (majuscules et minuscules conservées)."""
#|     si type(texte) != type(""):
#|         lever ErreurType("chiffrer_cesar attend une chaîne")
#|     si type(cle) != type(1):
#|         lever ErreurType("la clé de César doit être un entier")
#|     morceaux = []
#|     pour c dans texte:
#|         morceaux.ajouter(_decaler_lettre(c, cle))
#|     retourner "".joindre(morceaux)
#|
#|
#| def dechiffrer_cesar(texte, cle=3):
#|     """Inverse le chiffrement de César."""
#|     retourner chiffrer_cesar(texte, -cle)
#|
#|
#| def _valeurs_cle(cle):
#|     si type(cle) != type("") or cle == "":
#|         lever ErreurValeur("la clé doit être une chaîne non vide")
#|     valeurs = []
#|     pour c dans cle:
#|         code = ordinal(c)
#|         si code >= 65 et code <= 90:
#|             valeurs.ajouter(code - 65)
#|         sinonsi code >= 97 et code <= 122:
#|             valeurs.ajouter(code - 97)
#|         sinon:
#|             lever ErreurValeur("la clé ne doit contenir que des lettres")
#|     retourner valeurs
#|
#|
#| def _est_lettre(c):
#|     code = ordinal(c)
#|     retourner (code >= 65 et code <= 90) ou (code >= 97 et code <= 122)
#|
#|
#| def chiffrer_vigenere(texte, cle):
#|     """Chiffre par Vigenère : les lettres de la clé avancent sur le texte."""
#|     si type(texte) != type(""):
#|         lever ErreurType("chiffrer_vigenere attend une chaîne")
#|     valeurs = _valeurs_cle(cle)
#|     morceaux = []
#|     position = 0
#|     pour c dans texte:
#|         si _est_lettre(c):
#|             decalage = valeurs[position % longueur(valeurs)]
#|             morceaux.ajouter(_decaler_lettre(c, decalage))
#|             position += 1
#|         sinon:
#|             morceaux.ajouter(c)
#|     retourner "".joindre(morceaux)
#|
#|
#| def dechiffrer_vigenere(texte, cle):
#|     """Inverse le chiffrement de Vigenère."""
#|     si type(texte) != type(""):
#|         lever ErreurType("dechiffrer_vigenere attend une chaîne")
#|     valeurs = _valeurs_cle(cle)
#|     morceaux = []
#|     position = 0
#|     pour c dans texte:
#|         si _est_lettre(c):
#|             decalage = valeurs[position % longueur(valeurs)]
#|             morceaux.ajouter(_decaler_lettre(c, -decalage))
#|             position += 1
#|         sinon:
#|             morceaux.ajouter(c)
#|     retourner "".joindre(morceaux)
#|
#|
#| def _xor_octets(a, b):
#|     resultat = 0
#|     puissance = 1
#|     x = a
#|     y = b
#|     pour i dans intervalle(8):
#|         bit_x = x % 2
#|         bit_y = y % 2
#|         si bit_x != bit_y:
#|             resultat += puissance
#|         x = entier(x / 2)
#|         y = entier(y / 2)
#|         puissance *= 2
#|     retourner resultat
#|
#|
#| def chiffrer_xor(texte, cle):
#|     """Chiffre par XOR avec une clé répétée ; renvoie du hexadécimal."""
#|     si type(texte) != type(""):
#|         lever ErreurType("chiffrer_xor attend une chaîne pour le texte")
#|     si type(cle) != type("") or cle == "":
#|         lever ErreurValeur("la clé XOR doit être une chaîne non vide")
#|     octets_texte = []
#|     pour b dans texte.encoder("utf-8"):
#|         octets_texte.ajouter(b)
#|     octets_cle = []
#|     pour b dans cle.encoder("utf-8"):
#|         octets_cle.ajouter(b)
#|     morceaux = []
#|     pour i dans intervalle(longueur(octets_texte)):
#|         melange = _xor_octets(octets_texte[i], octets_cle[i % longueur(octets_cle)])
#|         morceaux.ajouter(_hex_octet(melange))
#|     retourner "".joindre(morceaux)
#|
#|
#| def dechiffrer_xor(texte_hexadecimal, cle):
#|     """Décode un texte chiffré par chiffrer_xor."""
#|     si type(texte_hexadecimal) != type(""):
#|         lever ErreurType("dechiffrer_xor attend une chaîne hexadécimale")
#|     si type(cle) != type("") or cle == "":
#|         lever ErreurValeur("la clé XOR doit être une chaîne non vide")
#|     si longueur(texte_hexadecimal) % 2 != 0:
#|         lever ErreurValeur("texte hexadécimal invalide : longueur impaire")
#|     octets_texte = []
#|     i = 0
#|     tantque i < longueur(texte_hexadecimal):
#|         haut = _valeur_hex(texte_hexadecimal[i])
#|         bas = _valeur_hex(texte_hexadecimal[i + 1])
#|         si haut < 0 ou bas < 0:
#|             lever ErreurValeur("texte hexadécimal invalide : caractère inconnu")
#|         octets_texte.ajouter(haut * 16 + bas)
#|         i += 2
#|     octets_cle = []
#|     pour b dans cle.encoder("utf-8"):
#|         octets_cle.ajouter(b)
#|     clairs = []
#|     pour j dans intervalle(longueur(octets_texte)):
#|         clairs.ajouter(_xor_octets(octets_texte[j], octets_cle[j % longueur(octets_cle)]))
#|     essayer:
#|         retourner octets(clairs).decoder("utf-8")
#|     sauf Erreur:
#|         lever ErreurValeur("déchiffrement impossible : mauvais texte ou mauvaise clé")
#|
#|
#| def hacher(texte):
#|     """Empreinte SHA-256 hexadécimale d'un texte UTF-8."""
#|     si type(texte) != type(""):
#|         lever ErreurType("hacher attend une chaîne")
#|     retourner empreintes.sha256(texte)
#|
#|
#| def signer(message, cle):
#|     """Signature à clé partagée (double SHA-256 enchaîné), à but pédagogique."""
#|     si type(message) != type("") ou type(cle) != type("") or cle == "":
#|         lever ErreurValeur("message et clé doivent être des chaînes, la clé non vide")
#|     interne = empreintes.sha256(cle + "|" + message)
#|     retourner empreintes.sha256(cle + "|" + interne)
#|
#|
#| def verifier_signature(message, cle, signature):
#|     """Vrai si la signature correspond au message et à la clé."""
#|     si type(signature) != type(""):
#|         retourner Faux
#|     retourner signer(message, cle) == signature
#|
#|
#| def deriver_cle(mot_de_passe, nb_octets=32, sel="frython"):
#|     """Dérive une clé hexadécimale de longueur d'octets demandée."""
#|     si type(mot_de_passe) != type("") or mot_de_passe == "":
#|         lever ErreurValeur("le mot de passe doit être une chaîne non vide")
#|     si type(sel) != type(""):
#|         lever ErreurType("le sel doit être une chaîne")
#|     si type(nb_octets) != type(1) or nb_octets < 1:
#|         lever ErreurValeur("le nombre d'octets doit être un entier strictement positif")
#|     bloc = empreintes.sha256(sel + "|" + mot_de_passe + "|0")
#|     resultat = bloc
#|     compteur = 1
#|     tantque longueur(resultat) < nb_octets * 2:
#|         bloc = empreintes.sha256(bloc + sel + chaine(compteur))
#|         resultat += bloc
#|         compteur += 1
#|     retourner resultat[:nb_octets * 2]
#|
#|
#| def generer_cle(graine=0, nb_octets=32):
#|     """Génère une clé hexadécimale reproductible à partir d'une graine entière."""
#|     si type(graine) != type(1):
#|         lever ErreurType("la graine doit être un entier")
#|     si type(nb_octets) != type(1) or nb_octets < 1:
#|         lever ErreurValeur("le nombre d'octets doit être un entier strictement positif")
#|     etat = (graine * 1103515245 + 12345) % 2147483648
#|     si etat < 0:
#|         etat = -etat
#|     morceaux = []
#|     pour i dans intervalle(nb_octets * 2):
#|         etat = (etat * 1103515245 + 12345) % 2147483648
#|         morceaux.ajouter(_HEX[entier(etat / 65536) % 16])
#|     retourner "".joindre(morceaux)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
