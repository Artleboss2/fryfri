#@@FRYFRI:PAQUET planificateur@@
# ==========================================================================
# FRYFRI — paquet « planificateur »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/planificateur/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer planificateur » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_planificateur():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "planificateur")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "planificateur.fy")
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

installer_planificateur()
afficher("Paquet « planificateur » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER planificateur.fy@@
#| """Paquet planificateur : expressions cron à 5 champs et prochaines dates.
#|
#| Utilisation :
#|     importer planificateur
#|     afficher(planificateur.prochaine("30 8 * * 1-5", "2026-12-25 09:00"))
#| """
#|
#| _ALIAS = {
#|     "@quotidien": "0 0 * * *",
#|     "@horaire": "0 * * * *",
#|     "@hebdomadaire": "0 0 * * 0",
#|     "@mensuel": "0 0 1 * *",
#|     "@annuel": "0 0 1 1 *",
#| }
#|
#| _JOURS = ["dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi"]
#| _MOIS = [
#|     "janvier", "février", "mars", "avril", "mai", "juin",
#|     "juillet", "août", "septembre", "octobre", "novembre", "décembre",
#| ]
#|
#|
#| def _verifier_texte(valeur, nom):
#|     si type(valeur) != type(""):
#|         lever ErreurType(nom + " doit être une chaîne de caractères")
#|
#|
#| def _entier_champ(texte, nom, morceau):
#|     si texte == "":
#|         lever ErreurValeur("champ « " + nom + " » : valeur vide dans « " + morceau + " »")
#|     pour c dans texte:
#|         si c < "0" ou c > "9":
#|             lever ErreurValeur(
#|                 "champ « " + nom + " » : « " + texte + " » n'est pas un entier dans « " + morceau + " »"
#|             )
#|     retourner entier(texte)
#|
#|
#| def _valeur_champ(texte, nom, minimum_val, maximum_val, morceau):
#|     valeur = _entier_champ(texte, nom, morceau)
#|     si valeur < minimum_val ou valeur > maximum_val:
#|         lever ErreurValeur(
#|             "champ « " + nom + " » : " + chaine(valeur) + " est hors limites ("
#|             + chaine(minimum_val) + " à " + chaine(maximum_val) + ") dans « " + morceau + " »"
#|         )
#|     retourner valeur
#|
#|
#| def _analyser_champ(texte, nom, minimum_val, maximum_val):
#|     si texte == "":
#|         lever ErreurValeur("champ « " + nom + " » vide")
#|     valeurs = {}
#|     pour morceau_brut dans texte.diviser(","):
#|         morceau = morceau_brut.supprimer_espaces()
#|         si morceau == "":
#|             lever ErreurValeur("champ « " + nom + " » : élément vide dans « " + texte + " »")
#|         pas = 1
#|         base = morceau
#|         a_un_pas = "/" dans morceau
#|         si a_un_pas:
#|             parties = morceau.diviser("/")
#|             si longueur(parties) != 2 or parties[0] == "" or parties[1] == "":
#|                 lever ErreurValeur("champ « " + nom + " » : pas invalide dans « " + morceau + " »")
#|             base = parties[0]
#|             pas = _entier_champ(parties[1], nom, morceau)
#|             si pas <= 0:
#|                 lever ErreurValeur("champ « " + nom + " » : le pas doit être strictement positif dans « " + morceau + " »")
#|         si base == "*":
#|             debut = minimum_val
#|             fin = maximum_val
#|         sinonsi "-" dans base:
#|             bornes = base.diviser("-")
#|             si longueur(bornes) != 2:
#|                 lever ErreurValeur("champ « " + nom + " » : plage invalide dans « " + morceau + " »")
#|             debut = _valeur_champ(bornes[0], nom, minimum_val, maximum_val, morceau)
#|             fin = _valeur_champ(bornes[1], nom, minimum_val, maximum_val, morceau)
#|             si debut > fin:
#|                 lever ErreurValeur("champ « " + nom + " » : plage inversée « " + base + " » (début > fin)")
#|         sinon:
#|             debut = _valeur_champ(base, nom, minimum_val, maximum_val, morceau)
#|             si a_un_pas:
#|                 fin = maximum_val
#|             sinon:
#|                 fin = debut
#|         valeur = debut
#|         tantque valeur <= fin:
#|             valeurs[valeur] = Vrai
#|             valeur += pas
#|     liste = trier(valeurs.cles())
#|     si nom == "jour de la semaine":
#|         normalisee = []
#|         pour v dans liste:
#|             si v == 7:
#|                 si non (0 dans normalisee):
#|                     normalisee.ajouter(0)
#|             sinon:
#|                 normalisee.ajouter(v)
#|         normalisee.trier()
#|         retourner normalisee
#|     retourner liste
#|
#|
#| def analyser(expression):
#|     """Analyse une expression cron à 5 champs.
#|
#|     Champs : minute (0-59), heure (0-23), jour du mois (1-31), mois (1-12),
#|     jour de la semaine (0-6, 0 = dimanche ; 7 accepté comme dimanche).
#|     Accepte *, les listes avec virgules, les plages a-b et les pas /n.
#|     """
#|     _verifier_texte(expression, "l'expression cron")
#|     texte = expression.supprimer_espaces()
#|     si texte == "":
#|         lever ErreurValeur("expression cron vide")
#|     si texte.commencer_par("@"):
#|         cle = texte.minuscule()
#|         si non (cle dans _ALIAS):
#|             lever ErreurValeur(
#|                 "alias cron inconnu : « " + texte
#|                 + " » (alias acceptés : @quotidien, @horaire, @hebdomadaire, @mensuel, @annuel)"
#|             )
#|         texte = _ALIAS[cle]
#|     champs = texte.diviser()
#|     si longueur(champs) != 5:
#|         lever ErreurValeur(
#|             "expression cron invalide : 5 champs attendus (minute heure jour mois semaine), reçu "
#|             + chaine(longueur(champs)) + " dans « " + expression + " »"
#|         )
#|     retourner {
#|         "minutes": _analyser_champ(champs[0], "minute", 0, 59),
#|         "heures": _analyser_champ(champs[1], "heure", 0, 23),
#|         "jours": _analyser_champ(champs[2], "jour du mois", 1, 31),
#|         "mois": _analyser_champ(champs[3], "mois", 1, 12),
#|         "semaines": _analyser_champ(champs[4], "jour de la semaine", 0, 7),
#|         "jours_libres": champs[2] == "*",
#|         "semaines_libres": champs[4] == "*",
#|         "mois_libres": champs[3] == "*",
#|         "expression": expression,
#|     }
#|
#|
#| def _liste_francaise(elements):
#|     si longueur(elements) == 0:
#|         retourner ""
#|     si longueur(elements) == 1:
#|         retourner elements[0]
#|     si longueur(elements) == 2:
#|         retourner elements[0] + " et " + elements[1]
#|     retourner ", ".joindre(elements[:longueur(elements) - 1]) + " et " + elements[longueur(elements) - 1]
#|
#|
#| def _deux_chiffres(valeur):
#|     si valeur < 10:
#|         retourner "0" + chaine(valeur)
#|     retourner chaine(valeur)
#|
#|
#| def _pluriel(nom):
#|     si nom == "dimanche" ou nom == "samedi":
#|         retourner nom
#|     retourner nom + "s"
#|
#|
#| def _decrire_jours_semaine(semaines):
#|     noms = []
#|     pour s dans semaines:
#|         noms.ajouter(_JOURS[s])
#|     si semaines == [0, 6]:
#|         retourner "le week-end"
#|     si semaines == [1, 2, 3, 4, 5]:
#|         retourner "du lundi au vendredi"
#|     si longueur(semaines) == 1:
#|         retourner "chaque " + _JOURS[semaines[0]]
#|     pluriels = []
#|     pour nom dans noms:
#|         pluriels.ajouter(_pluriel(nom))
#|     retourner "les " + _liste_francaise(pluriels)
#|
#|
#| def decrire(expression):
#|     """Description lisible en français d'une expression cron."""
#|     a = analyser(expression)
#|     minutes = a["minutes"]
#|     heures = a["heures"]
#|     tous_minutes = longueur(minutes) == 60
#|     tous_heures = longueur(heures) == 24
#|     si tous_minutes et tous_heures:
#|         moment = "toutes les minutes"
#|     sinonsi tous_heures:
#|         si minutes == [0]:
#|             moment = "toutes les heures"
#|         sinon:
#|             valeurs = []
#|             pour m dans minutes:
#|                 valeurs.ajouter(chaine(m))
#|             moment = "toutes les heures aux minutes " + _liste_francaise(valeurs)
#|     sinon:
#|         horaires = []
#|         pour h dans heures:
#|             pour m dans minutes:
#|                 horaires.ajouter(_deux_chiffres(h) + ":" + _deux_chiffres(m))
#|         si longueur(horaires) > 8:
#|             moment = (
#|                 "à " + chaine(longueur(horaires)) + " horaires (de "
#|                 + horaires[0] + " à " + horaires[longueur(horaires) - 1] + ")"
#|             )
#|         sinon:
#|             moment = "à " + _liste_francaise(horaires)
#|     si a["jours_libres"] et a["semaines_libres"]:
#|         jour = "tous les jours"
#|     sinonsi a["jours_libres"]:
#|         jour = _decrire_jours_semaine(a["semaines"])
#|     sinonsi a["semaines_libres"]:
#|         valeurs = []
#|         pour j dans a["jours"]:
#|             valeurs.ajouter(chaine(j))
#|         si longueur(valeurs) == 1:
#|             jour = "le " + valeurs[0] + " du mois"
#|         sinon:
#|             jour = "les " + _liste_francaise(valeurs) + " du mois"
#|     sinon:
#|         valeurs = []
#|         pour j dans a["jours"]:
#|             valeurs.ajouter(chaine(j))
#|         jour = (
#|             "les " + _liste_francaise(valeurs) + " du mois ou "
#|             + _decrire_jours_semaine(a["semaines"])
#|         )
#|     mois_texte = ""
#|     si non a["mois_libres"]:
#|         noms_mois = []
#|         pour m dans a["mois"]:
#|             noms_mois.ajouter(_MOIS[m - 1])
#|         mois_texte = " en " + _liste_francaise(noms_mois)
#|     retourner jour + mois_texte + " " + moment
#|
#|
#| def _annee_bissextile(annee):
#|     retourner (annee % 4 == 0 et annee % 100 != 0) ou annee % 400 == 0
#|
#|
#| def _jours_dans_mois(annee, mois):
#|     si mois == 2:
#|         si _annee_bissextile(annee):
#|             retourner 29
#|         retourner 28
#|     si mois == 4 ou mois == 6 ou mois == 9 ou mois == 11:
#|         retourner 30
#|     retourner 31
#|
#|
#| def _jour_semaine(annee, mois, jour):
#|     decalages = [0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4]
#|     a = annee
#|     si mois < 3:
#|         a -= 1
#|     retourner (a + a // 4 - a // 100 + a // 400 + decalages[mois - 1] + jour) % 7
#|
#|
#| def _analyser_date(texte):
#|     _verifier_texte(texte, "la date")
#|     propre = texte.supprimer_espaces()
#|     si longueur(propre) != 16:
#|         lever ErreurValeur("date invalide : « " + texte + " » (format attendu AAAA-MM-JJ HH:MM)")
#|     si propre[4] != "-" ou propre[7] != "-":
#|         lever ErreurValeur("date invalide : « " + texte + " » (format attendu AAAA-MM-JJ HH:MM)")
#|     si propre[10] != " " et propre[10] != "T":
#|         lever ErreurValeur("date invalide : « " + texte + " » (format attendu AAAA-MM-JJ HH:MM)")
#|     si propre[13] != ":":
#|         lever ErreurValeur("date invalide : « " + texte + " » (format attendu AAAA-MM-JJ HH:MM)")
#|     annee = _entier_champ(propre[:4], "date", texte)
#|     mois = _entier_champ(propre[5:7], "date", texte)
#|     jour = _entier_champ(propre[8:10], "date", texte)
#|     heure = _entier_champ(propre[11:13], "date", texte)
#|     minute = _entier_champ(propre[14:16], "date", texte)
#|     si mois < 1 ou mois > 12:
#|         lever ErreurValeur("date invalide : « " + texte + " » (mois hors limites : 1 à 12)")
#|     si jour < 1 ou jour > _jours_dans_mois(annee, mois):
#|         lever ErreurValeur(
#|             "date invalide : « " + texte + " » (jour hors limites pour "
#|             + _MOIS[mois - 1] + " " + chaine(annee) + ")"
#|         )
#|     si heure > 23 or minute > 59:
#|         lever ErreurValeur("date invalide : « " + texte + " » (heure 0-23 et minute 0-59 attendues)")
#|     retourner [annee, mois, jour, heure, minute]
#|
#|
#| def _formater_date(annee, mois, jour, heure, minute):
#|     retourner (
#|         chaine(annee) + "-" + _deux_chiffres(mois) + "-" + _deux_chiffres(jour)
#|         + " " + _deux_chiffres(heure) + ":" + _deux_chiffres(minute)
#|     )
#|
#|
#| def _date_correspond(a, annee, mois, jour):
#|     si non (mois dans a["mois"]):
#|         retourner Faux
#|     jour_ok = jour dans a["jours"]
#|     semaine_ok = _jour_semaine(annee, mois, jour) dans a["semaines"]
#|     si a["jours_libres"] et a["semaines_libres"]:
#|         retourner Vrai
#|     si a["jours_libres"]:
#|         retourner semaine_ok
#|     si a["semaines_libres"]:
#|         retourner jour_ok
#|     retourner jour_ok ou semaine_ok
#|
#|
#| def correspond(expression, date):
#|     """Vrai si la date « AAAA-MM-JJ HH:MM » correspond à l'expression cron.
#|
#|     Quand le jour du mois et le jour de la semaine sont tous deux restreints,
#|     la date correspond si l'un ou l'autre correspond (règle cron classique).
#|     """
#|     a = analyser(expression)
#|     d = _analyser_date(date)
#|     si non _date_correspond(a, d[0], d[1], d[2]):
#|         retourner Faux
#|     si non (d[3] dans a["heures"]):
#|         retourner Faux
#|     si non (d[4] dans a["minutes"]):
#|         retourner Faux
#|     retourner Vrai
#|
#|
#| def _jour_suivant(annee, mois, jour):
#|     jour += 1
#|     si jour > _jours_dans_mois(annee, mois):
#|         jour = 1
#|         mois += 1
#|         si mois > 12:
#|             mois = 1
#|             annee += 1
#|     retourner [annee, mois, jour]
#|
#|
#| def prochaines(expression, depart="2026-01-01 00:00", nombre=5):
#|     """Liste des prochaines dates correspondantes, au format AAAA-MM-JJ HH:MM.
#|
#|     La date de départ est incluse si elle correspond. La recherche couvre au
#|     plus 8 années ; la liste peut donc être vide pour une date impossible.
#|     """
#|     a = analyser(expression)
#|     d = _analyser_date(depart)
#|     si type(nombre) != type(0):
#|         lever ErreurType("nombre doit être un entier strictement positif")
#|     si nombre <= 0:
#|         lever ErreurValeur("nombre doit être strictement positif (reçu " + chaine(nombre) + ")")
#|     si nombre > 1000:
#|         lever ErreurValeur("nombre doit être inférieur ou égal à 1000 (reçu " + chaine(nombre) + ")")
#|     resultats = []
#|     annee = d[0]
#|     mois = d[1]
#|     jour = d[2]
#|     heure_depart = d[3]
#|     minute_depart = d[4]
#|     premier = Vrai
#|     jours_parcourus = 0
#|     limite = 366 * 8
#|     tantque jours_parcourus < limite et longueur(resultats) < nombre:
#|         si _date_correspond(a, annee, mois, jour):
#|             pour h dans a["heures"]:
#|                 si premier et h < heure_depart:
#|                     continuer
#|                 pour m dans a["minutes"]:
#|                     si premier et h == heure_depart et m < minute_depart:
#|                         continuer
#|                     resultats.ajouter(_formater_date(annee, mois, jour, h, m))
#|                     si longueur(resultats) >= nombre:
#|                         retourner resultats
#|         premier = Faux
#|         suivant = _jour_suivant(annee, mois, jour)
#|         annee = suivant[0]
#|         mois = suivant[1]
#|         jour = suivant[2]
#|         jours_parcourus += 1
#|     retourner resultats
#|
#|
#| def prochaine(expression, depart="2026-01-01 00:00"):
#|     """Première date correspondante après depart (incluse), ou ErreurValeur."""
#|     liste = prochaines(expression, depart, 1)
#|     si longueur(liste) == 0:
#|         lever ErreurValeur(
#|             "aucune date ne correspond à « " + chaine(expression)
#|             + " » dans les 8 prochaines années après " + chaine(depart)
#|         )
#|     retourner liste[0]
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
