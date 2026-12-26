#@@FRYFRI:PAQUET jetons@@
# ==========================================================================
# FRYFRI — paquet « jetons »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/jetons/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer jetons » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_jetons():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "jetons")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "jetons.fy")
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

installer_jetons()
afficher("Paquet « jetons » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER jetons.fy@@
#| """Paquet jetons : jetons JWT signés en HS256, vérifiés sans dépendance.
#|
#| Inspiré de PyJWT et jose. Le paquet contient son propre SHA-256, son HMAC,
#| son base64url, son UTF-8 et son analyseur JSON : aucune dépendance, aucun
#| accès disque, aucun traitement dynamique. Seul HS256 est accepté ; les
#| jetons « none » ou avec un autre algorithme sont refusés avant toute
#| confiance dans la charge. Les revendications exp, nbf, iss, aud peuvent
#| être contrôlées, avec tolérance d'horloge optionnelle.
#|
#| Utilisation :
#|     importer jetons
#|     jeton = jetons.signer({"sous": "utilisateur-42", "exp": 2000000000}, "secret")
#|     charge = jetons.verifier(jeton, "secret")
#| """
#|
#| importer math
#| importer temps
#|
#| _M32 = 4294967295
#| _HEX = "0123456789abcdef"
#| _ALPHABET_B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
#|
#| _K = [
#|     1116352408, 1899447441, 3049323471, 3921009573, 961987163, 1508970993, 2453635748, 2870763221,
#|     3624381080, 310598401, 607225278, 1426881987, 1925078388, 2162078206, 2614888103, 3248222580,
#|     3835390401, 4022224774, 264347078, 604807628, 770255983, 1249150122, 1555081692, 1996064986,
#|     2554220882, 2821834349, 2952996808, 3210313671, 3336571891, 3584528711, 113926993, 338241895,
#|     666307205, 773529912, 1294757372, 1396182291, 1695183700, 1986661051, 2177026350, 2456956037,
#|     2730485921, 2820302411, 3259730800, 3345764771, 3516065817, 3600352804, 4094571909, 275423344,
#|     430227734, 506948616, 659060556, 883997877, 958139571, 1322822218, 1537002063, 1747873779,
#|     1955562222, 2024104815, 2227730452, 2361852424, 2428436474, 2756734187, 3204031479, 3329325298,
#| ]
#|
#|
#| def _rotr(x, n):
#|     retourner ((x >> n) | ((x << (32 - n)) & _M32)) & _M32
#|
#|
#| def _sha256_octets(message):
#|     """SHA-256 sur une liste d'octets ; renvoie 32 octets."""
#|     donnees = message.copier()
#|     bits = longueur(message) * 8
#|     donnees.ajouter(128)
#|     tantque longueur(donnees) % 64 != 56:
#|         donnees.ajouter(0)
#|     pour i dans intervalle(8):
#|         donnees.ajouter(0)
#|     n = longueur(donnees)
#|     donnees[n - 4] = (bits >> 24) & 255
#|     donnees[n - 3] = (bits >> 16) & 255
#|     donnees[n - 2] = (bits >> 8) & 255
#|     donnees[n - 1] = bits & 255
#|     h0 = 1779033703
#|     h1 = 3144134277
#|     h2 = 1013904242
#|     h3 = 2773480762
#|     h4 = 1359893119
#|     h5 = 2600822924
#|     h6 = 528734635
#|     h7 = 1541459225
#|     debut = 0
#|     tantque debut < longueur(donnees):
#|         w = []
#|         pour i dans intervalle(16):
#|             j = debut + i * 4
#|             w.ajouter((donnees[j] << 24) | (donnees[j + 1] << 16) | (donnees[j + 2] << 8) | donnees[j + 3])
#|         pour i dans intervalle(16, 64):
#|             v15 = w[i - 15]
#|             v2 = w[i - 2]
#|             s0 = _rotr(v15, 7) ^ _rotr(v15, 18) ^ (v15 >> 3)
#|             s1 = _rotr(v2, 17) ^ _rotr(v2, 19) ^ (v2 >> 10)
#|             w.ajouter((w[i - 16] + s0 + w[i - 7] + s1) & _M32)
#|         a = h0
#|         b = h1
#|         c = h2
#|         d = h3
#|         e = h4
#|         f = h5
#|         g = h6
#|         h = h7
#|         pour i dans intervalle(64):
#|             s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25)
#|             ch = (e & f) ^ ((_M32 ^ e) & g)
#|             t1 = (h + s1 + ch + _K[i] + w[i]) & _M32
#|             s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22)
#|             maj = (a & b) ^ (a & c) ^ (b & c)
#|             t2 = (s0 + maj) & _M32
#|             h = g
#|             g = f
#|             f = e
#|             e = (d + t1) & _M32
#|             d = c
#|             c = b
#|             b = a
#|             a = (t1 + t2) & _M32
#|         h0 = (h0 + a) & _M32
#|         h1 = (h1 + b) & _M32
#|         h2 = (h2 + c) & _M32
#|         h3 = (h3 + d) & _M32
#|         h4 = (h4 + e) & _M32
#|         h5 = (h5 + f) & _M32
#|         h6 = (h6 + g) & _M32
#|         h7 = (h7 + h) & _M32
#|         debut += 64
#|     resultat = []
#|     pour valeur dans [h0, h1, h2, h3, h4, h5, h6, h7]:
#|         resultat.ajouter((valeur >> 24) & 255)
#|         resultat.ajouter((valeur >> 16) & 255)
#|         resultat.ajouter((valeur >> 8) & 255)
#|         resultat.ajouter(valeur & 255)
#|     retourner resultat
#|
#|
#| def _hmac_sha256(cle_octets, message_octets):
#|     k = cle_octets.copier()
#|     si longueur(k) > 64:
#|         k = _sha256_octets(k)
#|     tantque longueur(k) < 64:
#|         k.ajouter(0)
#|     ipad = []
#|     opad = []
#|     pour octet dans k:
#|         ipad.ajouter(octet ^ 54)
#|         opad.ajouter(octet ^ 92)
#|     interne = _sha256_octets(ipad + message_octets)
#|     retourner _sha256_octets(opad + interne)
#|
#|
#| def _utf8_encoder(texte):
#|     octets = []
#|     pour c dans texte:
#|         code = ordinal(c)
#|         si code < 128:
#|             octets.ajouter(code)
#|         sinonsi code < 2048:
#|             octets.ajouter(192 | (code >> 6))
#|             octets.ajouter(128 | (code & 63))
#|         sinonsi code < 65536:
#|             octets.ajouter(224 | (code >> 12))
#|             octets.ajouter(128 | ((code >> 6) & 63))
#|             octets.ajouter(128 | (code & 63))
#|         sinon:
#|             octets.ajouter(240 | (code >> 18))
#|             octets.ajouter(128 | ((code >> 12) & 63))
#|             octets.ajouter(128 | ((code >> 6) & 63))
#|             octets.ajouter(128 | (code & 63))
#|     retourner octets
#|
#|
#| def _utf8_decoder(octets):
#|     morceaux = []
#|     i = 0
#|     n = longueur(octets)
#|     tantque i < n:
#|         b0 = octets[i]
#|         si b0 < 128:
#|             code = b0
#|             i += 1
#|         sinonsi b0 >= 194 et b0 <= 223:
#|             si i + 1 >= n:
#|                 lever ErreurValeur("UTF-8 tronqué")
#|             b1 = octets[i + 1]
#|             si (b1 & 192) != 128:
#|                 lever ErreurValeur("UTF-8 invalide")
#|             code = ((b0 & 31) << 6) | (b1 & 63)
#|             i += 2
#|         sinonsi b0 >= 224 et b0 <= 239:
#|             si i + 2 >= n:
#|                 lever ErreurValeur("UTF-8 tronqué")
#|             b1 = octets[i + 1]
#|             b2 = octets[i + 2]
#|             si (b1 & 192) != 128 ou (b2 & 192) != 128:
#|                 lever ErreurValeur("UTF-8 invalide")
#|             code = ((b0 & 15) << 12) | ((b1 & 63) << 6) | (b2 & 63)
#|             i += 3
#|         sinonsi b0 >= 240 et b0 <= 244:
#|             si i + 3 >= n:
#|                 lever ErreurValeur("UTF-8 tronqué")
#|             b1 = octets[i + 1]
#|             b2 = octets[i + 2]
#|             b3 = octets[i + 3]
#|             si (b1 & 192) != 128 ou (b2 & 192) != 128 ou (b3 & 192) != 128:
#|                 lever ErreurValeur("UTF-8 invalide")
#|             code = ((b0 & 7) << 18) | ((b1 & 63) << 12) | ((b2 & 63) << 6) | (b3 & 63)
#|             i += 4
#|         sinon:
#|             lever ErreurValeur("UTF-8 invalide")
#|         morceaux.ajouter(caractere(code))
#|     retourner "".joindre(morceaux)
#|
#|
#| def _valeur_b64(c):
#|     code = ordinal(c)
#|     si code >= 65 et code <= 90:
#|         retourner code - 65
#|     si code >= 97 et code <= 122:
#|         retourner code - 71
#|     si code >= 48 et code <= 57:
#|         retourner code + 4
#|     si c == "-":
#|         retourner 62
#|     si c == "_":
#|         retourner 63
#|     retourner -1
#|
#|
#| def _b64url_encoder(octets):
#|     morceaux = []
#|     i = 0
#|     n = longueur(octets)
#|     tantque i < n:
#|         b0 = octets[i]
#|         b1 = 0
#|         b2 = 0
#|         si i + 1 < n:
#|             b1 = octets[i + 1]
#|         si i + 2 < n:
#|             b2 = octets[i + 2]
#|         triple = (b0 << 16) | (b1 << 8) | b2
#|         morceaux.ajouter(_ALPHABET_B64[(triple >> 18) & 63])
#|         morceaux.ajouter(_ALPHABET_B64[(triple >> 12) & 63])
#|         si i + 1 < n:
#|             morceaux.ajouter(_ALPHABET_B64[(triple >> 6) & 63])
#|         si i + 2 < n:
#|             morceaux.ajouter(_ALPHABET_B64[triple & 63])
#|         i += 3
#|     retourner "".joindre(morceaux)
#|
#|
#| def _b64url_decoder(texte):
#|     si type(texte) != type(""):
#|         lever ErreurType("segment base64url attendu")
#|     propre = texte
#|     tantque longueur(propre) > 0 et propre[longueur(propre) - 1] == "=":
#|         propre = propre[:longueur(propre) - 1]
#|     n = longueur(propre)
#|     si n % 4 == 1:
#|         lever ErreurValeur("segment base64url invalide : longueur incorrecte")
#|     octets = []
#|     i = 0
#|     tantque i < n:
#|         reste = n - i
#|         v0 = _valeur_b64(propre[i])
#|         v1 = -1
#|         v2 = 0
#|         v3 = 0
#|         si reste >= 2:
#|             v1 = _valeur_b64(propre[i + 1])
#|         si reste >= 3:
#|             v2 = _valeur_b64(propre[i + 2])
#|         si reste >= 4:
#|             v3 = _valeur_b64(propre[i + 3])
#|         si v0 < 0 ou v1 < 0 ou (reste >= 3 et v2 < 0) ou (reste >= 4 et v3 < 0):
#|             lever ErreurValeur("caractère invalide dans le segment base64url")
#|         triple = (v0 << 18) | (v1 << 12) | (v2 << 6) | v3
#|         octets.ajouter((triple >> 16) & 255)
#|         si reste >= 3:
#|             octets.ajouter((triple >> 8) & 255)
#|         si reste >= 4:
#|             octets.ajouter(triple & 255)
#|         i += 4
#|     retourner octets
#|
#|
#| def _echapper_json(texte):
#|     morceaux = ['"']
#|     pour c dans texte:
#|         code = ordinal(c)
#|         si c == '"':
#|             morceaux.ajouter('\\"')
#|         sinonsi c == "\\":
#|             morceaux.ajouter("\\\\")
#|         sinonsi code == 8:
#|             morceaux.ajouter("\\b")
#|         sinonsi code == 12:
#|             morceaux.ajouter("\\f")
#|         sinonsi c == "\n":
#|             morceaux.ajouter("\\n")
#|         sinonsi c == "\r":
#|             morceaux.ajouter("\\r")
#|         sinonsi c == "\t":
#|             morceaux.ajouter("\\t")
#|         sinonsi code < 32:
#|             morceaux.ajouter("\\u00" + _HEX[code // 16] + _HEX[code % 16])
#|         sinon:
#|             morceaux.ajouter(c)
#|     morceaux.ajouter('"')
#|     retourner "".joindre(morceaux)
#|
#|
#| def _encoder_json(valeur):
#|     si valeur == Rien:
#|         retourner "null"
#|     t = type(valeur)
#|     si t == type(Vrai):
#|         si valeur:
#|             retourner "true"
#|         retourner "false"
#|     si t == type(0):
#|         retourner chaine(valeur)
#|     si t == type(0.0):
#|         si valeur != valeur ou valeur == math.inf ou valeur == -math.inf:
#|             lever ErreurValeur("JSON n'accepte pas les flottants non finis")
#|         retourner chaine(valeur)
#|     si t == type(""):
#|         retourner _echapper_json(valeur)
#|     si t == type([]) ou t == type(()):
#|         morceaux = []
#|         pour element dans valeur:
#|             morceaux.ajouter(_encoder_json(element))
#|         retourner "[" + ",".joindre(morceaux) + "]"
#|     si t == type({}):
#|         cles = trier(valeur.cles(), key=lambda c: chaine(c))
#|         morceaux = []
#|         pour cle dans cles:
#|             morceaux.ajouter(_echapper_json(chaine(cle)) + ":" + _encoder_json(valeur[cle]))
#|         retourner "{" + ",".joindre(morceaux) + "}"
#|     lever ErreurType("type non encodable en JSON : " + type(valeur))
#|
#|
#| def _est_chiffre(c):
#|     code = ordinal(c)
#|     retourner code >= 48 et code <= 57
#|
#|
#| def _hex_val(c):
#|     code = ordinal(c)
#|     si code >= 48 et code <= 57:
#|         retourner code - 48
#|     si code >= 65 et code <= 70:
#|         retourner code - 55
#|     si code >= 97 et code <= 102:
#|         retourner code - 87
#|     retourner -1
#|
#|
#| class _AnalyseurJson:
#|     def __init__(soi, texte):
#|         soi.texte = texte
#|         soi.i = 0
#|         soi.n = longueur(texte)
#|
#|     def _erreur(soi, message):
#|         lever ErreurValeur("JSON invalide : " + message + " (position " + chaine(soi.i) + ")")
#|
#|     def _blancs(soi):
#|         tantque soi.i < soi.n:
#|             c = soi.texte[soi.i]
#|             si c == " " ou c == "\t" ou c == "\n" or c == "\r":
#|                 soi.i += 1
#|             sinon:
#|                 casser
#|
#|     def _hex4(soi):
#|         si soi.i + 4 > soi.n:
#|             soi._erreur("échappement Unicode incomplet")
#|         code = 0
#|         pour j dans intervalle(4):
#|             v = _hex_val(soi.texte[soi.i + j])
#|             si v < 0:
#|                 soi._erreur("chiffre hexadécimal attendu")
#|             code = code * 16 + v
#|         soi.i += 4
#|         retourner code
#|
#|     def _chaine(soi):
#|         soi.i += 1
#|         morceaux = []
#|         tantque soi.i < soi.n:
#|             c = soi.texte[soi.i]
#|             si c == '"':
#|                 soi.i += 1
#|                 retourner "".joindre(morceaux)
#|             si c == "\\":
#|                 soi.i += 1
#|                 si soi.i >= soi.n:
#|                     soi._erreur("échappement incomplet")
#|                 e = soi.texte[soi.i]
#|                 soi.i += 1
#|                 si e == '"':
#|                     morceaux.ajouter('"')
#|                 sinonsi e == "\\":
#|                     morceaux.ajouter("\\")
#|                 sinonsi e == "/":
#|                     morceaux.ajouter("/")
#|                 sinonsi e == "b":
#|                     morceaux.ajouter(caractere(8))
#|                 sinonsi e == "f":
#|                     morceaux.ajouter(caractere(12))
#|                 sinonsi e == "n":
#|                     morceaux.ajouter(caractere(10))
#|                 sinonsi e == "r":
#|                     morceaux.ajouter(caractere(13))
#|                 sinonsi e == "t":
#|                     morceaux.ajouter(caractere(9))
#|                 sinonsi e == "u":
#|                     code = soi._hex4()
#|                     si code >= 55296 et code <= 56319:
#|                         si soi.i + 1 < soi.n et soi.texte[soi.i] == "\\" et soi.texte[soi.i + 1] == "u":
#|                             soi.i += 2
#|                             bas = soi._hex4()
#|                             si bas < 56320 ou bas > 57343:
#|                                 soi._erreur("paire de substitution invalide")
#|                             code = 65536 + (code - 55296) * 1024 + (bas - 56320)
#|                         sinon:
#|                             soi._erreur("substitut Unicode isolé")
#|                     morceaux.ajouter(caractere(code))
#|                 sinon:
#|                     soi._erreur("échappement inconnu")
#|             sinonsi ordinal(c) < 32:
#|                 soi._erreur("caractère de contrôle non échappé")
#|             sinon:
#|                 morceaux.ajouter(c)
#|                 soi.i += 1
#|         soi._erreur("chaîne non fermée")
#|
#|     def _nombre(soi):
#|         debut = soi.i
#|         si soi.i < soi.n et soi.texte[soi.i] == "-":
#|             soi.i += 1
#|         si soi.i >= soi.n ou non _est_chiffre(soi.texte[soi.i]):
#|             soi._erreur("nombre invalide")
#|         si soi.texte[soi.i] == "0":
#|             soi.i += 1
#|         sinon:
#|             tantque soi.i < soi.n et _est_chiffre(soi.texte[soi.i]):
#|                 soi.i += 1
#|         est_decimal = Faux
#|         si soi.i < soi.n et soi.texte[soi.i] == ".":
#|             est_decimal = Vrai
#|             soi.i += 1
#|             si soi.i >= soi.n ou non _est_chiffre(soi.texte[soi.i]):
#|                 soi._erreur("chiffres attendus après le point décimal")
#|             tantque soi.i < soi.n et _est_chiffre(soi.texte[soi.i]):
#|                 soi.i += 1
#|         si soi.i < soi.n et (soi.texte[soi.i] == "e" ou soi.texte[soi.i] == "E"):
#|             est_decimal = Vrai
#|             soi.i += 1
#|             si soi.i < soi.n et (soi.texte[soi.i] == "+" ou soi.texte[soi.i] == "-"):
#|                 soi.i += 1
#|             si soi.i >= soi.n ou non _est_chiffre(soi.texte[soi.i]):
#|                 soi._erreur("exposant invalide")
#|             tantque soi.i < soi.n et _est_chiffre(soi.texte[soi.i]):
#|                 soi.i += 1
#|         brut = soi.texte[debut:soi.i]
#|         si est_decimal:
#|             retourner decimal(brut)
#|         retourner entier(brut)
#|
#|     def _mot(soi, attendu):
#|         n = longueur(attendu)
#|         si soi.i + n > soi.n ou soi.texte[soi.i:soi.i + n] != attendu:
#|             soi._erreur("mot-clé « " + attendu + " » attendu")
#|         soi.i += n
#|
#|     def _valeur(soi):
#|         soi._blancs()
#|         si soi.i >= soi.n:
#|             soi._erreur("valeur attendue")
#|         c = soi.texte[soi.i]
#|         si c == '"':
#|             retourner soi._chaine()
#|         si c == "{":
#|             soi.i += 1
#|             table = {}
#|             soi._blancs()
#|             si soi.i < soi.n et soi.texte[soi.i] == "}":
#|                 soi.i += 1
#|                 retourner table
#|             tantque Vrai:
#|                 soi._blancs()
#|                 si soi.i >= soi.n ou soi.texte[soi.i] != '"':
#|                     soi._erreur("clé de chaîne attendue")
#|                 cle = soi._chaine()
#|                 soi._blancs()
#|                 si soi.i >= soi.n ou soi.texte[soi.i] != ":":
#|                     soi._erreur("signe : attendu")
#|                 soi.i += 1
#|                 table[cle] = soi._valeur()
#|                 soi._blancs()
#|                 si soi.i >= soi.n:
#|                     soi._erreur("objet non fermé")
#|                 si soi.texte[soi.i] == ",":
#|                     soi.i += 1
#|                     continuer
#|                 si soi.texte[soi.i] == "}":
#|                     soi.i += 1
#|                     retourner table
#|                 soi._erreur("virgule ou accolade attendue")
#|         si c == "[":
#|             soi.i += 1
#|             tableau = []
#|             soi._blancs()
#|             si soi.i < soi.n et soi.texte[soi.i] == "]":
#|                 soi.i += 1
#|                 retourner tableau
#|             tantque Vrai:
#|                 tableau.ajouter(soi._valeur())
#|                 soi._blancs()
#|                 si soi.i >= soi.n:
#|                     soi._erreur("tableau non fermé")
#|                 si soi.texte[soi.i] == ",":
#|                     soi.i += 1
#|                     continuer
#|                 si soi.texte[soi.i] == "]":
#|                     soi.i += 1
#|                     retourner tableau
#|                 soi._erreur("virgule ou crochet attendu")
#|         si c == "t":
#|             soi._mot("true")
#|             retourner Vrai
#|         si c == "f":
#|             soi._mot("false")
#|             retourner Faux
#|         si c == "n":
#|             soi._mot("null")
#|             retourner Rien
#|         si c == "-" ou _est_chiffre(c):
#|             retourner soi._nombre()
#|         soi._erreur("caractère inattendu : " + c)
#|
#|     def analyser(soi):
#|         soi._blancs()
#|         si soi.i >= soi.n:
#|             soi._erreur("contenu vide")
#|         valeur = soi._valeur()
#|         soi._blancs()
#|         si soi.i != soi.n:
#|             soi._erreur("texte superflu après la valeur")
#|         retourner valeur
#|
#|
#| def _decoder_json(texte):
#|     retourner _AnalyseurJson(texte).analyser()
#|
#|
#| def _segment_json(valeur):
#|     retourner _b64url_encoder(_utf8_encoder(_encoder_json(valeur)))
#|
#|
#| def _lire_segment(segment, nom):
#|     essayer:
#|         octets = _b64url_decoder(segment)
#|         texte = _utf8_decoder(octets)
#|         retourner _decoder_json(texte)
#|     sauf ErreurValeur comme e:
#|         lever ErreurValeur(nom + " du jeton invalide : " + e.message)
#|
#|
#| def _verifier_cle(cle):
#|     si type(cle) != type(""):
#|         lever ErreurType("la clé doit être une chaîne")
#|     si longueur(cle) == 0:
#|         lever ErreurValeur("la clé ne peut pas être vide")
#|
#|
#| def _signatures_egales(a, b):
#|     si longueur(a) != longueur(b):
#|         retourner Faux
#|     difference = 0
#|     pour i dans intervalle(longueur(a)):
#|         difference = difference | (a[i] ^ b[i])
#|     retourner difference == 0
#|
#|
#| def signer(charge, cle, options=Rien):
#|     """Signe une charge (dictionnaire) avec HS256 et renvoie le jeton JWT."""
#|     _verifier_cle(cle)
#|     si type(charge) != type({}):
#|         lever ErreurType("la charge doit être un dictionnaire")
#|     contenu = {}
#|     pour nom, valeur dans charge.elements():
#|         si type(nom) != type(""):
#|             lever ErreurType("les clés de la charge doivent être des chaînes")
#|         contenu[nom] = valeur
#|     si options != Rien:
#|         si type(options) != type({}):
#|             lever ErreurType("options doit être un dictionnaire ou Rien")
#|         pour nom, valeur dans options.elements():
#|             si type(nom) != type(""):
#|                 lever ErreurType("les clés des options doivent être des chaînes")
#|             contenu[nom] = valeur
#|     entete = {"alg": "HS256", "typ": "JWT"}
#|     segment_entete = _segment_json(entete)
#|     segment_charge = _segment_json(contenu)
#|     a_signer = segment_entete + "." + segment_charge
#|     signature = _hmac_sha256(_utf8_encoder(cle), _utf8_encoder(a_signer))
#|     retourner a_signer + "." + _b64url_encoder(signature)
#|
#|
#| def _verifier_charge(charge, options):
#|     tolerance = 0
#|     if "tolérance" dans options:
#|         tolerance = options["tolérance"]
#|         si type(tolerance) != type(0) et type(tolerance) != type(0.0):
#|             lever ErreurType("tolérance doit être un nombre")
#|         si tolerance < 0:
#|             lever ErreurValeur("tolérance doit être positive ou nulle")
#|     if "exiger" dans options:
#|         liste = options["exiger"]
#|         si type(liste) != type([]) et type(liste) != type(()):
#|             lever ErreurType("exiger doit être une liste de noms de revendications")
#|         pour nom dans liste:
#|             si type(nom) != type(""):
#|                 lever ErreurType("chaque nom de revendication doit être une chaîne")
#|             si non (nom dans charge):
#|                 lever ErreurValeur("revendication requise absente : " + nom)
#|     verifier_exp = Vrai
#|     if "verifier_expiration" dans options:
#|         verifier_exp = options["verifier_expiration"]
#|     verifier_nbf = Vrai
#|     if "verifier_nbf" dans options:
#|         verifier_nbf = options["verifier_nbf"]
#|     maintenant = Rien
#|     si "maintenant" dans options:
#|         maintenant = options["maintenant"]
#|         si type(maintenant) != type(0) et type(maintenant) != type(0.0):
#|             lever ErreurType("maintenant doit être un nombre (secondes depuis 1970)")
#|     si (verifier_exp et "exp" dans charge) ou (verifier_nbf et "nbf" dans charge):
#|         si maintenant == Rien:
#|             maintenant = temps.temps()
#|     si verifier_exp et "exp" dans charge:
#|         expiration = charge["exp"]
#|         si type(expiration) != type(0) et type(expiration) != type(0.0):
#|             lever ErreurValeur("revendication exp invalide : nombre attendu")
#|         si maintenant >= expiration + tolerance:
#|             lever ErreurValeur("jeton expiré")
#|     si verifier_nbf et "nbf" dans charge:
#|         debut = charge["nbf"]
#|         si type(debut) != type(0) et type(debut) != type(0.0):
#|             lever ErreurValeur("revendication nbf invalide : nombre attendu")
#|         si maintenant + tolerance < debut:
#|             lever ErreurValeur("jeton pas encore valide (nbf)")
#|     si "iss" dans options:
#|         attendu = options["iss"]
#|         si non ("iss" dans charge) ou charge["iss"] != attendu:
#|             lever ErreurValeur("émetteur (iss) invalide")
#|     si "aud" dans options:
#|         attendu = options["aud"]
#|         si non ("aud" dans charge):
#|             lever ErreurValeur("audience (aud) absente")
#|         valeur = charge["aud"]
#|         valide = Faux
#|         si type(valeur) == type(""):
#|             valide = valeur == attendu
#|         sinonsi type(valeur) == type([]):
#|             si attendu dans valeur:
#|                 valide = Vrai
#|         si non valide:
#|             lever ErreurValeur("audience (aud) invalide")
#|
#|
#| def verifier(jeton, cle, options=Rien):
#|     """Vérifie la signature HS256 et les revendications, puis renvoie la charge."""
#|     si type(jeton) != type(""):
#|         lever ErreurType("le jeton doit être une chaîne")
#|     _verifier_cle(cle)
#|     si options != Rien et type(options) != type({}):
#|         lever ErreurType("options doit être un dictionnaire ou Rien")
#|     segments = jeton.diviser(".")
#|     si longueur(segments) != 3:
#|         lever ErreurValeur("jeton mal formé : 3 segments séparés par des points sont attendus")
#|     si segments[0] == "" ou segments[1] == "" ou segments[2] == "":
#|         lever ErreurValeur("jeton mal formé : segment vide")
#|     entete = _lire_segment(segments[0], "en-tête")
#|     si type(entete) != type({}):
#|         lever ErreurValeur("en-tête du jeton invalide : objet JSON attendu")
#|     si non ("alg" dans entete):
#|         lever ErreurValeur("en-tête du jeton invalide : champ alg manquant")
#|     si type(entete["alg"]) != type("") ou entete["alg"] != "HS256":
#|         lever ErreurValeur("algorithme non pris en charge : " + chaine(entete["alg"]) + " (seul HS256 est accepté)")
#|     si "typ" dans entete:
#|         si type(entete["typ"]) != type("") ou entete["typ"] != "JWT":
#|             lever ErreurValeur("type du jeton invalide : " + chaine(entete["typ"]))
#|     signature_fournie = _b64url_decoder(segments[2])
#|     signature_attendue = _hmac_sha256(_utf8_encoder(cle), _utf8_encoder(segments[0] + "." + segments[1]))
#|     si non _signatures_egales(signature_fournie, signature_attendue):
#|         lever ErreurValeur("signature du jeton invalide")
#|     charge = _lire_segment(segments[1], "charge")
#|     si type(charge) != type({}):
#|         lever ErreurValeur("charge du jeton invalide : objet JSON attendu")
#|     opts = {}
#|     si options != Rien:
#|         opts = options
#|     _verifier_charge(charge, opts)
#|     retourner charge
#|
#|
#| def est_valide(jeton, cle, options=Rien):
#|     """Vrai si le jeton passe toutes les vérifications, Faux sinon."""
#|     essayer:
#|         verifier(jeton, cle, options)
#|         retourner Vrai
#|     sauf ErreurValeur:
#|         retourner Faux
#|     sauf ErreurType:
#|         retourner Faux
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
