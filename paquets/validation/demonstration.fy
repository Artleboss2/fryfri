importer validation

affirmer(validation.est_email("contact@frython.dev"))
affirmer(validation.est_decimal("3,14"))
affirmer(validation.mot_de_passe_solide("Frython2026!"))
affirmer(validation.evaluer_mot_de_passe("Frython2026!") == 5)
afficher("validation :", validation.nettoyer_entier("-1 234"))
