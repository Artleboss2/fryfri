#@@FRYFRI:PAQUET videos@@
# ==========================================================================
# FRYFRI — paquet « videos »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/videos/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer videos » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_videos():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "videos")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "videos.fy")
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

installer_videos()
afficher("Paquet « videos » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER videos.fy@@
#| """Paquet videos : outils d'analyse de vidéos et de manifestes M3U8.
#|
#| Inspiré de yt-dlp, entièrement écrit en Frython pur. Aucun téléchargement,
#| aucun appel réseau : le paquet analyse des adresses, des manifestes HLS et
#| prépare des noms de fichiers et des estimations de durée ou de taille.
#|
#| Utilisation :
#|     importer videos
#|     afficher(videos.identifiant("youtube.com/watch?v=dQw4w9WgXcQ"))
#| """
#|
#|
#| def _est_lettre(c):
#|     code = ordinal(c)
#|     retourner (code >= 65 et code <= 90) ou (code >= 97 et code <= 122)
#|
#|
#| def _est_chiffre(c):
#|     code = ordinal(c)
#|     retourner code >= 48 et code <= 57
#|
#|
#| def _id_valide(texte):
#|     si longueur(texte) != 11:
#|         retourner Faux
#|     pour c dans texte:
#|         si non (_est_lettre(c) ou _est_chiffre(c) ou c == "_" ou c == "-"):
#|             retourner Faux
#|     retourner Vrai
#|
#|
#| def _couper_a(texte, debut, arrets):
#|     i = debut
#|     tantque i < longueur(texte) et non (texte[i] dans arrets):
#|         i += 1
#|     retourner texte[debut:i]
#|
#|
#| def _parametre_query(texte, nom):
#|     indice = texte.trouver("?")
#|     si indice < 0:
#|         retourner Rien
#|     requete = texte[indice + 1:]
#|     dièse = requete.trouver("#")
#|     si dièse >= 0:
#|         requete = requete[:dièse]
#|     pour morceau dans requete.diviser("&"):
#|         si morceau.commencer_par(nom + "="):
#|             retourner morceau[longueur(nom) + 1:]
#|     retourner Rien
#|
#|
#| def identifiant(url):
#|     """Extrait l'identifiant d'une vidéo YouTube (11 caractères), ou Rien."""
#|     si type(url) != type(""):
#|         url = chaine(url)
#|     texte = url.supprimer_espaces()
#|     si texte == "":
#|         retourner Rien
#|     si _id_valide(texte):
#|         retourner texte
#|     bas = texte.minuscule()
#|     position = bas.trouver("youtu.be/")
#|     si position >= 0:
#|         debut = position + longueur("youtu.be/")
#|         morceau = _couper_a(texte, debut, "/?#& \t\r\n")
#|         si _id_valide(morceau):
#|             retourner morceau
#|         retourner Rien
#|     position = bas.trouver("youtube.com/")
#|     si position < 0:
#|         position = bas.trouver("youtube-nocookie.com/")
#|     si position < 0:
#|         retourner Rien
#|     barre = texte.trouver("/", position)
#|     si barre < 0:
#|         retourner Rien
#|     chemin = texte[barre + 1:]
#|     premier = _couper_a(chemin, 0, "/?#").minuscule()
#|     reste = chemin[longueur(premier):]
#|     si premier == "watch":
#|         valeur = _parametre_query(chemin, "v")
#|         si valeur != Rien et _id_valide(valeur):
#|             retourner valeur
#|     si premier == "shorts" ou premier == "embed" ou premier == "live" ou premier == "v":
#|         debut = 0
#|         tantque debut < longueur(reste) et reste[debut] == "/":
#|             debut += 1
#|         morceau = _couper_a(reste, debut, "/?#& \t\r\n")
#|         si _id_valide(morceau):
#|             retourner morceau
#|     valeur = _parametre_query(chemin, "v")
#|     si valeur != Rien et _id_valide(valeur):
#|         retourner valeur
#|     retourner Rien
#|
#|
#| def adresse_courte(code):
#|     """Construit l'adresse courte youtu.be d'une vidéo valide."""
#|     si non _id_valide(code):
#|         lever ErreurValeur("identifiant de vidéo invalide : « " + chaine(code) + " »")
#|     retourner "youtu.be/" + code
#|
#|
#| def adresse_watch(code):
#|     """Construit l'adresse de lecture YouTube d'une vidéo valide."""
#|     si non _id_valide(code):
#|         lever ErreurValeur("identifiant de vidéo invalide : « " + chaine(code) + " »")
#|     retourner "www.youtube.com/watch?v=" + code
#|
#|
#| def adresse_integree(code):
#|     """Construit l'adresse d'intégration (embed) d'une vidéo valide."""
#|     si non _id_valide(code):
#|         lever ErreurValeur("identifiant de vidéo invalide : « " + chaine(code) + " »")
#|     retourner "www.youtube.com/embed/" + code
#|
#|
#| def analyser_adresse(url):
#|     """Analyse une adresse ou un identifiant de vidéo et renvoie ses informations."""
#|     texte = chaine(url).supprimer_espaces()
#|     bas = texte.minuscule()
#|     code = identifiant(texte)
#|     plateforme = "inconnue"
#|     genre = "inconnue"
#|     si bas.trouver("youtu.be/") >= 0:
#|         plateforme = "youtube"
#|         si code != Rien:
#|             genre = "courte"
#|     sinonsi bas.trouver("youtube.com/") >= 0 ou bas.trouver("youtube-nocookie.com/") >= 0:
#|         plateforme = "youtube"
#|         position = bas.trouver("youtube.com/")
#|         si position < 0:
#|             position = bas.trouver("youtube-nocookie.com/")
#|         barre = texte.trouver("/", position)
#|         si barre >= 0 and code != Rien:
#|             premier = _couper_a(texte, barre + 1, "/?#").minuscule()
#|             si premier == "shorts":
#|                 genre = "shorts"
#|             sinonsi premier == "embed":
#|                 genre = "integree"
#|             sinonsi premier == "live":
#|                 genre = "direct"
#|             sinon:
#|                 genre = "video"
#|     sinonsi code != Rien:
#|         plateforme = "identifiant"
#|         genre = "identifiant"
#|     retourner {
#|         "identifiant": code,
#|         "plateforme": plateforme,
#|         "type": genre,
#|         "adresse_courte": adresse_courte(code) si code != Rien sinon "",
#|         "adresse_watch": adresse_watch(code) si code != Rien sinon "",
#|         "adresse_integree": adresse_integree(code) si code != Rien sinon ""
#|     }
#|
#|
#| def analyser_attributs(texte):
#|     """Analyse une liste d'attributs HLS « CLE=VALEUR,CLE2=VALEUR2 »."""
#|     resultat = {}
#|     morceaux = []
#|     courant = ""
#|     quote = Rien
#|     i = 0
#|     tantque i < longueur(texte):
#|         c = texte[i]
#|         si quote != Rien:
#|             courant += c
#|             si c == quote:
#|                 quote = Rien
#|         sinon:
#|             si c == '"' ou c == "'":
#|                 quote = c
#|                 courant += c
#|             sinonsi c == ",":
#|                 morceaux.ajouter(courant)
#|                 courant = ""
#|             sinon:
#|                 courant += c
#|         i += 1
#|     si courant.supprimer_espaces() != "":
#|         morceaux.ajouter(courant)
#|     pour morceau dans morceaux:
#|         propre = morceau.supprimer_espaces()
#|         si propre == "":
#|             continuer
#|         egal = propre.trouver("=")
#|         si egal < 0:
#|             continuer
#|         cle = propre[:egal].supprimer_espaces().minuscule()
#|         valeur = propre[egal + 1:].supprimer_espaces()
#|         si longueur(valeur) >= 2 et ((valeur[0] == '"' et valeur[-1] == '"') ou (valeur[0] == "'" et valeur[-1] == "'")):
#|             valeur = valeur[1:longueur(valeur) - 1]
#|         resultat[cle] = valeur
#|     retourner resultat
#|
#|
#| def _decimal_ou(texte, defaut):
#|     essayer:
#|         retourner decimal(texte)
#|     sauf ErreurValeur:
#|         retourner defaut
#|
#|
#| def _entier_ou(texte, defaut):
#|     essayer:
#|         retourner entier(texte)
#|     sauf ErreurValeur:
#|         retourner defaut
#|
#|
#| def _format_depuis_attributs(attributs):
#|     debit = _entier_ou(attributs.obtenir("bandwidth", "0"), 0)
#|     resolution = attributs.obtenir("resolution", "")
#|     largeur = 0
#|     hauteur = 0
#|     si resolution != "":
#|         morceaux = resolution.minuscule().diviser("x")
#|         si longueur(morceaux) == 2:
#|             largeur = _entier_ou(morceaux[0], 0)
#|             hauteur = _entier_ou(morceaux[1], 0)
#|     codecs = attributs.obtenir("codecs", "")
#|     images = attributs.obtenir("frame-rate", attributs.obtenir("frame_rate", ""))
#|     ips = 0.0
#|     si images != "":
#|         ips = _decimal_ou(images, 0.0)
#|     retourner {
#|         "debit": debit,
#|         "resolution": resolution,
#|         "largeur": largeur,
#|         "hauteur": hauteur,
#|         "codecs": codecs,
#|         "images_par_seconde": ips
#|     }
#|
#|
#| def analyser_manifeste_m3u8(texte):
#|     """Analyse un manifeste HLS M3U8 : variantes de qualité et segments."""
#|     entrees = []
#|     duree = Rien
#|     titre = ""
#|     bande = Rien
#|     lignes = chaine(texte).remplacer("\r", "").diviser("\n")
#|     pour brute dans lignes:
#|         ligne = brute.supprimer_espaces()
#|         si ligne == "":
#|             continuer
#|         si ligne.commencer_par("#EXTINF:"):
#|             reste = ligne[8:]
#|             virgule = reste.trouver(",")
#|             si virgule >= 0:
#|                 duree = _decimal_ou(reste[:virgule], 0.0)
#|                 titre = reste[virgule + 1:].supprimer_espaces()
#|             sinon:
#|                 duree = _decimal_ou(reste, 0.0)
#|                 titre = ""
#|             continuer
#|         si ligne.commencer_par("#EXT-X-STREAM-INF:"):
#|             attributs = analyser_attributs(ligne[18:])
#|             bande = _format_depuis_attributs(attributs)
#|             continuer
#|         si ligne.commencer_par("#"):
#|             continuer
#|         si bande != Rien:
#|             entree = {"type": "variante", "source": ligne, "duree": 0.0, "titre": ""}
#|             pour cle dans bande.cles():
#|                 entree[cle] = bande[cle]
#|             entrees.ajouter(entree)
#|             bande = Rien
#|         sinon:
#|             entree = {"type": "segment", "source": ligne, "duree": 0.0, "titre": ""}
#|             si duree != Rien:
#|                 entree["duree"] = duree
#|             entree["titre"] = titre
#|             entrees.ajouter(entree)
#|             duree = Rien
#|             titre = ""
#|     retourner entrees
#|
#|
#| def duree_totale(entrees):
#|     """Additionne la durée des segments d'un manifeste."""
#|     total = 0.0
#|     pour entree dans entrees:
#|         si entree.obtenir("type", "") == "segment":
#|             total += entree.obtenir("duree", 0.0)
#|     retourner arrondir(total, 3)
#|
#|
#| def nombre_segments(entrees):
#|     """Compte les segments d'un manifeste analysé."""
#|     total = 0
#|     pour entree dans entrees:
#|         si entree.obtenir("type", "") == "segment":
#|             total += 1
#|     retourner total
#|
#|
#| def _meilleur_format(a, b):
#|     hauteur_a = a.obtenir("hauteur", 0)
#|     hauteur_b = b.obtenir("hauteur", 0)
#|     si hauteur_a != hauteur_b:
#|         retourner hauteur_a > hauteur_b
#|     retourner a.obtenir("debit", 0) > b.obtenir("debit", 0)
#|
#|
#| def formats_manifeste(entrees):
#|     """Renvoie les variantes de qualité triées de la meilleure à la moins bonne."""
#|     formats = []
#|     pour entree dans entrees:
#|         si entree.obtenir("type", "") == "variante":
#|             formats.ajouter(entree)
#|     pour i dans intervalle(longueur(formats)):
#|         meilleur = i
#|         pour j dans intervalle(i + 1, longueur(formats)):
#|             si _meilleur_format(formats[j], formats[meilleur]):
#|                 meilleur = j
#|         si meilleur != i:
#|             tempo = formats[i]
#|             formats[i] = formats[meilleur]
#|             formats[meilleur] = tempo
#|     retourner formats
#|
#|
#| def choisir_format(formats, hauteur_max=Rien):
#|     """Choisit la meilleure variante, éventuellement limitée à une hauteur maximale."""
#|     choix = Rien
#|     pour format dans formats:
#|         si format.obtenir("type", "variante") == "segment":
#|             continuer
#|         hauteur = format.obtenir("hauteur", 0)
#|         si hauteur_max != Rien et hauteur > hauteur_max:
#|             continuer
#|         si choix == Rien ou _meilleur_format(format, choix):
#|             choix = format
#|     retourner choix
#|
#|
#| def resume_manifeste(entrees):
#|     """Résume un manifeste : segments, variantes, durée et meilleur format."""
#|     variantes = formats_manifeste(entrees)
#|     retourner {
#|         "segments": nombre_segments(entrees),
#|         "variantes": longueur(variantes),
#|         "duree_totale": duree_totale(entrees),
#|         "meilleur_format": choisir_format(variantes)
#|     }
#|
#|
#| def formater_duree(secondes):
#|     """Formate une durée en secondes : « 12 s », « 2 min 05 s », « 1 h 02 min 03 s »."""
#|     si secondes < 0:
#|         secondes = 0
#|     total = entier(secondes)
#|     heures = total // 3600
#|     minutes = (total % 3600) // 60
#|     sec = total % 60
#|     si heures > 0:
#|         retourner chaine(heures) + " h " + chaine(minutes).remplir_zeros(2) + " min " + chaine(sec).remplir_zeros(2) + " s"
#|     si minutes > 0:
#|         retourner chaine(minutes) + " min " + chaine(sec).remplir_zeros(2) + " s"
#|     retourner chaine(sec) + " s"
#|
#|
#| def formater_taille(octets):
#|     """Formate une taille en octets avec unités françaises (o, Ko, Mo, Go, To)."""
#|     si octets < 0:
#|         lever ErreurValeur("la taille ne peut pas être négative")
#|     unites = ["o", "Ko", "Mo", "Go", "To"]
#|     valeur = octets * 1.0
#|     indice = 0
#|     tantque valeur >= 1024.0 et indice < longueur(unites) - 1:
#|         valeur = valeur / 1024.0
#|         indice += 1
#|     si indice == 0:
#|         retourner chaine(entier(octets)) + " o"
#|     retourner chaine(arrondir(valeur, 1)).remplacer(".", ",") + " " + unites[indice]
#|
#|
#| def nom_fichier_sur(titre, extension="mp4", longueur_max=80):
#|     """Transforme un titre de vidéo en nom de fichier sûr pour tous les systèmes."""
#|     si longueur_max <= 0:
#|         lever ErreurValeur("la longueur maximale doit être strictement positive")
#|     interdits = "\\/:*?\"<>|"
#|     morceaux = []
#|     pour c dans chaine(titre):
#|         si c dans interdits:
#|             morceaux.ajouter("_")
#|         sinonsi ordinal(c) >= 32:
#|             morceaux.ajouter(c)
#|     brut = "".joindre(morceaux)
#|     propre = []
#|     espace_precedent = Faux
#|     pour c dans brut:
#|         si c == " " ou c == "\t":
#|             si non espace_precedent:
#|                 propre.ajouter(" ")
#|             espace_precedent = Vrai
#|         sinon:
#|             propre.ajouter(c)
#|             espace_precedent = Faux
#|     nom = "".joindre(propre).supprimer_espaces()
#|     tantque nom != "" et (nom[-1] == "." ou nom[-1] == " "):
#|         nom = nom[:longueur(nom) - 1]
#|     si nom == "":
#|         nom = "video"
#|     si longueur(nom) > longueur_max:
#|         nom = nom[:longueur_max]
#|         tantque nom != "" et (nom[-1] == "." ou nom[-1] == " "):
#|             nom = nom[:longueur(nom) - 1]
#|     si nom == "":
#|         nom = "video"
#|     ext = chaine(extension).supprimer_espaces()
#|     si ext != "":
#|         si non ext.commencer_par("."):
#|             ext = "." + ext
#|         si non nom.minuscule().finir_par(ext.minuscule()):
#|             nom = nom + ext
#|     retourner nom
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
