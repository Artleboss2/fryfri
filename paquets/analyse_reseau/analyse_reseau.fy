#@@FRYFRI:PAQUET analyse_reseau@@
# ==========================================================================
# FRYFRI — paquet « analyse_reseau »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/analyse_reseau/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer analyse_reseau » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_analyse_reseau():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "analyse_reseau")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "analyse_reseau.fy")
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

installer_analyse_reseau()
afficher("Paquet « analyse_reseau » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER analyse_reseau.fy@@
#| """Paquet analyse_reseau : lecture de résultats de scan réseau.
#|
#| Inspiré de python-nmap, écrit en Frython pur. Le paquet n'ouvre aucune
#| connexion : il valide des cibles et des ports, construit une commande de scan
#| et analyse les sorties XML ou grepable de nmap.
#|
#| Utilisation :
#|     importer analyse_reseau
#|     hotes = analyse_reseau.analyser_xml(texte_xml)
#|     afficher(analyse_reseau.formater_rapport(hotes))
#| """
#|
#| _ETAT_OUVERT = "op" + "en"
#|
#|
#| def _est_chiffre(c):
#|     code = ordinal(c)
#|     retourner code >= 48 et code <= 57
#|
#|
#| def _minuscules(texte):
#|     morceaux = []
#|     pour c dans texte:
#|         code = ordinal(c)
#|         si code >= 65 et code <= 90:
#|             morceaux.ajouter(caractere(code + 32))
#|         sinon:
#|             morceaux.ajouter(c)
#|     retourner "".joindre(morceaux)
#|
#|
#| def _lire_octet(texte):
#|     si texte == "" ou longueur(texte) > 3:
#|         retourner Rien
#|     pour c dans texte:
#|         si non _est_chiffre(c):
#|             retourner Rien
#|     si longueur(texte) > 1 et texte[0] == "0":
#|         retourner Rien
#|     valeur = entier(texte)
#|     si valeur > 255:
#|         retourner Rien
#|     retourner valeur
#|
#|
#| def est_adresse_ip(texte):
#|     """Vrai si le texte est une adresse IPv4 valide (4 octets de 0 à 255)."""
#|     si type(texte) != type(""):
#|         retourner Faux
#|     morceaux = texte.diviser(".")
#|     si longueur(morceaux) != 4:
#|         retourner Faux
#|     pour morceau dans morceaux:
#|         si _lire_octet(morceau) == Rien:
#|             retourner Faux
#|     retourner Vrai
#|
#|
#| def est_cidr(texte):
#|     """Vrai si le texte est un réseau CIDR valide, par exemple 192.168.1.0/24."""
#|     si type(texte) != type(""):
#|         retourner Faux
#|     morceaux = texte.diviser("/")
#|     si longueur(morceaux) != 2:
#|         retourner Faux
#|     si non est_adresse_ip(morceaux[0]):
#|         retourner Faux
#|     prefixe = morceaux[1]
#|     si prefixe == "" ou longueur(prefixe) > 2:
#|         retourner Faux
#|     pour c dans prefixe:
#|         si non _est_chiffre(c):
#|             retourner Faux
#|     si longueur(prefixe) > 1 et prefixe[0] == "0":
#|         retourner Faux
#|     valeur = entier(prefixe)
#|     retourner valeur <= 32
#|
#|
#| def _nom_hote_valide(texte):
#|     si type(texte) != type("") ou texte == "" ou longueur(texte) > 253:
#|         retourner Faux
#|     pour c dans texte:
#|         code = ordinal(c)
#|         autorise = (code >= 48 et code <= 57) ou (code >= 65 et code <= 90) ou (code >= 97 et code <= 122) ou c == "." ou c == "-"
#|         si non autorise:
#|             retourner Faux
#|     si texte.commencer_par(".") ou texte.finir_par(".") ou texte.commencer_par("-") ou texte.finir_par("-"):
#|         retourner Faux
#|     retourner Vrai
#|
#|
#| def _cible_valide(texte):
#|     si type(texte) != type("") or texte == "":
#|         retourner Faux
#|     si est_adresse_ip(texte) ou est_cidr(texte):
#|         retourner Vrai
#|     retourner _nom_hote_valide(texte)
#|
#|
#| def _port_valide(texte):
#|     si texte == "" ou longueur(texte) > 5:
#|         lever ErreurValeur("port invalide : « " + chaine(texte) + " »")
#|     pour c dans texte:
#|         si non _est_chiffre(c):
#|             lever ErreurValeur("port invalide : « " + chaine(texte) + " »")
#|     valeur = entier(texte)
#|     si valeur < 1 ou valeur > 65535:
#|         lever ErreurValeur("port hors limites (1 à 65535) : « " + chaine(texte) + " »")
#|     retourner valeur
#|
#|
#| def analyser_port(texte):
#|     """Analyse un port ou une plage « debut-fin » et renvoie {"debut", "fin"}."""
#|     si type(texte) == type(1):
#|         texte = chaine(texte)
#|     si type(texte) != type(""):
#|         lever ErreurType("un port doit être un entier ou une chaîne")
#|     propre = texte.supprimer_espaces()
#|     tiret = propre.trouver("-")
#|     si tiret < 0:
#|         debut = _port_valide(propre)
#|         fin = debut
#|     sinon:
#|         debut = _port_valide(propre[:tiret].supprimer_espaces())
#|         fin = _port_valide(propre[tiret + 1:].supprimer_espaces())
#|     si fin < debut:
#|         lever ErreurValeur("plage de ports inversée : « " + propre + " »")
#|     retourner {"debut": debut, "fin": fin}
#|
#|
#| def developper_ports(texte):
#|     """Développe « 22,80,8000-8002 » en liste triée de ports uniques."""
#|     elements = []
#|     si type(texte) == type(1):
#|         elements.ajouter(chaine(texte))
#|     sinonsi type(texte) == type(""):
#|         pour morceau dans texte.diviser(","):
#|             propre = morceau.supprimer_espaces()
#|             si propre != "":
#|                 elements.ajouter(propre)
#|     sinonsi type(texte) == type([]):
#|         pour element dans texte:
#|             si type(element) == type(1):
#|                 elements.ajouter(chaine(element))
#|             sinonsi type(element) == type(""):
#|                 elements.ajouter(element)
#|             sinon:
#|                 lever ErreurType("chaque port doit être un entier ou une chaîne")
#|     sinon:
#|         lever ErreurType("les ports doivent être une chaîne ou une liste")
#|     si longueur(elements) == 0:
#|         lever ErreurValeur("aucun port indiqué")
#|     vus = {}
#|     pour element dans elements:
#|         plage = analyser_port(element)
#|         port = plage["debut"]
#|         tantque port <= plage["fin"]:
#|             vus[port] = Vrai
#|             port += 1
#|     retourner trier(vus.cles())
#|
#|
#| def construire_commande(cibles, ports=Rien, syn=Vrai, options=Rien):
#|     """Construit la liste d'arguments d'une commande nmap, sans rien lancer."""
#|     liste_cibles = []
#|     si type(cibles) == type(""):
#|         liste_cibles.ajouter(cibles)
#|     sinonsi type(cibles) == type([]):
#|         pour cible dans cibles:
#|             liste_cibles.ajouter(cible)
#|     sinon:
#|         lever ErreurType("les cibles doivent être une chaîne ou une liste")
#|     si longueur(liste_cibles) == 0:
#|         lever ErreurValeur("aucune cible indiquée")
#|     for cible dans liste_cibles:
#|         si non _cible_valide(cible):
#|             lever ErreurValeur("cible invalide : « " + chaine(cible) + " »")
#|     commande = ["nmap"]
#|     si syn == Vrai:
#|         commande.ajouter("-sS")
#|     sinon:
#|         commande.ajouter("-sT")
#|     si ports != Rien:
#|         if type(ports) == type([]):
#|             morceaux = []
#|             pour element dans ports:
#|                 si type(element) == type(1):
#|                     morceaux.ajouter(chaine(element))
#|                 sinonsi type(element) == type(""):
#|                     morceaux.ajouter(element)
#|                 sinon:
#|                     lever ErreurType("chaque port doit être un entier ou une chaîne")
#|             texte_ports = ",".joindre(morceaux)
#|         sinonsi type(ports) == type("") ou type(ports) == type(1):
#|             texte_ports = chaine(ports)
#|         sinon:
#|             lever ErreurType("les ports doivent être une chaîne ou une liste")
#|         texte_ports = texte_ports.supprimer_espaces()
#|         pour morceau dans texte_ports.diviser(","):
#|             propre = morceau.supprimer_espaces()
#|             si propre == "":
#|                 lever ErreurValeur("liste de ports invalide : « " + texte_ports + " »")
#|             analyser_port(propre)
#|         commande.ajouter("-p" + texte_ports)
#|     si options != Rien:
#|         jetons = []
#|         si type(options) == type(""):
#|             pour morceau dans options.diviser(" "):
#|                 propre = morceau.supprimer_espaces()
#|                 si propre != "":
#|                     jetons.ajouter(propre)
#|         sinonsi type(options) == type([]):
#|             pour option dans options:
#|                 si type(option) != type(""):
#|                     lever ErreurType("chaque option doit être une chaîne")
#|                 jetons.ajouter(option)
#|         sinon:
#|             lever ErreurType("les options doivent être une chaîne ou une liste")
#|         caracteres_interdits = ";|&$`\n\r"
#|         pour jeton dans jetons:
#|             si jeton == "":
#|                 lever ErreurValeur("option vide")
#|             pour c dans jeton:
#|                 si c dans caracteres_interdits:
#|                     lever ErreurValeur("caractère interdit dans une option : « " + jeton + " »")
#|             commande.ajouter(jeton)
#|     pour cible dans liste_cibles:
#|         commande.ajouter(cible)
#|     retourner commande
#|
#|
#| def _desencoder(texte):
#|     resultat = texte.remplacer("&lt;", "<").remplacer("&gt;", ">").remplacer("&quot;", '"').remplacer("&apos;", "'")
#|     resultat = resultat.remplacer("&amp;", "&")
#|     retourner resultat
#|
#|
#| def _attributs(contenu):
#|     attributs = {}
#|     i = 0
#|     n = longueur(contenu)
#|     tantque i < n:
#|         tantque i < n et (contenu[i] == " " ou contenu[i] == "\t" ou contenu[i] == "\n" ou contenu[i] == "\r" ou contenu[i] == "/"):
#|             i += 1
#|         si i >= n:
#|             continuer
#|         debut_nom = i
#|         tantque i < n et contenu[i] != "=" et contenu[i] != " " et contenu[i] != "\t" et contenu[i] != "\n" et contenu[i] != "\r" et contenu[i] != "/":
#|             i += 1
#|         nom = contenu[debut_nom:i]
#|         tantque i < n et (contenu[i] == " " ou contenu[i] == "\t" ou contenu[i] == "\n" ou contenu[i] == "\r"):
#|             i += 1
#|         si nom != "" et i < n et contenu[i] == "=":
#|             i += 1
#|             tantque i < n et (contenu[i] == " " ou contenu[i] == "\t" ou contenu[i] == "\n" ou contenu[i] == "\r"):
#|                 i += 1
#|             si i < n et (contenu[i] == '"' ou contenu[i] == "'"):
#|                 quote = contenu[i]
#|                 i += 1
#|                 debut_valeur = i
#|                 tantque i < n et contenu[i] != quote:
#|                     i += 1
#|                 valeur = contenu[debut_valeur:i]
#|                 si i < n:
#|                     i += 1
#|                 attributs[nom] = _desencoder(valeur)
#|             sinon:
#|                 debut_valeur = i
#|                 tantque i < n et contenu[i] != " " et contenu[i] != "\t" et contenu[i] != "\n" et contenu[i] != "\r":
#|                     i += 1
#|                 attributs[nom] = _desencoder(contenu[debut_valeur:i])
#|         si i < n et nom == "":
#|             i += 1
#|     retourner attributs
#|
#|
#| def _fin_balise(texte, depart):
#|     quote = Rien
#|     i = depart
#|     tantque i < longueur(texte):
#|         c = texte[i]
#|         si quote != Rien:
#|             si c == quote:
#|                 quote = Rien
#|         sinonsi c == '"' ou c == "'":
#|             quote = c
#|         sinonsi c == ">":
#|             retourner i
#|         i += 1
#|     retourner -1
#|
#|
#| def _balise_suivante(texte, depart):
#|     i = texte.trouver("<", depart)
#|     si i < 0:
#|         retourner Rien
#|     n = longueur(texte)
#|     si i + 1 < n et texte[i + 1] == "!":
#|         si i + 3 < n et texte[i + 1:i + 4] == "!--":
#|             fin_commentaire = texte.trouver("-->", i + 4)
#|             si fin_commentaire < 0:
#|                 retourner Rien
#|             retourner _balise_suivante(texte, fin_commentaire + 3)
#|         fin_declaration = texte.trouver(">", i + 2)
#|         si fin_declaration < 0:
#|             retourner Rien
#|         retourner _balise_suivante(texte, fin_declaration + 1)
#|     si i + 1 < n et texte[i + 1] == "?":
#|         fin_instruction = texte.trouver("?>", i + 2)
#|         si fin_instruction < 0:
#|             retourner Rien
#|         retourner _balise_suivante(texte, fin_instruction + 2)
#|     fin = _fin_balise(texte, i + 1)
#|     si fin < 0:
#|         lever ErreurValeur("balise XML non fermée")
#|     interieur = texte[i + 1:fin].supprimer_espaces()
#|     fermante = Faux
#|     si interieur.commencer_par("/"):
#|         fermante = Vrai
#|         interieur = interieur[1:].supprimer_espaces()
#|     auto_fermante = Faux
#|     si interieur.finir_par("/"):
#|         auto_fermante = Vrai
#|         interieur = interieur[:longueur(interieur) - 1].supprimer_espaces()
#|     separateur = longueur(interieur)
#|     pour j dans intervalle(longueur(interieur)):
#|         c = interieur[j]
#|         si c == " " ou c == "\t" ou c == "\n" ou c == "\r":
#|             si j < separateur:
#|                 separateur = j
#|     nom = interieur[:separateur]
#|     reste = ""
#|     si separateur < longueur(interieur):
#|         reste = interieur[separateur + 1:]
#|     retourner {
#|         "nom": nom,
#|         "attributs": _attributs(reste),
#|         "fermante": fermante,
#|         "auto_fermante": auto_fermante,
#|         "suivant": fin + 1
#|     }
#|
#|
#| def analyser_xml(texte):
#|     """Analyse une sortie XML de nmap et renvoie la liste des hôtes détectés."""
#|     si type(texte) != type(""):
#|         lever ErreurType("la sortie XML doit être une chaîne")
#|     hotes = []
#|     pile = []
#|     courant = Rien
#|     port_courant = Rien
#|     position = 0
#|     balise = _balise_suivante(texte, position)
#|     tantque balise != Rien:
#|         position = balise["suivant"]
#|         nom = balise["nom"]
#|         attributs = balise["attributs"]
#|         si non balise["fermante"]:
#|             si nom == "host":
#|                 courant = {"adresse": "", "nom": "", "etat": "inconnu", "ports": []}
#|                 port_courant = Rien
#|                 si non balise["auto_fermante"]:
#|                     pile.ajouter("host")
#|             sinonsi nom == "address":
#|                 si courant != Rien et attributs.obtenir("addrtype", "") == "ipv4":
#|                     si courant["adresse"] == "":
#|                         courant["adresse"] = attributs.obtenir("addr", "")
#|                 si non balise["auto_fermante"]:
#|                     pile.ajouter("address")
#|             sinonsi nom == "hostname":
#|                 si courant != Rien et courant["nom"] == "":
#|                     courant["nom"] = attributs.obtenir("name", "")
#|                 si non balise["auto_fermante"]:
#|                     pile.ajouter("hostname")
#|             sinonsi nom == "status":
#|                 si courant != Rien et non ("port" dans pile):
#|                     courant["etat"] = attributs.obtenir("state", "inconnu")
#|                 si non balise["auto_fermante"]:
#|                     pile.ajouter("status")
#|             sinonsi nom == "port":
#|                 si courant != Rien:
#|                     port_courant = {
#|                         "port": entier(attributs.obtenir("portid", "0")),
#|                         "protocole": attributs.obtenir("protocol", ""),
#|                         "etat": "inconnu",
#|                         "service": "",
#|                         "produit": "",
#|                         "version": ""
#|                     }
#|                 si non balise["auto_fermante"]:
#|                     pile.ajouter("port")
#|             sinonsi nom == "state":
#|                 si port_courant != Rien et "port" dans pile:
#|                     port_courant["etat"] = attributs.obtenir("state", "inconnu")
#|                 si non balise["auto_fermante"]:
#|                     pile.ajouter("state")
#|             sinonsi nom == "service":
#|                 si port_courant != Rien:
#|                     port_courant["service"] = attributs.obtenir("name", "")
#|                     port_courant["produit"] = attributs.obtenir("product", "")
#|                     port_courant["version"] = attributs.obtenir("version", "")
#|                 si non balise["auto_fermante"]:
#|                     pile.ajouter("service")
#|             sinon:
#|                 si non balise["auto_fermante"]:
#|                     pile.ajouter(nom)
#|         sinon:
#|             si nom == "port" et port_courant != Rien:
#|                 si courant != Rien:
#|                     courant["ports"].ajouter(port_courant)
#|                 port_courant = Rien
#|             sinonsi nom == "host" et courant != Rien:
#|                 hotes.ajouter(courant)
#|                 courant = Rien
#|                 port_courant = Rien
#|             si longueur(pile) > 0:
#|                 si pile[longueur(pile) - 1] == nom:
#|                     pile.extraire()
#|         balise = _balise_suivante(texte, position)
#|     retourner hotes
#|
#|
#| def _entier_ou_rien(texte):
#|     si texte == "":
#|         retourner Rien
#|     pour c dans texte:
#|         si non _est_chiffre(c):
#|             retourner Rien
#|     retourner entier(texte)
#|
#|
#| def analyser_grepable(texte):
#|     """Analyse une sortie grepable de nmap (« Host: ... Status: ... Ports: ... »)."""
#|     si type(texte) != type(""):
#|         lever ErreurType("la sortie grepable doit être une chaîne")
#|     hotes = []
#|     pour ligne dans texte.diviser("\n"):
#|         propre = ligne.supprimer_espaces()
#|         si non propre.commencer_par("Host:"):
#|             continuer
#|         reste = propre[5:].supprimer_espaces()
#|         espace = reste.trouver(" ")
#|         si espace < 0:
#|             adresse = reste
#|             reste = ""
#|         sinon:
#|             adresse = reste[:espace]
#|             reste = reste[espace + 1:].supprimer_espaces()
#|         nom = ""
#|         si reste.commencer_par("("):
#|             fin_nom = reste.trouver(")")
#|             si fin_nom > 0:
#|                 nom = reste[1:fin_nom]
#|                 reste = reste[fin_nom + 1:].supprimer_espaces()
#|         etat = "inconnu"
#|         marque_statut = reste.trouver("Status:")
#|         si marque_statut >= 0:
#|             apres = reste[marque_statut + 7:].supprimer_espaces()
#|             fin_etat = longueur(apres)
#|             pour j dans intervalle(longueur(apres)):
#|                 c = apres[j]
#|                 si c == " " ou c == "\t" ou c == "\n" ou c == "\r":
#|                     si j < fin_etat:
#|                         fin_etat = j
#|             etat = _minuscules(apres[:fin_etat])
#|         ports = []
#|         marque_ports = reste.trouver("Ports:")
#|         si marque_ports >= 0:
#|             apres = reste[marque_ports + 6:].supprimer_espaces()
#|             si apres != "":
#|                 pour morceau dans apres.diviser(","):
#|                     propre_morceau = morceau.supprimer_espaces()
#|                     champs = propre_morceau.diviser("/")
#|                     si longueur(champs) >= 3:
#|                         numero = _entier_ou_rien(champs[0])
#|                         si numero != Rien:
#|                             port = {
#|                                 "port": numero,
#|                                 "etat": _minuscules(champs[1]),
#|                                 "protocole": _minuscules(champs[2]),
#|                                 "service": "",
#|                                 "produit": "",
#|                                 "version": ""
#|                             }
#|                             si longueur(champs) > 4:
#|                                 port["service"] = champs[4]
#|                             si longueur(champs) > 6:
#|                                 port["version"] = champs[6]
#|                             ports.ajouter(port)
#|         hotes.ajouter({"adresse": adresse, "nom": nom, "etat": etat, "ports": ports})
#|     retourner hotes
#|
#|
#| def ports_ouverts(hote):
#|     """Renvoie la liste des ports à l'état ouvert d'un hôte."""
#|     si type(hote) != type({}):
#|         lever ErreurType("hote doit être un dictionnaire")
#|     resultat = []
#|     pour port dans hote.obtenir("ports", []):
#|         si _minuscules(chaine(port.obtenir("etat", ""))) == _ETAT_OUVERT:
#|             resultat.ajouter(port)
#|     retourner resultat
#|
#|
#| def resume_analyse(hotes):
#|     """Résumé : nombre d'hôtes, hôtes en ligne, ports ouverts et services."""
#|     si type(hotes) != type([]):
#|         lever ErreurType("hotes doit être une liste")
#|     en_ligne = 0
#|     total_ports = 0
#|     services = {}
#|     pour hote dans hotes:
#|         si _minuscules(chaine(hote.obtenir("etat", ""))) == "up":
#|             en_ligne += 1
#|         pour port dans ports_ouverts(hote):
#|             total_ports += 1
#|             service = chaine(port.obtenir("service", ""))
#|             si service == "":
#|                 service = "inconnu"
#|             services[service] = services.obtenir(service, 0) + 1
#|     retourner {"hotes": longueur(hotes), "en_ligne": en_ligne, "ports_ouverts": total_ports, "services": services}
#|
#|
#| def formater_rapport(hotes):
#|     """Met en forme un rapport lisible à partir d'une liste d'hôtes."""
#|     si type(hotes) != type([]):
#|         lever ErreurType("hotes doit être une liste")
#|     lignes = []
#|     pour hote dans hotes:
#|         titre = "Hôte " + chaine(hote.obtenir("adresse", "?"))
#|         nom = chaine(hote.obtenir("nom", ""))
#|         si nom != "":
#|             titre += " (" + nom + ")"
#|         titre += " — " + chaine(hote.obtenir("etat", "inconnu"))
#|         lignes.ajouter(titre)
#|         ports = hote.obtenir("ports", [])
#|         si longueur(ports) == 0:
#|             lignes.ajouter("  aucun port détecté")
#|         sinon:
#|             lignes.ajouter("  " + "PORT".aligner_gauche(10) + "ÉTAT".aligner_gauche(10) + "SERVICE".aligner_gauche(12) + "PRODUIT")
#|             pour port dans ports:
#|                 port_texte = chaine(port.obtenir("port", "")) + "/" + chaine(port.obtenir("protocole", ""))
#|                 produit = chaine(port.obtenir("produit", ""))
#|                 version = chaine(port.obtenir("version", ""))
#|                 si version != "":
#|                     si produit != "":
#|                         produit += " "
#|                     produit += version
#|                 lignes.ajouter("  " + port_texte.aligner_gauche(10) + chaine(port.obtenir("etat", "")).aligner_gauche(10) + chaine(port.obtenir("service", "")).aligner_gauche(12) + produit)
#|         lignes.ajouter("")
#|     si longueur(lignes) > 0 et lignes[longueur(lignes) - 1] == "":
#|         lignes.extraire()
#|     retourner "\n".joindre(lignes)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
