#@@FRYFRI:PAQUET liens_web@@
# ==========================================================================
# FRYFRI — paquet « liens_web »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/liens_web/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer liens_web » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_liens_web():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "liens_web")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "liens_web.fy")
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

installer_liens_web()
afficher("Paquet « liens_web » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER liens_web.fy@@
#| """Paquet liens_web : analyser, construire et normaliser des adresses Web.
#|
#| Inspiré de requests et de la bibliothèque urllib, écrit en Frython pur.
#| Aucun accès réseau : toutes les fonctions travaillent sur des chaînes.
#|
#| Utilisation :
#|     importer liens_web
#|     lien = liens_web.construire("https", "exemple.fr", "/guide", {"page": 2})
#|     afficher(liens_web.analyser(lien)["hote"])
#| """
#|
#| _HEX = "0123456789ABCDEF"
#| _NON_RESERVES = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~"
#|
#|
#| def _est_chiffre(c):
#|     code = ordinal(c)
#|     retourner code >= 48 et code <= 57
#|
#|
#| def _hex_octet(octet):
#|     retourner _HEX[(octet // 16) % 16] + _HEX[octet % 16]
#|
#|
#| def _valeur_hex(c):
#|     code = ordinal(c)
#|     si code >= 48 et code <= 57:
#|         retourner code - 48
#|     si code >= 65 et code <= 70:
#|         retourner code - 55
#|     si code >= 97 et code <= 102:
#|         retourner code - 87
#|     retourner -1
#|
#|
#| def encoder_champ(texte, espaces_plus=Faux):
#|     """Encode un texte pour un paramètre ou un segment d'adresse (UTF-8)."""
#|     donnees = chaine(texte).encoder("utf-8")
#|     morceaux = []
#|     pour octet dans donnees:
#|         si octet < 128:
#|             c = caractere(octet)
#|             si c dans _NON_RESERVES:
#|                 morceaux.ajouter(c)
#|             sinonsi c == " " et espaces_plus:
#|                 morceaux.ajouter("+")
#|             sinon:
#|                 morceaux.ajouter("%" + _hex_octet(octet))
#|         sinon:
#|             morceaux.ajouter("%" + _hex_octet(octet))
#|     retourner "".joindre(morceaux)
#|
#|
#| def decoder_champ(texte, plus_espace=Vrai):
#|     """Décode un texte encodé en pourcentage (%C3%A9, + pour espace...)."""
#|     source = chaine(texte)
#|     octets_resultat = []
#|     i = 0
#|     n = longueur(source)
#|     tantque i < n:
#|         c = source[i]
#|         si c == "%" et i + 2 < n:
#|             haut = _valeur_hex(source[i + 1])
#|             bas = _valeur_hex(source[i + 2])
#|             si haut >= 0 et bas >= 0:
#|                 octets_resultat.ajouter(haut * 16 + bas)
#|                 i += 3
#|                 continuer
#|         si c == "+" et plus_espace:
#|             octets_resultat.ajouter(32)
#|         sinon:
#|             pour octet dans c.encoder("utf-8"):
#|                 octets_resultat.ajouter(octet)
#|         i += 1
#|     essayer:
#|         retourner octets(octets_resultat).decoder("utf-8")
#|     sauf ErreurValeur:
#|         lever ErreurValeur("encodage pourcentage invalide dans « " + source + " »")
#|
#|
#| def _texte_valeur(valeur):
#|     si valeur == Rien:
#|         retourner ""
#|     retourner chaine(valeur)
#|
#|
#| def encoder_parametres(parametres, trier_cles=Faux):
#|     """Transforme un dictionnaire en chaîne de requête « cle=valeur&... »."""
#|     si type(parametres) != type({}):
#|         lever ErreurType("les paramètres doivent être un dictionnaire")
#|     morceaux = []
#|     cles = parametres.cles()
#|     si trier_cles:
#|         cles = trier(cles)
#|     pour cle dans cles:
#|         valeur = parametres[cle]
#|         si type(valeur) == type([]):
#|             pour element dans valeur:
#|                 morceaux.ajouter(encoder_champ(chaine(cle), Vrai) + "=" + encoder_champ(_texte_valeur(element), Vrai))
#|         sinon:
#|             morceaux.ajouter(encoder_champ(chaine(cle), Vrai) + "=" + encoder_champ(_texte_valeur(valeur), Vrai))
#|     retourner "&".joindre(morceaux)
#|
#|
#| def decoder_parametres(texte, plus_espace=Vrai):
#|     """Transforme une chaîne de requête en dictionnaire (dernière valeur gardée)."""
#|     resultat = {}
#|     source = chaine(texte)
#|     si source == "":
#|         retourner resultat
#|     pour morceau dans source.diviser("&"):
#|         si morceau == "":
#|             continuer
#|         i = morceau.trouver("=")
#|         si i < 0:
#|             resultat[decoder_champ(morceau, plus_espace)] = ""
#|         sinon:
#|             resultat[decoder_champ(morceau[:i], plus_espace)] = decoder_champ(morceau[i + 1:], plus_espace)
#|     retourner resultat
#|
#|
#| def _lire_port(texte):
#|     si texte == "":
#|         lever ErreurValeur("port manquant")
#|     pour c dans texte:
#|         si non _est_chiffre(c):
#|             lever ErreurValeur("port invalide : « " + texte + " »")
#|     valeur = entier(texte)
#|     si valeur < 0 ou valeur > 65535:
#|         lever ErreurValeur("port hors limites (0 à 65535) : " + texte)
#|     retourner valeur
#|
#|
#| def analyser(url):
#|     """Découpe une adresse web en schéma, hôte, port, chemin, requête et fragment."""
#|     texte = chaine(url).supprimer_espaces()
#|     fragment = ""
#|     i = texte.trouver("#")
#|     si i >= 0:
#|         fragment = texte[i + 1:]
#|         texte = texte[:i]
#|     requete = {}
#|     i = texte.trouver("?")
#|     si i >= 0:
#|         requete = decoder_parametres(texte[i + 1:])
#|         texte = texte[:i]
#|     schema = ""
#|     reste = texte
#|     i = texte.trouver("://")
#|     si i > 0:
#|         schema = texte[:i].minuscule()
#|         reste = texte[i + 3:]
#|     i = reste.trouver("/")
#|     si i >= 0:
#|         apres_hote = reste[:i]
#|         chemin = reste[i:]
#|     sinon:
#|         apres_hote = reste
#|         chemin = ""
#|     identifiants = ""
#|     i = apres_hote.trouver_dernier("@")
#|     si i >= 0:
#|         identifiants = apres_hote[:i]
#|         apres_hote = apres_hote[i + 1:]
#|     hote = apres_hote
#|     port = Rien
#|     si apres_hote.commencer_par("["):
#|         fin = apres_hote.trouver("]")
#|         si fin < 0:
#|             lever ErreurValeur("adresse invalide : crochet IPv6 non fermé")
#|         hote = apres_hote[:fin + 1]
#|         reste_port = apres_hote[fin + 1:]
#|         si reste_port.commencer_par(":"):
#|             port = _lire_port(reste_port[1:])
#|         sinonsi reste_port != "":
#|             lever ErreurValeur("adresse invalide : « " + texte + " »")
#|     sinonsi apres_hote.trouver(":") >= 0:
#|         i = apres_hote.trouver_dernier(":")
#|         hote = apres_hote[:i]
#|         port = _lire_port(apres_hote[i + 1:])
#|     retourner {
#|         "schema": schema,
#|         "identifiants": identifiants,
#|         "hote": hote.minuscule(),
#|         "port": port,
#|         "chemin": chemin,
#|         "requete": requete,
#|         "fragment": fragment
#|     }
#|
#|
#| def normaliser_chemin(chemin):
#|     """Nettoie un chemin web : séparateurs, segments vides, points et doubles points."""
#|     base = chaine(chemin).remplacer("\\", "/")
#|     absolu = base.commencer_par("/")
#|     avait_slash = base.finir_par("/")
#|     segments = []
#|     pour morceau dans base.diviser("/"):
#|         si morceau == "" ou morceau == ".":
#|             continuer
#|         si morceau == "..":
#|             si longueur(segments) > 0 et segments[longueur(segments) - 1] != "..":
#|                 segments.extraire()
#|             sinonsi non absolu:
#|                 segments.ajouter("..")
#|         sinon:
#|             segments.ajouter(morceau)
#|     resultat = "/".joindre(segments)
#|     si absolu:
#|         resultat = "/" + resultat
#|     si resultat == "" et absolu:
#|         retourner "/"
#|     si avait_slash et resultat != "" et non resultat.finir_par("/"):
#|         resultat += "/"
#|     retourner resultat
#|
#|
#| def _hote_port(hote, port):
#|     si port == Rien:
#|         retourner hote
#|     retourner hote + ":" + chaine(port)
#|
#|
#| def construire(schema, hote, chemin="/", parametres=Rien, fragment="", port=Rien, identifiants=""):
#|     """Assemble une adresse web à partir de ses composants."""
#|     s = chaine(schema).minuscule().supprimer_espaces()
#|     h = chaine(hote).supprimer_espaces()
#|     si s == "":
#|         lever ErreurValeur("schéma manquant")
#|     si h == "":
#|         lever ErreurValeur("hôte manquant")
#|     morceaux = [s, "://"]
#|     si identifiants != "" et identifiants != Rien:
#|         morceaux.ajouter(chaine(identifiants) + "@")
#|     morceaux.ajouter(h)
#|     si port != Rien:
#|         morceaux.ajouter(":" + chaine(_lire_port(chaine(port))))
#|     c = chaine(chemin)
#|     si c == "":
#|         c = "/"
#|     si non c.commencer_par("/"):
#|         c = "/" + c
#|     morceaux.ajouter(c)
#|     si parametres != Rien:
#|         si type(parametres) != type({}):
#|             lever ErreurType("les paramètres doivent être un dictionnaire")
#|         requete = encoder_parametres(parametres)
#|         si requete != "":
#|             morceaux.ajouter("?" + requete)
#|     si fragment != "" et fragment != Rien:
#|         f = chaine(fragment)
#|         si f.commencer_par("#"):
#|             f = f[1:]
#|         morceaux.ajouter("#" + f)
#|     retourner "".joindre(morceaux)
#|
#|
#| def normaliser(url):
#|     """Normalise une adresse : hôte minuscule, port par défaut retiré, chemin nettoyé."""
#|     infos = analyser(url)
#|     schema = infos["schema"]
#|     hote = infos["hote"]
#|     port = infos["port"]
#|     si (schema == "http" et port == 80) ou (schema == "https" et port == 443):
#|         port = Rien
#|     chemin = normaliser_chemin(infos["chemin"])
#|     si chemin == "" et schema != "":
#|         chemin = "/"
#|     resultat = ""
#|     si schema != "":
#|         resultat = schema + "://"
#|     resultat += _hote_port(hote, port) + chemin
#|     si longueur(infos["requete"]) > 0:
#|         resultat += "?" + encoder_parametres(infos["requete"], Vrai)
#|     si infos["fragment"] != "":
#|         resultat += "#" + infos["fragment"]
#|     retourner resultat
#|
#|
#| def sans_fragment(url):
#|     """Retire le fragment (#...) d'une adresse."""
#|     texte = chaine(url)
#|     i = texte.trouver("#")
#|     si i >= 0:
#|         retourner texte[:i]
#|     retourner texte
#|
#|
#| def sans_parametres(url):
#|     """Retire la chaîne de requête (?...) d'une adresse, en gardant le fragment."""
#|     texte = sans_fragment(url)
#|     i = texte.trouver("?")
#|     si i >= 0:
#|         texte = texte[:i]
#|     fragment = analyser(url)["fragment"]
#|     si fragment != "":
#|         texte += "#" + fragment
#|     retourner texte
#|
#|
#| def resoudre(base, relatif):
#|     """Résout une adresse relative par rapport à une adresse de base."""
#|     cible = chaine(relatif).supprimer_espaces()
#|     si cible == "":
#|         retourner normaliser(base)
#|     si cible.trouver("://") > 0:
#|         retourner normaliser(cible)
#|     infos = analyser(base)
#|     schema = infos["schema"]
#|     racine = ""
#|     si schema != "":
#|         racine = schema + "://"
#|     racine += _hote_port(infos["hote"], infos["port"])
#|     si cible.commencer_par("//"):
#|         retourner normaliser(schema + ":" + cible)
#|     si cible.commencer_par("#"):
#|         retourner sans_fragment(normaliser(base)) + cible
#|     si cible.commencer_par("?"):
#|         retourner normaliser(sans_parametres(sans_fragment(base))) + cible
#|     si cible.commencer_par("/"):
#|         retourner normaliser(racine + cible)
#|     chemin_base = normaliser_chemin(infos["chemin"])
#|     si non chemin_base.commencer_par("/"):
#|         chemin_base = "/" + chemin_base
#|     i = chemin_base.trouver_dernier("/")
#|     dossier = chemin_base[:i + 1]
#|     retourner normaliser(racine + dossier + cible)
#|
#|
#| def parametre(url, nom, defaut=Rien):
#|     """Renvoie la valeur d'un paramètre de requête, ou la valeur par défaut."""
#|     retourner analyser(url)["requete"].obtenir(chaine(nom), defaut)
#|
#|
#| def ajouter_parametre(url, nom, valeur):
#|     """Ajoute ou remplace un paramètre de requête dans une adresse."""
#|     infos = analyser(url)
#|     requete = infos["requete"]
#|     requete[chaine(nom)] = valeur
#|     debut = sans_fragment(url)
#|     i = debut.trouver("?")
#|     si i >= 0:
#|         debut = debut[:i]
#|     resultat = debut + "?" + encoder_parametres(requete)
#|     si infos["fragment"] != "":
#|         resultat += "#" + infos["fragment"]
#|     retourner resultat
#|
#|
#| def hote(url):
#|     """Renvoie l'hôte (domaine ou adresse) d'une adresse Web."""
#|     retourner analyser(url)["hote"]
#|
#|
#| def est_https(url):
#|     """Indique si une adresse utilise le schéma https."""
#|     essayer:
#|         retourner analyser(url)["schema"] == "https"
#|     sauf ErreurValeur:
#|         retourner Faux
#|
#|
#| def est_valide(url):
#|     """Indique si une adresse web http ou https semble valide."""
#|     essayer:
#|         infos = analyser(url)
#|     sauf ErreurValeur:
#|         retourner Faux
#|     si infos["schema"] != "http" et infos["schema"] != "https":
#|         retourner Faux
#|     valeur_hote = infos["hote"]
#|     si valeur_hote == "" ou valeur_hote.trouver(" ") >= 0:
#|         retourner Faux
#|     retourner Vrai
#|
#|
#| def resume(url):
#|     """Renvoie un résumé court « hôte/chemin?requête » d'une adresse."""
#|     infos = analyser(url)
#|     texte = _hote_port(infos["hote"], infos["port"]) + infos["chemin"]
#|     si longueur(infos["requete"]) > 0:
#|         texte += "?" + encoder_parametres(infos["requete"])
#|     retourner texte
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
