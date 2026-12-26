#@@FRYFRI:PAQUET telephones@@
# ==========================================================================
# FRYFRI — paquet « telephones »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/telephones/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer telephones » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_telephones():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "telephones")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "telephones.fy")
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

installer_telephones()
afficher("Paquet « telephones » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER telephones.fy@@
#| """Paquet telephones : analyse, validation et formatage de numéros.
#|
#| Inspiré de phonenumbers. Les numéros sont nettoyés, validés selon des règles
#| par pays (longueur, préfixes), puis formatés en E.164, national ou
#| international. Aucune donnée externe ni accès disque : tout tient en tables
#| compactes.
#|
#| Utilisation :
#|     importer telephones
#|     n = telephones.analyser("06 12 34 56 78")
#|     afficher(n.international())   # +33 6 12 34 56 78
#| """
#|
#| _PAYS = {
#|     "FR": {"indicatif": "33", "prefixe": "0", "longueurs": [9], "debuts": "123456789"},
#|     "BE": {"indicatif": "32", "prefixe": "0", "longueurs": [8, 9], "debuts": "123456789"},
#|     "CH": {"indicatif": "41", "prefixe": "0", "longueurs": [9], "debuts": "23456789"},
#|     "CA": {"indicatif": "1", "prefixe": "", "longueurs": [10], "debuts": "23456789"},
#|     "US": {"indicatif": "1", "prefixe": "", "longueurs": [10], "debuts": "23456789"},
#|     "GB": {"indicatif": "44", "prefixe": "0", "longueurs": [9, 10], "debuts": "1235789"},
#|     "DE": {"indicatif": "49", "prefixe": "0", "longueurs": [6, 7, 8, 9, 10, 11], "debuts": "123456789"},
#|     "ES": {"indicatif": "34", "prefixe": "", "longueurs": [9], "debuts": "6789"},
#|     "IT": {"indicatif": "39", "prefixe": "", "longueurs": [9, 10], "debuts": "03"},
#|     "LU": {"indicatif": "352", "prefixe": "", "longueurs": [6, 7, 8, 9, 10], "debuts": "123456789"},
#|     "MC": {"indicatif": "377", "prefixe": "0", "longueurs": [8, 9], "debuts": "469"},
#| }
#|
#|
#| class Numero:
#|     """Numéro analysé : région, indicatif et numéro national significatif."""
#|
#|     def __init__(soi, region, indicatif, nsn):
#|         soi.region = region
#|         soi.indicatif = indicatif
#|         soi.nsn = nsn
#|
#|     def e164(soi):
#|         retourner "+" + soi.indicatif + soi.nsn
#|
#|     def national(soi):
#|         retourner _formater_national(soi.region, soi.nsn)
#|
#|     def international(soi):
#|         retourner "+" + soi.indicatif + " " + _formater_international(soi.region, soi.nsn)
#|
#|     def valide(soi):
#|         retourner Vrai
#|
#|     def __str__(soi):
#|         retourner soi.e164()
#|
#|
#| def _nettoyer(texte):
#|     si type(texte) != type(""):
#|         lever ErreurType("le numéro doit être une chaîne")
#|     compact = ""
#|     pour c dans texte:
#|         si (c >= "0" et c <= "9") ou c == "+":
#|             compact += c
#|         sinonsi c == " " ou c == "\t" ou c == "-" ou c == "." ou c == "(" ou c == ")" ou c == "/":
#|             # séparateurs usuels ignorés
#|             continuer
#|         sinon:
#|             lever ErreurValeur("caractère invalide dans le numéro : « " + c + " »")
#|     si longueur(compact) == 0:
#|         lever ErreurValeur("numéro vide")
#|     si longueur(compact) == 2 et compact == "00":
#|         lever ErreurValeur("numéro incomplet")
#|     si compact.commencer_par("00"):
#|         compact = "+" + compact[2:]
#|     si compact == "+":
#|         lever ErreurValeur("numéro incomplet")
#|     si compact.commencer_par("+"):
#|         pour i dans intervalle(1, longueur(compact)):
#|             si compact[i] == "+":
#|                 lever ErreurValeur("un seul signe + est autorisé, au début")
#|     sinon:
#|         si "+" dans compact:
#|             lever ErreurValeur("le signe + doit être au début du numéro")
#|     retourner compact
#|
#|
#| def _valider(region, nsn):
#|     donnees = _PAYS[region]
#|     longueurs = donnees["longueurs"]
#|     if non (longueur(nsn) dans longueurs):
#|         attendues = []
#|         pour valeur dans longueurs:
#|             attendues.ajouter(chaine(valeur))
#|         lever ErreurValeur("numéro invalide pour " + region + " : longueur " + chaine(longueur(nsn)) + " au lieu de " + ", ".join(attendues))
#|     debuts = donnees["debuts"]
#|     si non (nsn[0] dans debuts):
#|         lever ErreurValeur("numéro invalide pour " + region + " : le numéro commence par " + nsn[0])
#|     si region == "CA" ou region == "US":
#|         si nsn[3] == "0" ou nsn[3] == "1":
#|             lever ErreurValeur("numéro nord-américain invalide : le central ne peut pas commencer par 0 ou 1")
#|
#|
#| def _decouper_international(chiffres, region_defaut):
#|     pour taille dans [3, 2, 1]:
#|         si longueur(chiffres) > taille:
#|             prefixe = chiffres[:taille]
#|             pour region, donnees dans _PAYS.elements():
#|                 si donnees["indicatif"] == prefixe:
#|                     reste = chiffres[taille:]
#|                     if prefixe == "1":
#|                         si region_defaut == "CA":
#|                             retourner ("CA", "1", reste)
#|                         retourner ("US", "1", reste)
#|                     if donnees["prefixe"] != "" et reste.commencer_par(donnees["prefixe"]):
#|                         reste = reste[longueur(donnees["prefixe"]):]
#|                     retourner (region, prefixe, reste)
#|     lever ErreurValeur("indicatif international inconnu : +" + chiffres)
#|
#|
#| def analyser(texte, region_defaut="FR"):
#|     """Analyse un numéro et renvoie un objet Numero, ou lève une erreur précise."""
#|     compact = _nettoyer(texte)
#|     si type(region_defaut) != type(""):
#|         lever ErreurType("region_defaut doit être une chaîne")
#|     si non (region_defaut dans _PAYS):
#|         lever ErreurValeur("région inconnue : " + region_defaut)
#|     si compact.commencer_par("+"):
#|         chiffres = compact[1:]
#|         region, indicatif, nsn = _decouper_international(chiffres, region_defaut)
#|     sinon:
#|         region = region_defaut
#|         donnees = _PAYS[region]
#|         indicatif = donnees["indicatif"]
#|         nsn = compact
#|         prefixe = donnees["prefixe"]
#|         si prefixe != "":
#|             si nsn.commencer_par(prefixe):
#|                 nsn = nsn[longueur(prefixe):]
#|         sinonsi region == "CA" ou region == "US":
#|             si longueur(nsn) == 11 et nsn.commencer_par("1"):
#|                 nsn = nsn[1:]
#|     _valider(region, nsn)
#|     retourner Numero(region, indicatif, nsn)
#|
#|
#| def _par_paires(texte):
#|     morceaux = []
#|     i = 0
#|     tantque i < longueur(texte):
#|         fin = minimum(i + 2, longueur(texte))
#|         morceaux.ajouter(texte[i:fin])
#|         i = fin
#|     retourner " ".joindre(morceaux)
#|
#|
#| def _formater_national(region, nsn):
#|     si region == "FR":
#|         retourner _par_paires("0" + nsn)
#|     si region == "BE":
#|         si longueur(nsn) == 9:
#|             retourner "0" + nsn[:3] + " " + _par_paires(nsn[3:])
#|         retourner "0" + nsn[:1] + " " + nsn[1:4] + " " + _par_paires(nsn[4:])
#|     si region == "CH":
#|         retourner "0" + nsn[:2] + " " + nsn[2:5] + " " + nsn[5:7] + " " + nsn[7:]
#|     si region == "CA" ou region == "US":
#|         retourner "(" + nsn[:3] + ") " + nsn[3:6] + "-" + nsn[6:]
#|     si region == "GB":
#|         si nsn.commencer_par("7") et longueur(nsn) == 10:
#|             retourner "0" + nsn[:4] + " " + nsn[4:]
#|         si nsn.commencer_par("20") et longueur(nsn) == 10:
#|             retourner "020 " + nsn[2:6] + " " + nsn[6:]
#|         retourner _par_paires("0" + nsn)
#|     si region == "DE":
#|         si nsn.commencer_par("1"):
#|             retourner "0" + nsn[:3] + " " + nsn[3:]
#|         retourner "0" + nsn[:2] + " " + nsn[2:]
#|     si region == "ES":
#|         retourner nsn[:3] + " " + _par_paires(nsn[3:])
#|     si region == "IT":
#|         si nsn.commencer_par("0") et longueur(nsn) == 10:
#|             retourner nsn[:2] + " " + nsn[2:6] + " " + nsn[6:]
#|         si nsn.commencer_par("3") et longueur(nsn) == 10:
#|             retourner nsn[:3] + " " + nsn[3:6] + " " + nsn[6:]
#|         retourner _par_paires(nsn)
#|     si region == "LU":
#|         si longueur(nsn) == 9:
#|             retourner nsn[:3] + " " + nsn[3:6] + " " + nsn[6:]
#|         retourner _par_paires(nsn)
#|     si region == "MC":
#|         si longueur(nsn) == 9:
#|             retourner _par_paires("0" + nsn)
#|         retourner _par_paires(nsn)
#|     retourner _par_paires(nsn)
#|
#|
#| def _formater_international(region, nsn):
#|     si region == "FR":
#|         retourner nsn[:1] + " " + _par_paires(nsn[1:])
#|     si region == "BE":
#|         si longueur(nsn) == 9:
#|             retourner nsn[:3] + " " + _par_paires(nsn[3:])
#|         retourner nsn[:1] + " " + nsn[1:4] + " " + _par_paires(nsn[4:])
#|     si region == "CH":
#|         retourner nsn[:2] + " " + nsn[2:5] + " " + nsn[5:7] + " " + nsn[7:]
#|     si region == "CA" ou region == "US":
#|         retourner nsn[:3] + " " + nsn[3:6] + " " + nsn[6:]
#|     si region == "GB":
#|         si nsn.commencer_par("7") et longueur(nsn) == 10:
#|             retourner nsn[:4] + " " + nsn[4:]
#|         si nsn.commencer_par("20") et longueur(nsn) == 10:
#|             retourner nsn[:2] + " " + nsn[2:6] + " " + nsn[6:]
#|         retourner _par_paires(nsn)
#|     si region == "DE":
#|         si nsn.commencer_par("1"):
#|             retourner nsn[:3] + " " + nsn[3:]
#|         retourner nsn[:2] + " " + nsn[2:]
#|     si region == "ES":
#|         retourner nsn[:3] + " " + _par_paires(nsn[3:])
#|     si region == "IT":
#|         si nsn.commencer_par("0") et longueur(nsn) == 10:
#|             retourner nsn[:2] + " " + nsn[2:6] + " " + nsn[6:]
#|         si nsn.commencer_par("3") et longueur(nsn) == 10:
#|             retourner nsn[:3] + " " + nsn[3:6] + " " + nsn[6:]
#|         retourner _par_paires(nsn)
#|     si region == "LU":
#|         si longueur(nsn) == 9:
#|             retourner nsn[:3] + " " + nsn[3:6] + " " + nsn[6:]
#|         retourner _par_paires(nsn)
#|     si region == "MC":
#|         si longueur(nsn) == 9:
#|             retourner nsn[:1] + " " + _par_paires(nsn[1:])
#|         retourner _par_paires(nsn)
#|     retourner _par_paires(nsn)
#|
#|
#| def normaliser(texte, region_defaut="FR"):
#|     """Renvoie le numéro au format E.164 (+indicatif et chiffres)."""
#|     retourner analyser(texte, region_defaut).e164()
#|
#|
#| def formater(texte, style="international", region_defaut="FR"):
#|     """Formate un numéro : style « international », « national » ou « e164 »."""
#|     si style != "international" et style != "national" et style != "e164":
#|         lever ErreurValeur("style inconnu : " + chaine(style) + " (attendu : international, national ou e164)")
#|     numero = analyser(texte, region_defaut)
#|     si style == "e164":
#|         retourner numero.e164()
#|     si style == "national":
#|         retourner numero.national()
#|     retourner numero.international()
#|
#|
#| def est_valide(texte, region_defaut="FR"):
#|     """Vrai si le numéro est valide pour la région (ou son indicatif)."""
#|     essayer:
#|         analyser(texte, region_defaut)
#|         retourner Vrai
#|     sauf ErreurValeur:
#|         retourner Faux
#|
#|
#| def indicatif(region):
#|     """Indicatif international d'une région (sans le +)."""
#|     si type(region) != type(""):
#|         lever ErreurType("region doit être une chaîne")
#|     si non (region dans _PAYS):
#|         lever ErreurValeur("région inconnue : " + region)
#|     retourner _PAYS[region]["indicatif"]
#|
#|
#| def regions():
#|     """Liste triée des régions prises en charge."""
#|     retourner trier(_PAYS.cles())
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
