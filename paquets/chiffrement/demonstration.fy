importer chiffrement

"""Démonstration du paquet chiffrement."""

message = "Bonjour Frython, été 2026 !"
base64 = chiffrement.encoder_base64(message)
afficher("Base64 :", base64)
afficher("Base64 décodé :", chiffrement.decoder_base64(base64))
hexa = chiffrement.encoder_hexadecimal(message)
afficher("Hexadécimal :", hexa)
afficher("Hexadécimal décodé :", chiffrement.decoder_hexadecimal(hexa))

afficher("César :", chiffrement.chiffrer_cesar("Bonjour Frython", 3), "→", chiffrement.dechiffrer_cesar(chiffrement.chiffrer_cesar("Bonjour Frython", 3), 3))
afficher("Vigenère :", chiffrement.chiffrer_vigenere("BONJOUR FRYTHON", "CLE"), "→", chiffrement.dechiffrer_vigenere(chiffrement.chiffrer_vigenere("BONJOUR FRYTHON", "CLE"), "CLE"))
xor = chiffrement.chiffrer_xor("Message secret é", "cle")
afficher("XOR :", xor, "→", chiffrement.dechiffrer_xor(xor, "cle"))

afficher("SHA-256 de « abc » :", chiffrement.hacher("abc"))
signature = chiffrement.signer("transfert 100 €", "cle-partagee")
afficher("Signature :", signature)
afficher("Vérification :", chiffrement.verifier_signature("transfert 100 €", "cle-partagee", signature))
afficher("Clé dérivée (16 octets) :", chiffrement.deriver_cle("motdepasse", 16))
afficher("Clé générée :", chiffrement.generer_cle(42, 16))

affirmer(chiffrement.encoder_base64("") == "")
affirmer(chiffrement.decoder_base64(base64) == message)
affirmer(chiffrement.encoder_base64("a") == "YQ==")
affirmer(chiffrement.encoder_base64("ab") == "YWI=")
affirmer(chiffrement.encoder_base64("abc") == "YWJj")
affirmer(chiffrement.decoder_base64("YWJj") == "abc")
affirmer(chiffrement.decoder_hexadecimal(hexa) == message)
affirmer(chiffrement.encoder_hexadecimal("abc") == "616263")
affirmer(chiffrement.chiffrer_cesar("Bonjour Frython", 3) == "Erqmrxu Iubwkrq")
affirmer(chiffrement.dechiffrer_cesar("Erqmrxu Iubwkrq", 3) == "Bonjour Frython")
affirmer(chiffrement.chiffrer_cesar("Été !", 3) == "Éwé !")
affirmer(chiffrement.chiffrer_vigenere("BONJOUR", "CLE") == "DZRLZYT")
affirmer(chiffrement.dechiffrer_vigenere("DZRLZYT", "CLE") == "BONJOUR")
affirmer(chiffrement.dechiffrer_xor(xor, "cle") == "Message secret é")
affirmer(longueur(chiffrement.hacher("abc")) == 64)
affirmer(chiffrement.hacher("abc") == chiffrement.hacher("abc"))
affirmer(chiffrement.hacher("abc") != chiffrement.hacher("abd"))
affirmer(chiffrement.verifier_signature("transfert 100 €", "cle-partagee", signature) == Vrai)
affirmer(chiffrement.verifier_signature("transfert 999 €", "cle-partagee", signature) == Faux)
affirmer(chiffrement.verifier_signature("transfert 100 €", "autre-cle", signature) == Faux)
affirmer(longueur(chiffrement.deriver_cle("motdepasse", 16)) == 32)
affirmer(chiffrement.deriver_cle("motdepasse", 16) == chiffrement.deriver_cle("motdepasse", 16))
affirmer(chiffrement.deriver_cle("motdepasse", 16) != chiffrement.deriver_cle("autre", 16))
affirmer(longueur(chiffrement.generer_cle(42, 16)) == 32)
affirmer(chiffrement.generer_cle(42, 16) == chiffrement.generer_cle(42, 16))
affirmer(chiffrement.generer_cle(42, 16) != chiffrement.generer_cle(43, 16))
erreur = Faux
essayer:
    chiffrement.decoder_base64("!!!")
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
afficher("chiffrement : démonstration OK")
