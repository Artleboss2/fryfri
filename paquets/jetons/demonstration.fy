importer jetons

cle = "secret-de-test-tres-solide"
charge = {"sous": "utilisateur-42", "role": "admin", "iss": "frython", "aud": "api", "exp": 2000000000, "nbf": 1000000000}
j = jetons.signer(charge, cle)
affirmer(type(j) == type(""))
affirmer(j.compter(".") == 2)
segments = j.diviser(".")
affirmer(longueur(segments) == 3)
lue = jetons.verifier(j, cle, {"maintenant": 1500000000})
affirmer(lue["sous"] == "utilisateur-42")
affirmer(lue["role"] == "admin")
affirmer(lue["exp"] == 2000000000)
affirmer(lue["iss"] == "frython")
affirmer(jetons.verifier(j, cle, {"maintenant": 1500000000, "iss": "frython", "aud": "api"})["role"] == "admin")
affirmer(jetons.est_valide(j, cle, {"maintenant": 1500000000}))
essayer:
    jetons.verifier(j, cle, {"maintenant": 2000000000})
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("expiré" dans e.message)
essayer:
    jetons.verifier(j, cle, {"maintenant": 999999999})
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("pas encore valide" dans e.message)
essayer:
    jetons.verifier(j, "mauvaise-cle", {"maintenant": 1500000000})
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("signature" dans e.message)
essayer:
    jetons.verifier(j, cle, {"maintenant": 1500000000, "iss": "autre"})
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("iss" dans e.message)
essayer:
    jetons.verifier(j, cle, {"maintenant": 1500000000, "aud": "autre"})
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("aud" dans e.message)
essayer:
    jetons.verifier(j, cle, {"maintenant": 1500000000, "exiger": ["sub"]})
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("sub" dans e.message)
forge = "eyJhbGciOiJub25lIiwidHlwIjoiSldUIn0.e30.AAAA"
essayer:
    jetons.verifier(forge, cle, {"maintenant": 1500000000})
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("algorithme" dans e.message)
essayer:
    jetons.verifier(j, cle, {"maintenant": "hier"})
    affirmer(Faux)
sauf ErreurType:
    affirmer(Vrai)
essayer:
    jetons.verifier("abc.def", cle)
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("3 segments" dans e.message)
essayer:
    jetons.signer({"a": 1}, "")
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
essayer:
    jetons.signer([1, 2], cle)
    affirmer(Faux)
sauf ErreurType:
    affirmer(Vrai)
essayer:
    jetons.signer({"a": 1}, 42)
    affirmer(Faux)
sauf ErreurType:
    affirmer(Vrai)
j2 = jetons.signer({"sous": "x"}, cle, {"role": "lecteur"})
affirmer(jetons.verifier(j2, cle, {"maintenant": 1500000000})["role"] == "lecteur")
affirmer(jetons.verifier(j2, cle)["sous"] == "x")
j3 = jetons.signer({"aud": ["api", "web"], "exp": 2000000000}, cle)
affirmer(jetons.verifier(j3, cle, {"maintenant": 1500000000, "aud": "web"})["aud"][1] == "web")
j4 = jetons.signer({"nom": "Élodie", "texte": "ligne\nquote\"fin", "liste": [1, 2, 3], "ok": Vrai}, cle)
lue4 = jetons.verifier(j4, cle, {"maintenant": 1500000000})
affirmer(lue4["nom"] == "Élodie")
affirmer(lue4["texte"] == "ligne\nquote\"fin")
affirmer(lue4["liste"] == [1, 2, 3])
affirmer(lue4["ok"] == Vrai)
j_tol = jetons.signer({"exp": 1000}, cle)
affirmer(jetons.verifier(j_tol, cle, {"maintenant": 1030, "tolérance": 60})["exp"] == 1000)
essayer:
    jetons.verifier(j_tol, cle, {"maintenant": 1030, "tolérance": 10})
    affirmer(Faux)
sauf ErreurValeur:
    affirmer(Vrai)
j_sans_exp = jetons.signer({"sous": "sans-exp"}, cle)
affirmer(jetons.verifier(j_sans_exp, cle, {"verifier_expiration": Faux})["sous"] == "sans-exp")
essayer:
    jetons.verifier(j_sans_exp, cle, {"exiger": ["exp"]})
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("exp" dans e.message)
affirmer(non jetons.est_valide("abc.def.ghi", cle, {"maintenant": 1500000000}))
affirmer(non jetons.est_valide(j, "mauvaise", {"maintenant": 1500000000}))
affirmer(non jetons.est_valide(j, cle, {"maintenant": 3000000000}))
somme = 0
pour i dans intervalle(50):
    t = jetons.signer({"indice": i, "exp": 2000000000}, cle)
    somme += jetons.verifier(t, cle, {"maintenant": 1500000000})["indice"]
affirmer(somme == 1225)
afficher("jetons :", longueur(j), "caractères,", j.compter(".") + 1, "segments, signature HS256 vérifiée")
