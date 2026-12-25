importer schemas

"""Démonstration du paquet schemas."""

modele = schemas.construire_modele("utilisateur", {
    "nom": schemas.champ_chaine(min_longueur=2, max_longueur=50),
    "age": schemas.champ_entier(minimum=0, maximum=150, forcer=Vrai),
    "email": schemas.champ_chaine(obligatoire=Faux),
    "role": schemas.champ_choix(["admin", "membre"], defaut="membre"),
    "actif": schemas.champ_booleen(defaut=Vrai),
    "salaire": schemas.champ_decimal(minimum=0, obligatoire=Faux, forcer=Vrai),
    "scores": schemas.champ_liste(schemas.champ_entier(minimum=0, maximum=100), obligatoire=Faux),
    "profil": schemas.champ_dictionnaire(obligatoire=Faux),
    "code": schemas.champ_personnalise(lambda v: type(v) == type("") et longueur(v) == 4, "4 caractères attendus", obligatoire=Faux)
})

valide = {
    "nom": "Ada Lovelace",
    "age": "36",
    "role": "admin",
    "salaire": "4200.50",
    "scores": [95, 88, 100],
    "code": "ABCD"
}
resultat = schemas.valider(modele, valide)
afficher("Valide :", resultat["valide"])
afficher("Données validées :", resultat["donnees"])
afficher("Erreurs :", schemas.formater_erreurs(resultat))

invalide = {
    "nom": "A",
    "age": "beaucoup",
    "role": "invité",
    "scores": [95, 120, "x"],
    "code": "AB"
}
resultat_invalide = schemas.valider(modele, invalide)
afficher("Invalide :", resultat_invalide["valide"])
afficher(schemas.formater_erreurs(resultat_invalide))

manquant = schemas.valider(modele, {"age": 20})
afficher("Manquant :", manquant["valide"], "|", schemas.formater_erreurs(manquant))

affirmer(resultat["valide"] == Vrai)
affirmer(resultat["donnees"]["age"] == 36)
affirmer(resultat["donnees"]["role"] == "admin")
affirmer(resultat["donnees"]["actif"] == Vrai)
affirmer(resultat["donnees"]["salaire"] == 4200.5)
affirmer(resultat["donnees"]["scores"] == [95, 88, 100])
affirmer(non ("email" dans resultat["donnees"]))
affirmer(resultat_invalide["valide"] == Faux)
affirmer(longueur(resultat_invalide["erreurs"]) == 6)
affirmer(resultat_invalide["erreurs"][0]["champ"] == "nom")
affirmer(resultat_invalide["erreurs"][1]["champ"] == "age")
affirmer(manquant["valide"] == Faux)
affirmer(manquant["erreurs"][0]["champ"] == "nom")
affirmer(manquant["erreurs"][0]["message"] == "champ obligatoire manquant")
defauts = schemas.valider(modele, {"nom": "Grace", "age": 85})
affirmer(defauts["valide"] == Vrai)
affirmer(defauts["donnees"]["role"] == "membre")
affirmer(defauts["donnees"]["actif"] == Vrai)
erreur = Faux
essayer:
    schemas.valider_ou_lever(modele, {"nom": "X", "age": -1})
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
afficher("schemas : démonstration OK")
