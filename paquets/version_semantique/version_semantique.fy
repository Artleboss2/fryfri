#@@FRYFRI:PAQUET version_semantique@@
# ==========================================================================
# FRYFRI — paquet « version_semantique »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/version_semantique/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer version_semantique » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_version_semantique():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "version_semantique")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "version_semantique.fy")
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

installer_version_semantique()
afficher("Paquet « version_semantique » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER version_semantique.fy@@
#| """Paquet version_semantique : versions majeures, mineures, corrections et plages.
#|
#| Utilisation :
#|     importer version_semantique
#|     afficher(version_semantique.comparer("1.2.3", "1.2.4"))
#| """
#|
#|
#| def _verifier_texte(valeur, nom):
#|     si type(valeur) != type(""):
#|         lever ErreurType(nom + " doit être une chaîne de caractères")
#|
#|
#| def _chiffres_valides(texte):
#|     si texte == "":
#|         retourner Faux
#|     pour c dans texte:
#|         si c < "0" ou c > "9":
#|             retourner Faux
#|     retourner Vrai
#|
#|
#| def _entier_version(texte, champ, origine):
#|     si non _chiffres_valides(texte):
#|         lever ErreurValeur(
#|             "version invalide : « " + origine + " » (" + champ
#|             + " doit être un nombre entier positif)"
#|         )
#|     si longueur(texte) > 1 et texte[0] == "0":
#|         lever ErreurValeur(
#|             "version invalide : « " + origine + " » (" + champ
#|             + " ne doit pas commencer par zéro)"
#|         )
#|     retourner entier(texte)
#|
#|
#| def _analyser_partiel(texte, origine, autoriser_manquant):
#|     """Analyse majeur[.mineur[.correction]][-pre][+meta]."""
#|     _verifier_texte(texte, "la version")
#|     reste = texte.supprimer_espaces()
#|     si reste == "":
#|         lever ErreurValeur("version invalide : texte vide")
#|     si reste[0] == "v" ou reste[0] == "V":
#|         reste = reste[1:]
#|     meta = ""
#|     preversion = ""
#|     si "+" dans reste:
#|         parties = reste.diviser("+")
#|         si longueur(parties) != 2 ou parties[1] == "":
#|             lever ErreurValeur("version invalide : « " + origine + " » (métadonnée après + incorrecte)")
#|         reste = parties[0]
#|         meta = parties[1]
#|     si "-" dans reste:
#|         parties = reste.diviser("-")
#|         si longueur(parties) != 2 ou parties[1] == "":
#|             lever ErreurValeur("version invalide : « " + origine + " » (préversion après - incorrecte)")
#|         reste = parties[0]
#|         preversion = parties[1]
#|     morceaux = reste.diviser(".")
#|     si longueur(morceaux) == 0 ou longueur(morceaux) > 3:
#|         lever ErreurValeur("version invalide : « " + origine + " » (format attendu majeur.mineur.correction)")
#|     majeur = _entier_version(morceaux[0], "le numéro majeur", origine)
#|     mineur = Rien
#|     correction = Rien
#|     si longueur(morceaux) >= 2:
#|         si morceaux[1] == "*" ou morceaux[1] == "x" ou morceaux[1] == "X":
#|             si non autoriser_manquant:
#|                 lever ErreurValeur("version invalide : « " + origine + " » (format attendu majeur.mineur.correction)")
#|             mineur = Rien
#|         sinon:
#|             mineur = _entier_version(morceaux[1], "le numéro mineur", origine)
#|     si longueur(morceaux) == 3:
#|         si morceaux[2] == "*" ou morceaux[2] == "x" ou morceaux[2] == "X":
#|             si non autoriser_manquant:
#|                 lever ErreurValeur("version invalide : « " + origine + " » (format attendu majeur.mineur.correction)")
#|             correction = Rien
#|         sinon:
#|             correction = _entier_version(morceaux[2], "le numéro de correction", origine)
#|     si non autoriser_manquant:
#|         si mineur == Rien ou correction == Rien:
#|             lever ErreurValeur("version invalide : « " + origine + " » (format attendu majeur.mineur.correction)")
#|     retourner {
#|         "majeur": majeur,
#|         "mineur": mineur,
#|         "correction": correction,
#|         "preversion": preversion,
#|         "meta": meta,
#|         "texte": origine,
#|     }
#|
#|
#| def analyser(version):
#|     """Analyse une version stricte majeur.mineur.correction[-pre][+meta]."""
#|     _verifier_texte(version, "la version")
#|     v = _analyser_partiel(version, version, Faux)
#|     si v["preversion"] != "":
#|         pour identifiant dans v["preversion"].diviser("."):
#|             si identifiant == "":
#|                 lever ErreurValeur("version invalide : « " + version + " » (identifiant de préversion vide)")
#|             pour c dans identifiant:
#|                 si non ((c >= "0" et c <= "9") ou (c >= "a" et c <= "z") ou (c >= "A" et c <= "Z") ou c == "-"):
#|                     lever ErreurValeur(
#|                         "version invalide : « " + version + " » (caractère interdit « " + c + " » dans la préversion)"
#|                     )
#|     retourner v
#|
#|
#| def _completer(v):
#|     mineur = v["mineur"]
#|     correction = v["correction"]
#|     si mineur == Rien:
#|         mineur = 0
#|     si correction == Rien:
#|         correction = 0
#|     retourner {
#|         "majeur": v["majeur"],
#|         "mineur": mineur,
#|         "correction": correction,
#|         "preversion": v["preversion"],
#|         "meta": v["meta"],
#|         "texte": v["texte"],
#|     }
#|
#|
#| def _comme_version(valeur):
#|     si type(valeur) == type(""):
#|         retourner _completer(_analyser_partiel(valeur, valeur, Vrai))
#|     si type(valeur) == type({}):
#|         pour cle dans ["majeur", "mineur", "correction"]:
#|             si non (cle dans valeur):
#|                 lever ErreurValeur("version analysée incomplète : clé « " + cle + " » manquante")
#|             si type(valeur[cle]) != type(0):
#|                 lever ErreurType("version analysée : « " + cle + " » doit être un entier")
#|             si valeur[cle] < 0:
#|                 lever ErreurValeur("version analysée : « " + cle + " » doit être positif ou nul")
#|         preversion = ""
#|         meta = ""
#|         si "preversion" dans valeur:
#|             preversion = valeur["preversion"]
#|         si "meta" dans valeur:
#|             meta = valeur["meta"]
#|         retourner {
#|             "majeur": valeur["majeur"],
#|             "mineur": valeur["mineur"],
#|             "correction": valeur["correction"],
#|             "preversion": preversion,
#|             "meta": meta,
#|             "texte": "version analysée",
#|         }
#|     lever ErreurType("une version doit être une chaîne ou un dictionnaire analysé")
#|
#|
#| def formater(version):
#|     """Formate un dictionnaire analysé en texte majeur.mineur.correction[-pre][+meta]."""
#|     v = _comme_version(version)
#|     texte = chaine(v["majeur"]) + "." + chaine(v["mineur"]) + "." + chaine(v["correction"])
#|     si v["preversion"] != "":
#|         texte += "-" + v["preversion"]
#|     si v["meta"] != "":
#|         texte += "+" + v["meta"]
#|     retourner texte
#|
#|
#| def _comparer_identifiants(a, b):
#|     if a == b:
#|         retourner 0
#|     if a == "" or b == "":
#|         retourner 1 si a == "" sinon -1
#|     na = _chiffres_valides(a)
#|     nb = _chiffres_valides(b)
#|     if na et nb:
#|         ia = entier(a)
#|         ib = entier(b)
#|         si ia < ib:
#|             retourner -1
#|         si ia > ib:
#|             retourner 1
#|         retourner 0
#|     if na:
#|         retourner -1
#|     if nb:
#|         retourner 1
#|     si a < b:
#|         retourner -1
#|     si a > b:
#|         retourner 1
#|     retourner 0
#|
#|
#| def _comparer_preversion(a, b):
#|     if a == b:
#|         retourner 0
#|     if a == "":
#|         retourner 1
#|     if b == "":
#|         retourner -1
#|     pa = a.diviser(".")
#|     pb = b.diviser(".")
#|     n = minimum(longueur(pa), longueur(pb))
#|     pour i dans intervalle(n):
#|         c = _comparer_identifiants(pa[i], pb[i])
#|         si c != 0:
#|             retourner c
#|     si longueur(pa) < longueur(pb):
#|         retourner -1
#|     si longueur(pa) > longueur(pb):
#|         retourner 1
#|     retourner 0
#|
#|
#| def _comparer_versions(va, vb):
#|     pour cle dans ["majeur", "mineur", "correction"]:
#|         si va[cle] < vb[cle]:
#|             retourner -1
#|         si va[cle] > vb[cle]:
#|             retourner 1
#|     retourner _comparer_preversion(va["preversion"], vb["preversion"])
#|
#|
#| def comparer(a, b):
#|     """Compare deux versions (chaînes ou dictionnaires analysés).
#|
#|     Renvoie -1 si a < b, 0 si a == b, 1 si a > b.
#|     La métadonnée après + n'intervient pas dans la comparaison.
#|     """
#|     retourner _comparer_versions(_comme_version(a), _comme_version(b))
#|
#|
#| def comparer_texte(a, b):
#|     """Compare deux versions données sous forme de chaînes."""
#|     _verifier_texte(a, "la première version")
#|     _verifier_texte(b, "la deuxième version")
#|     retourner comparer(analyser(a), analyser(b))
#|
#|
#| def est_stable(version):
#|     """Vrai si la version n'a pas de préversion (alpha, beta, rc...)."""
#|     v = _comme_version(version)
#|     retourner v["preversion"] == ""
#|
#|
#| def _version_numerique(majeur, mineur, correction):
#|     retourner {"majeur": majeur, "mineur": mineur, "correction": correction, "preversion": "", "meta": "", "texte": ""}
#|
#|
#| def _comparateur_simple(version, operateur, cible, plage):
#|     v = _comme_version(version)
#|     complet = _completer(cible)
#|     c = _comparer_versions(v, complet)
#|     si operateur == ">=":
#|         retourner c >= 0
#|     si operateur == "<=":
#|         retourner c <= 0
#|     si operateur == ">":
#|         retourner c > 0
#|     si operateur == "<":
#|         retourner c < 0
#|     si operateur == "=":
#|         si cible["mineur"] == Rien:
#|             plancher = _version_numerique(complet["majeur"], 0, 0)
#|             plafond = _version_numerique(complet["majeur"] + 1, 0, 0)
#|             retourner _comparer_versions(v, plancher) >= 0 et _comparer_versions(v, plafond) < 0
#|         si cible["correction"] == Rien:
#|             plancher = _version_numerique(complet["majeur"], complet["mineur"], 0)
#|             plafond = _version_numerique(complet["majeur"], complet["mineur"] + 1, 0)
#|             retourner _comparer_versions(v, plancher) >= 0 et _comparer_versions(v, plafond) < 0
#|         retourner _comparer_versions(v, complet) == 0
#|     si operateur == "!=":
#|         retourner non _comparateur_simple(version, "=", cible, plage)
#|     si operateur == "^":
#|         si cible["majeur"] > 0:
#|             plafond = _version_numerique(complet["majeur"] + 1, 0, 0)
#|         sinonsi cible["mineur"] == Rien:
#|             plafond = _version_numerique(1, 0, 0)
#|         sinonsi cible["mineur"] > 0:
#|             plafond = _version_numerique(0, complet["mineur"] + 1, 0)
#|         sinonsi cible["correction"] == Rien:
#|             plafond = _version_numerique(0, 1, 0)
#|         sinon:
#|             plafond = _version_numerique(0, 0, complet["correction"] + 1)
#|         plancher = _version_numerique(complet["majeur"], complet["mineur"], complet["correction"])
#|         retourner _comparer_versions(v, plancher) >= 0 et _comparer_versions(v, plafond) < 0
#|     si operateur == "~":
#|         si cible["mineur"] == Rien:
#|             plafond = _version_numerique(complet["majeur"] + 1, 0, 0)
#|         sinon:
#|             plafond = _version_numerique(complet["majeur"], complet["mineur"] + 1, 0)
#|         plancher = _version_numerique(complet["majeur"], complet["mineur"], complet["correction"])
#|         retourner _comparer_versions(v, plancher) >= 0 et _comparer_versions(v, plafond) < 0
#|     lever ErreurValeur("plage de versions invalide : opérateur inconnu « " + operateur + " » dans « " + plage + " »")
#|
#|
#| def _lire_comparateur(morceau, plage):
#|     texte = morceau.supprimer_espaces()
#|     si texte == "":
#|         lever ErreurValeur("plage de versions invalide : élément vide dans « " + plage + " »")
#|     si texte == "*" ou texte == "x" ou texte == "X":
#|         retourner ["*", texte]
#|     operateur = ""
#|     si texte.commencer_par(">=") ou texte.commencer_par("<=") ou texte.commencer_par("!="):
#|         operateur = texte[:2]
#|         texte = texte[2:].supprimer_espaces()
#|     sinonsi texte.commencer_par(">") ou texte.commencer_par("<") ou texte.commencer_par("=") ou texte.commencer_par("^") ou texte.commencer_par("~"):
#|         operateur = texte[:1]
#|         texte = texte[1:].supprimer_espaces()
#|     si texte == "":
#|         lever ErreurValeur("plage de versions invalide : version manquante dans « " + plage + " »")
#|     si texte == "*" ou texte == "x" ou texte == "X":
#|         si operateur == "" ou operateur == "=" ou operateur == ">=" ou operateur == "<=":
#|             retourner ["*", texte]
#|         si operateur == "!=":
#|             retourner ["impossible", texte]
#|         lever ErreurValeur("plage de versions invalide : « " + morceau + " » n'accepte pas de joker")
#|     si operateur == "":
#|         operateur = "="
#|     retourner [operateur, texte]
#|
#|
#| def _satisfait_simple(version, morceau, plage):
#|     paire = _lire_comparateur(morceau, plage)
#|     op = paire[0]
#|     si op == "*":
#|         retourner Vrai
#|     si op == "impossible":
#|         retourner Faux
#|     cible = _analyser_partiel(paire[1], paire[1], Vrai)
#|     retourner _comparateur_simple(version, op, cible, plage)
#|
#|
#| def satisfait(version, plage):
#|     """Vrai si la version satisfait la plage.
#|
#|     Une plage combine des comparateurs avec des virgules (ET) et « || » (OU).
#|     Opérateurs acceptés : =, !=, >, >=, <, <=, ^, ~ et les jokers *, x, X.
#|     Les versions partielles (1, 1.2) sont acceptées dans les plages.
#|     """
#|     _verifier_texte(plage, "la plage de versions")
#|     v = _comme_version(version)
#|     pour alternative dans plage.diviser("||"):
#|         morceaux = alternative.diviser(",")
#|         valide = Vrai
#|         pour morceau dans morceaux:
#|             si morceau.supprimer_espaces() == "":
#|                 si longueur(morceaux) == 1:
#|                     lever ErreurValeur("plage de versions invalide : texte vide")
#|                 lever ErreurValeur("plage de versions invalide : élément vide dans « " + plage + " »")
#|             si non _satisfait_simple(v, morceau, plage):
#|                 valide = Faux
#|                 sortir
#|         si valide:
#|             retourner Vrai
#|     retourner Faux
#|
#|
#| def augmenter(version, niveau="correction"):
#|     """Renvoie la version suivante au niveau demandé.
#|
#|     niveau vaut « majeur », « mineur » ou « correction » (alias anglais acceptés).
#|     La préversion et la métadonnée sont effacées.
#|     """
#|     _verifier_texte(niveau, "le niveau")
#|     n = niveau.supprimer_espaces().minuscule()
#|     si n == "major":
#|         n = "majeur"
#|     si n == "minor":
#|         n = "mineur"
#|     si n == "patch":
#|         n = "correction"
#|     v = _comme_version(version)
#|     si n == "majeur":
#|         retourner chaine(v["majeur"] + 1) + ".0.0"
#|     si n == "mineur":
#|         retourner chaine(v["majeur"]) + "." + chaine(v["mineur"] + 1) + ".0"
#|     si n == "correction":
#|         retourner chaine(v["majeur"]) + "." + chaine(v["mineur"]) + "." + chaine(v["correction"] + 1)
#|     lever ErreurValeur("niveau inconnu : « " + niveau + " » (attendu : majeur, mineur ou correction)")
#|
#|
#| def _fusion_tri(gauche, droite):
#|     resultat = []
#|     i = 0
#|     j = 0
#|     tantque i < longueur(gauche) et j < longueur(droite):
#|         si _comparer_versions(gauche[i][0], droite[j][0]) <= 0:
#|             resultat.ajouter(gauche[i])
#|             i += 1
#|         sinon:
#|             resultat.ajouter(droite[j])
#|             j += 1
#|     tantque i < longueur(gauche):
#|         resultat.ajouter(gauche[i])
#|         i += 1
#|     tantque j < longueur(droite):
#|         resultat.ajouter(droite[j])
#|         j += 1
#|     retourner resultat
#|
#|
#| def _tri_fusion(elements):
#|     si longueur(elements) <= 1:
#|         retourner elements
#|     milieu = longueur(elements) // 2
#|     gauche = _tri_fusion(elements[:milieu])
#|     droite = _tri_fusion(elements[milieu:])
#|     retourner _fusion_tri(gauche, droite)
#|
#|
#| def trier(versions):
#|     """Trie une liste de versions de la plus récente à la plus ancienne."""
#|     si type(versions) != type([]):
#|         lever ErreurType("trier attend une liste de versions")
#|     elements = []
#|     pour version dans versions:
#|         elements.ajouter([_comme_version(version), version])
#|     elements = _tri_fusion(elements)
#|     resultat = []
#|     pour element dans elements:
#|         resultat.ajouter(element[1])
#|     resultat.inverser()
#|     retourner resultat
#|
#|
#| def derniere(versions):
#|     """Renvoie la version la plus récente d'une liste non vide."""
#|     si type(versions) != type([]):
#|         lever ErreurType("derniere attend une liste de versions")
#|     si longueur(versions) == 0:
#|         lever ErreurValeur("liste de versions vide : impossible de trouver la dernière")
#|     triees = trier(versions)
#|     retourner triees[0]
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
