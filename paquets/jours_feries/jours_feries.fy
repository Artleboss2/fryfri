#@@FRYFRI:PAQUET jours_feries@@
# ==========================================================================
# FRYFRI — paquet « jours_feries »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/jours_feries/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer jours_feries » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_jours_feries():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "jours_feries")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "jours_feries.fy")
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

installer_jours_feries()
afficher("Paquet « jours_feries » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER jours_feries.fy@@
#| """Paquet jours_feries : jours fériés français, ponts et jours ouvrés.
#|
#| Inspiré de holidays et workalendar. Les calculs sont faits directement en
#| jours juliens (entiers), sans table externe ni accès disque. Le calendrier
#| français inclut l'Alsace-Moselle en option.
#|
#| Utilisation :
#|     importer jours_feries
#|     afficher(jours_feries.est_ferie(2026, 7, 14))
#| """
#|
#| _JOURS = ["lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi", "dimanche"]
#| _JOURS_MOIS = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
#|
#|
#| def est_bissextile(annee):
#|     """Vrai si l'année est bissextile dans le calendrier grégorien."""
#|     si type(annee) != type(0):
#|         lever ErreurType("est_bissextile attend un entier")
#|     retourner (annee % 4 == 0 et annee % 100 != 0) ou annee % 400 == 0
#|
#|
#| def jours_dans_mois(annee, mois):
#|     """Nombre de jours du mois (1 à 12)."""
#|     si type(mois) != type(0) ou mois < 1 ou mois > 12:
#|         lever ErreurValeur("mois doit être compris entre 1 et 12")
#|     si mois == 2 et est_bissextile(annee):
#|         retourner 29
#|     retourner _JOURS_MOIS[mois - 1]
#|
#|
#| def _verifier_date(annee, mois, jour):
#|     si type(annee) != type(0) ou type(mois) != type(0) ou type(jour) != type(0):
#|         lever ErreurType("une date attend trois entiers (annee, mois, jour)")
#|     si annee < 1:
#|         lever ErreurValeur("année invalide : " + chaine(annee))
#|     si mois < 1 ou mois > 12:
#|         lever ErreurValeur("mois invalide : " + chaine(mois))
#|     maximum = jours_dans_mois(annee, mois)
#|     si jour < 1 ou jour > maximum:
#|         lever ErreurValeur("jour invalide : " + chaine(jour) + " pour " + chaine(annee) + "-" + chaine(mois))
#|
#|
#| def _vers_jours(annee, mois, jour):
#|     # Jours depuis le 1er janvier 1970 (algorithme grégorien de Howard Hinnant).
#|     _verifier_date(annee, mois, jour)
#|     y = annee
#|     si mois <= 2:
#|         y -= 1
#|     era = y // 400
#|     yoe = y - era * 400
#|     mp = mois - 3
#|     si mois <= 2:
#|         mp = mois + 9
#|     doy = (153 * mp + 2) // 5 + jour - 1
#|     doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
#|     retourner era * 146097 + doe - 719468
#|
#|
#| def _date_depuis_jours(z):
#|     # Réciproque de _vers_jours.
#|     z += 719468
#|     era = z // 146097
#|     doe = z - era * 146097
#|     yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
#|     y = yoe + era * 400
#|     doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
#|     mp = (5 * doy + 2) // 153
#|     d = doy - (153 * mp + 2) // 5 + 1
#|     m = mp + 3
#|     si mp >= 10:
#|         m = mp - 9
#|     si m <= 2:
#|         y += 1
#|     retourner (y, m, d)
#|
#|
#| def jour_semaine(annee, mois, jour):
#|     """Jour de la semaine : 0 lundi, 1 mardi, ..., 6 dimanche."""
#|     z = _vers_jours(annee, mois, jour)
#|     retourner (z + 3) % 7
#|
#|
#| def nom_jour(annee, mois, jour):
#|     """Nom français du jour de la semaine."""
#|     retourner _JOURS[jour_semaine(annee, mois, jour)]
#|
#|
#| def _deux_chiffres(nombre):
#|     si nombre < 10:
#|         retourner "0" + chaine(nombre)
#|     retourner chaine(nombre)
#|
#|
#| def iso(annee, mois, jour):
#|     """Date ISO 8601 : « AAAA-MM-JJ »."""
#|     _verifier_date(annee, mois, jour)
#|     retourner chaine(annee) + "-" + _deux_chiffres(mois) + "-" + _deux_chiffres(jour)
#|
#|
#| def paques(annee):
#|     """Date de Pâques (annee, mois, jour), algorithme grégorien anonyme."""
#|     si type(annee) != type(0):
#|         lever ErreurType("paques attend une année entière")
#|     si annee < 1583:
#|         lever ErreurValeur("l'algorithme grégorien demande une année supérieure à 1582")
#|     a = annee % 19
#|     b = annee // 100
#|     c = annee % 100
#|     d = b // 4
#|     e = b % 4
#|     f = (b + 8) // 25
#|     g = (b - f + 1) // 3
#|     h = (19 * a + b - d - g + 15) % 30
#|     i = c // 4
#|     k = c % 4
#|     l = (32 + 2 * e + 2 * i - h - k) % 7
#|     m = (a + 11 * h + 22 * l) // 451
#|     mois = (h + l - 7 * m + 114) // 31
#|     jour = ((h + l - 7 * m + 114) % 31) + 1
#|     retourner (annee, mois, jour)
#|
#|
#| def _entree_ferie(annee, mois, jour, nom):
#|     z = _vers_jours(annee, mois, jour)
#|     retourner {
#|         "date": iso(annee, mois, jour),
#|         "nom": nom,
#|         "annee": annee,
#|         "mois": mois,
#|         "jour": jour,
#|         "jour_semaine": (z + 3) % 7,
#|     }
#|
#|
#| def feries(annee, alsace_moselle=Faux):
#|     """Liste triée des jours fériés français de l'année."""
#|     si type(annee) != type(0):
#|         lever ErreurType("feries attend une année entière")
#|     p = paques(annee)
#|     z_paques = _vers_jours(p[0], p[1], p[2])
#|     fixes = [
#|         (1, 1, "Jour de l'an"),
#|         (5, 1, "Fête du Travail"),
#|         (5, 8, "Victoire 1945"),
#|         (7, 14, "Fête nationale"),
#|         (8, 15, "Assomption"),
#|         (11, 1, "Toussaint"),
#|         (11, 11, "Armistice"),
#|         (12, 25, "Noël"),
#|     ]
#|     if alsace_moselle:
#|         fixes.ajouter((12, 26, "Saint-Étienne"))
#|     mobiles = [
#|         (z_paques + 1, "Lundi de Pâques"),
#|         (z_paques + 39, "Ascension"),
#|         (z_paques + 50, "Lundi de Pentecôte"),
#|     ]
#|     if alsace_moselle:
#|         mobiles.ajouter((z_paques - 2, "Vendredi saint"))
#|     resultat = []
#|     pour mois, jour, nom dans fixes:
#|         resultat.ajouter(_entree_ferie(annee, mois, jour, nom))
#|     pour z, nom dans mobiles:
#|         date = _date_depuis_jours(z)
#|         resultat.ajouter(_entree_ferie(date[0], date[1], date[2], nom))
#|     retourner trier(resultat, key=lambda f: f["date"])
#|
#|
#| def nom_ferie(annee, mois, jour, alsace_moselle=Faux):
#|     """Nom du jour férié, ou Rien si le jour n'est pas férié."""
#|     _verifier_date(annee, mois, jour)
#|     pour f dans feries(annee, alsace_moselle):
#|         si f["mois"] == mois et f["jour"] == jour:
#|             retourner f["nom"]
#|     retourner Rien
#|
#|
#| def est_ferie(annee, mois, jour, alsace_moselle=Faux):
#|     """Vrai si la date est un jour férié."""
#|     retourner nom_ferie(annee, mois, jour, alsace_moselle) != Rien
#|
#|
#| def est_weekend(annee, mois, jour):
#|     """Vrai si la date tombe un samedi ou un dimanche."""
#|     retourner jour_semaine(annee, mois, jour) >= 5
#|
#|
#| def est_jour_ouvre(annee, mois, jour, alsace_moselle=Faux):
#|     """Vrai si la date est ouvrée (hors week-end et jours fériés)."""
#|     si est_weekend(annee, mois, jour):
#|         retourner Faux
#|     retourner non est_ferie(annee, mois, jour, alsace_moselle)
#|
#|
#| def ajouter_jours_ouvres(annee, mois, jour, nombre, alsace_moselle=Faux):
#|     """Ajoute un nombre de jours ouvrés et renvoie (annee, mois, jour)."""
#|     si type(nombre) != type(0) ou nombre < 0:
#|         lever ErreurValeur("nombre doit être un entier positif ou nul")
#|     z = _vers_jours(annee, mois, jour)
#|     restant = nombre
#|     tantque restant > 0:
#|         z += 1
#|         date = _date_depuis_jours(z)
#|         si est_jour_ouvre(date[0], date[1], date[2], alsace_moselle):
#|             restant -= 1
#|     retourner _date_depuis_jours(z)
#|
#|
#| def jours_ouvres_entre(debut, fin, alsace_moselle=Faux):
#|     """Compte les jours ouvrés dans l'intervalle [debut, fin[."""
#|     si type(debut) != type(()) et type(debut) != type([]):
#|         lever ErreurType("debut doit être un triplet (annee, mois, jour)")
#|     si type(fin) != type(()) et type(fin) != type([]):
#|         lever ErreurType("fin doit être un triplet (annee, mois, jour)")
#|     si longueur(debut) != 3 ou longueur(fin) != 3:
#|         lever ErreurValeur("les dates doivent avoir trois éléments")
#|     z1 = _vers_jours(debut[0], debut[1], debut[2])
#|     z2 = _vers_jours(fin[0], fin[1], fin[2])
#|     total = 0
#|     z = z1
#|     tantque z < z2:
#|         date = _date_depuis_jours(z)
#|         si est_jour_ouvre(date[0], date[1], date[2], alsace_moselle):
#|             total += 1
#|         z += 1
#|     retourner total
#|
#|
#| def prochain_ferie(annee, mois, jour, alsace_moselle=Faux):
#|     """Prochain jour férié strictement après la date, sous forme de dictionnaire."""
#|     z = _vers_jours(annee, mois, jour)
#|     essais = 0
#|     tantque essais < 800:
#|         z += 1
#|         date = _date_depuis_jours(z)
#|         nom = nom_ferie(date[0], date[1], date[2], alsace_moselle)
#|         si nom != Rien:
#|             retourner _entree_ferie(date[0], date[1], date[2], nom)
#|         essais += 1
#|     lever ErreurValeur("aucun jour férié trouvé dans les 800 prochains jours")
#|
#|
#| def ponts(annee, alsace_moselle=Faux):
#|     """Liste des ponts de l'année (jours ouvrés accolés à un férié)."""
#|     resultat = []
#|     deja = {}
#|     pour f in feries(annee, alsace_moselle):
#|         jour = f["jour_semaine"]
#|         candidats = []
#|         si jour == 1:
#|             candidats.ajouter(_date_depuis_jours(_vers_jours(f["annee"], f["mois"], f["jour"]) - 1))
#|         si jour == 3:
#|             candidats.ajouter(_date_depuis_jours(_vers_jours(f["annee"], f["mois"], f["jour"]) + 1))
#|         pour date dans candidats:
#|             cle = iso(date[0], date[1], date[2])
#|             si non (cle dans deja) et est_jour_ouvre(date[0], date[1], date[2], alsace_moselle):
#|                 deja[cle] = Vrai
#|                 resultat.ajouter({
#|                     "date": cle,
#|                     "annee": date[0],
#|                     "mois": date[1],
#|                     "jour": date[2],
#|                     "jour_semaine": jour_semaine(date[0], date[1], date[2]),
#|                     "nom": "Pont autour de " + f["nom"],
#|                 })
#|     retourner trier(resultat, key=lambda p: p["date"])
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
