#@@FRYFRI:PAQUET validation@@
# ==========================================================================
# FRYFRI — paquet « validation »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/validation/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer validation » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_validation():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "validation")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "validation.fy")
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

installer_validation()
afficher("Paquet « validation » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER validation.fy@@
#| """Paquet validation : e-mails, nombres, identifiants, téléphones et mots de passe.
#|
#| Utilisation :
#|     importer validation
#|     afficher(validation.est_email("contact@frython.dev"))
#| """
#|
#| de validation.regles importer est_email, est_entier, est_decimal, est_identifiant, est_code_postal_canadien, est_telephone, est_url_http, extraire_chiffres, nettoyer_entier, evaluer_mot_de_passe, mot_de_passe_solide
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER regles.fy@@
#| """Règles de validation de données courantes, appuyées sur le moteur regex natif."""
#|
#| importer regex
#|
#|
#| def est_email(texte):
#|     """Vrai si le texte ressemble à une adresse e-mail valide."""
#|     retourner regex.correspond(r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$", texte)
#|
#|
#| def est_entier(texte):
#|     """Vrai si le texte représente un entier (signe optionnel)."""
#|     retourner regex.correspond(r"^[+-]?\d+$", texte.supprimer_espaces())
#|
#|
#| def est_decimal(texte):
#|     """Vrai si le texte représente un nombre décimal (point ou virgule)."""
#|     retourner regex.correspond(r"^[+-]?(\d+([.,]\d+)?|[.,]\d+)$", texte.supprimer_espaces())
#|
#|
#| def est_identifiant(texte):
#|     """Vrai si le texte est un identifiant Frython valide."""
#|     retourner regex.correspond(r"^[A-Za-z_][A-Za-z0-9_]*$", texte)
#|
#|
#| def est_code_postal_canadien(texte):
#|     """Vrai si le texte est un code postal canadien (A1A 1A1)."""
#|     retourner regex.correspond(r"^[A-Za-z]\d[A-Za-z] ?\d[A-Za-z]\d$", texte.supprimer_espaces())
#|
#|
#| def est_telephone(texte):
#|     """Vrai si le texte contient un numéro de téléphone plausible (7 à 20 caractères)."""
#|     retourner regex.correspond(r"^[0-9+(). -]{7,20}$", texte)
#|
#|
#| def est_url_http(texte):
#|     """Vrai si le texte commence par une adresse HTTP ou HTTPS suivie d'un domaine."""
#|     retourner regex.correspond(r"^https?://[A-Za-z0-9.-]+\.[A-Za-z]{2,}(/[^\s]*)?$", texte)
#|
#|
#| def extraire_chiffres(texte):
#|     """Renvoie la liste des groupes de chiffres d'un texte."""
#|     retourner regex.trouver_tous(r"\d+", texte)
#|
#|
#| def nettoyer_entier(texte):
#|     """Retire espaces et soulignés avant conversion en entier."""
#|     propre = texte.supprimer_espaces().remplacer(" ", "").remplacer("_", "")
#|     si non est_entier(propre):
#|         lever ErreurValeur("entier invalide : " + texte)
#|     retourner entier(propre)
#|
#|
#| def evaluer_mot_de_passe(texte, minimum=8):
#|     """Note de 0 à 5 : longueur, minuscule, majuscule, chiffre, caractère spécial."""
#|     score = 0
#|     si longueur(texte) >= minimum:
#|         score += 1
#|     a_minuscule = Faux
#|     a_majuscule = Faux
#|     a_chiffre = Faux
#|     a_special = Faux
#|     pour c dans texte:
#|         si c.est_minuscule():
#|             a_minuscule = Vrai
#|         sinonsi c.est_majuscule():
#|             a_majuscule = Vrai
#|         sinonsi c.est_digit():
#|             a_chiffre = Vrai
#|         sinon:
#|             a_special = Vrai
#|     si a_minuscule:
#|         score += 1
#|     si a_majuscule:
#|         score += 1
#|     si a_chiffre:
#|         score += 1
#|     si a_special:
#|         score += 1
#|     retourner score
#|
#|
#| def mot_de_passe_solide(texte, minimum=8):
#|     """Vrai si le mot de passe obtient au moins 4 critères sur 5."""
#|     retourner evaluer_mot_de_passe(texte, minimum) >= 4
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
