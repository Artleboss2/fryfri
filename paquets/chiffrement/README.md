# chiffrement

Encodages et chiffrements pédagogiques en **Frython pur**, inspiré de `cryptography`.
Utilise le module natif `empreintes` pour SHA-256. Aucune dépendance externe.

> Ces algorithmes sont pédagogiques (César, Vigenère, XOR, signature simplifiée) : ils ne remplacent pas
> une bibliothèque cryptographique éprouvée pour protéger de vrais secrets.

## Fonctions

| Fonction | Rôle |
|---|---|
| `encoder_base64(texte)` / `decoder_base64(texte)` | Base64 standard (UTF-8, remplissage `=`). |
| `encoder_hexadecimal(texte)` / `decoder_hexadecimal(texte)` | Hexadécimal minuscule (UTF-8). |
| `chiffrer_cesar(texte, cle)` / `dechiffrer_cesar(texte, cle)` | César, casse et accents conservés. |
| `chiffrer_vigenere(texte, cle)` / `dechiffrer_vigenere(texte, cle)` | Vigenère, la clé avance sur les lettres seulement. |
| `chiffrer_xor(texte, cle)` / `dechiffrer_xor(hexadecimal, cle)` | XOR à clé répétée, sortie hexadécimale. |
| `hacher(texte)` | SHA-256 hexadécimal (64 caractères). |
| `signer(message, cle)` / `verifier_signature(message, cle, signature)` | Signature à clé partagée (double SHA-256 enchaîné). |
| `deriver_cle(mot_de_passe, nb_octets, sel)` | Dérivation reproductible (chaîne de SHA-256). |
| `generer_cle(graine, nb_octets)` | Clé hexadécimale reproductible depuis une graine. |

Les erreurs de format lèvent `ErreurValeur` ; les mauvais types lèvent `ErreurType`.

## Exemple

```frython
importer chiffrement

afficher(chiffrement.encoder_base64("Bonjour"))
afficher(chiffrement.chiffrer_cesar("Bonjour", 3))          # Erqmrxu
afficher(chiffrement.chiffrer_vigenere("BONJOUR", "CLE"))   # DZRLZYT
signature = chiffrement.signer("message", "cle")
afficher(chiffrement.verifier_signature("message", "cle", signature))
```

## Licence

MIT.
