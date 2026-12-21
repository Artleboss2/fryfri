#@@FRYFRI:PAQUET dates@@
# ==========================================================================
# FRYFRI — paquet « dates »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/dates/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer dates » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_dates():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "dates")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "dates.fy")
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

installer_dates()
afficher("Paquet « dates » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER dates.fy@@
#| """Paquet dates : calendrier grégorien, formatage et arithmétique de dates.
#|
#| Utilisation :
#|     importer dates
#|     afficher(dates.formater_date(2026, 12, 21))
#| """
#|
#| de dates.calendrier importer est_bissextile, jours_dans_mois, valider_date, nom_mois, jour_semaine, nom_jour, est_weekend, jour_de_l_annee, jours_depuis_origine
#| de dates.formatage importer formater_date, formater_iso, analyser_iso, ajouter_jours, difference_jours, age
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER calendrier.fy@@
#| """Calendrier grégorien : années bissextiles, jours de la semaine et validation."""
#|
#| JOURS = ["dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi"]
#| MOIS = [
#|     "janvier", "février", "mars", "avril", "mai", "juin",
#|     "juillet", "août", "septembre", "octobre", "novembre", "décembre",
#| ]
#|
#|
#| def est_bissextile(annee):
#|     """Vrai si l'année est bissextile dans le calendrier grégorien."""
#|     retourner annee % 4 == 0 et (annee % 100 != 0 ou annee % 400 == 0)
#|
#|
#| def jours_dans_mois(annee, mois):
#|     """Nombre de jours du mois (1 à 12) pour une année donnée."""
#|     si mois < 1 ou mois > 12:
#|         lever ErreurValeur("le mois doit être compris entre 1 et 12")
#|     longueurs = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
#|     si mois == 2 et est_bissextile(annee):
#|         retourner 29
#|     retourner longueurs[mois - 1]
#|
#|
#| def valider_date(annee, mois, jour):
#|     """Vrai si la date existe dans le calendrier grégorien."""
#|     si mois < 1 ou mois > 12:
#|         retourner Faux
#|     si jour < 1:
#|         retourner Faux
#|     retourner jour <= jours_dans_mois(annee, mois)
#|
#|
#| def nom_mois(mois):
#|     """Nom français du mois (1 à 12)."""
#|     si mois < 1 ou mois > 12:
#|         lever ErreurValeur("le mois doit être compris entre 1 et 12")
#|     retourner MOIS[mois - 1]
#|
#|
#| def jour_semaine(annee, mois, jour):
#|     """Jour de la semaine : 0 = dimanche, 1 = lundi, ..., 6 = samedi."""
#|     si non valider_date(annee, mois, jour):
#|         lever ErreurValeur("date invalide")
#|     decalages = [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
#|     a = annee
#|     si mois < 3:
#|         a -= 1
#|     retourner (a + a // 4 - a // 100 + a // 400 + decalages[mois - 1] + jour) % 7
#|
#|
#| def nom_jour(annee, mois, jour):
#|     """Nom français du jour de la semaine."""
#|     retourner JOURS[jour_semaine(annee, mois, jour)]
#|
#|
#| def est_weekend(annee, mois, jour):
#|     """Vrai si la date tombe un samedi ou un dimanche."""
#|     jour_sem = jour_semaine(annee, mois, jour)
#|     retourner jour_sem == 0 ou jour_sem == 6
#|
#|
#| def jour_de_l_annee(annee, mois, jour):
#|     """Numéro du jour dans l'année (1 pour le 1er janvier)."""
#|     si non valider_date(annee, mois, jour):
#|         lever ErreurValeur("date invalide")
#|     total = jour
#|     pour m dans intervalle(1, mois):
#|         total += jours_dans_mois(annee, m)
#|     retourner total
#|
#|
#| def jours_depuis_origine(annee, mois, jour):
#|     """Nombre de jours écoulés depuis le 1er janvier de l'an 1."""
#|     si non valider_date(annee, mois, jour):
#|         lever ErreurValeur("date invalide")
#|     annees_ecoulees = annee - 1
#|     total = 365 * annees_ecoulees
#|     total += annees_ecoulees // 4 - annees_ecoulees // 100 + annees_ecoulees // 400
#|     retourner total + jour_de_l_annee(annee, mois, jour)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER formatage.fy@@
#| """Formatage, analyse et arithmétique de dates simples."""
#|
#| de dates.calendrier importer jours_dans_mois, valider_date, jours_depuis_origine
#|
#|
#| def formater_date(annee, mois, jour, court=Faux):
#|     """Formate une date en français ou en format court jj/mm/aaaa."""
#|     si non valider_date(annee, mois, jour):
#|         lever ErreurValeur("date invalide")
#|     si court:
#|         retourner f"{jour:02d}/{mois:02d}/{annee:04d}"
#|     de dates.calendrier importer nom_mois
#|     retourner f"{jour} {nom_mois(mois)} {annee}"
#|
#|
#| def formater_iso(annee, mois, jour):
#|     """Formate une date au format AAAA-MM-JJ."""
#|     si non valider_date(annee, mois, jour):
#|         lever ErreurValeur("date invalide")
#|     retourner f"{annee:04d}-{mois:02d}-{jour:02d}"
#|
#|
#| def analyser_iso(texte):
#|     """Analyse une date AAAA-MM-JJ et renvoie le triplet (année, mois, jour)."""
#|     morceaux = texte.supprimer_espaces().diviser("-")
#|     si longueur(morceaux) != 3:
#|         lever ErreurValeur("format attendu : AAAA-MM-JJ")
#|     essayer:
#|         annee = entier(morceaux[0])
#|         mois = entier(morceaux[1])
#|         jour = entier(morceaux[2])
#|     sauf ErreurValeur:
#|         lever ErreurValeur("format attendu : AAAA-MM-JJ")
#|     si non valider_date(annee, mois, jour):
#|         lever ErreurValeur("date invalide")
#|     retourner (annee, mois, jour)
#|
#|
#| def ajouter_jours(annee, mois, jour, nombre):
#|     """Ajoute un nombre (positif ou négatif) de jours à une date."""
#|     si non valider_date(annee, mois, jour):
#|         lever ErreurValeur("date invalide")
#|     a = annee
#|     m = mois
#|     j = jour
#|     pas = 1 si nombre >= 0 sinon -1
#|     restant = absolu(nombre)
#|     tantque restant > 0:
#|         j += pas
#|         si j > jours_dans_mois(a, m):
#|             j = 1
#|             m += 1
#|             si m > 12:
#|                 m = 1
#|                 a += 1
#|         sinonsi j < 1:
#|             m -= 1
#|             si m < 1:
#|                 m = 12
#|                 a -= 1
#|             j = jours_dans_mois(a, m)
#|         restant -= 1
#|     retourner (a, m, j)
#|
#|
#| def difference_jours(date1, date2):
#|     """Nombre de jours entre deux dates (date2 - date1)."""
#|     a1, m1, j1 = date1
#|     a2, m2, j2 = date2
#|     retourner jours_depuis_origine(a2, m2, j2) - jours_depuis_origine(a1, m1, j1)
#|
#|
#| def age(annee_naissance, mois_naissance, jour_naissance, annee_ref, mois_ref, jour_ref):
#|     """Âge en années révolues à la date de référence."""
#|     si non valider_date(annee_naissance, mois_naissance, jour_naissance):
#|         lever ErreurValeur("date de naissance invalide")
#|     si non valider_date(annee_ref, mois_ref, jour_ref):
#|         lever ErreurValeur("date de référence invalide")
#|     ans = annee_ref - annee_naissance
#|     si (mois_ref, jour_ref) < (mois_naissance, jour_naissance):
#|         ans -= 1
#|     retourner ans
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
