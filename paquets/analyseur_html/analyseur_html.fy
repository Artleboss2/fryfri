#@@FRYFRI:PAQUET analyseur_html@@
# ==========================================================================
# FRYFRI — paquet « analyseur_html »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/analyseur_html/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer analyseur_html » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_analyseur_html():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "analyseur_html")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "analyseur_html.fy")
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

installer_analyseur_html()
afficher("Paquet « analyseur_html » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER analyseur_html.fy@@
#| """Paquet analyseur_html : lire et fabriquer du HTML simple en Frython pur.
#|
#| Inspiré de BeautifulSoup, sans dépendance externe. Le paquet analyse des
#| fragments ou documents HTML : balises, attributs, liens, images, texte brut,
#| entités et titre. Il ne fait aucun accès réseau ni disque.
#|
#| Utilisation :
#|     importer analyseur_html
#|     afficher(analyseur_html.texte_brut("<p>Bonjour <strong>Frython</strong></p>"))
#| """
#|
#| _ENTITES = {
#|     "amp": "&",
#|     "lt": "<",
#|     "gt": ">",
#|     "quot": '"',
#|     "apos": "'",
#|     "nbsp": caractere(160)
#| }
#|
#| _BALISES_VIDES = ["area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr"]
#| _BALISES_BLOC = ["address", "article", "aside", "blockquote", "br", "dd", "div", "dl", "dt", "fieldset", "figcaption", "figure", "footer", "form", "h1", "h2", "h3", "h4", "h5", "h6", "header", "hr", "li", "main", "nav", "ol", "p", "pre", "section", "table", "tbody", "td", "tfoot", "th", "thead", "tr", "ul"]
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
#| def decoder_entites(texte):
#|     """Remplace les entités HTML nommées et numériques (&amp;, &#233;, &#x41;...)."""
#|     source = chaine(texte)
#|     resultat = []
#|     i = 0
#|     n = longueur(source)
#|     tantque i < n:
#|         c = source[i]
#|         si c == "&":
#|             fin = source.trouver(";", i + 1)
#|             si fin > i et fin - i <= 12:
#|                 code = source[i + 1:fin]
#|                 remplacement = Rien
#|                 si code.commencer_par("#x") ou code.commencer_par("#X"):
#|                     chiffres = code[2:]
#|                     valide = longueur(chiffres) > 0
#|                     valeur = 0
#|                     pour ch dans chiffres:
#|                         v = _valeur_hex(ch)
#|                         si v < 0:
#|                             valide = Faux
#|                         sinon:
#|                             valeur = valeur * 16 + v
#|                     si valide and valeur > 0:
#|                         remplacement = caractere(valeur)
#|                 sinonsi code.commencer_par("#"):
#|                     chiffres = code[1:]
#|                     valide = longueur(chiffres) > 0
#|                     valeur = 0
#|                     pour ch dans chiffres:
#|                         code_ch = ordinal(ch)
#|                         si code_ch >= 48 et code_ch <= 57:
#|                             valeur = valeur * 10 + (code_ch - 48)
#|                         sinon:
#|                             valide = Faux
#|                     si valide and valeur > 0:
#|                         remplacement = caractere(valeur)
#|                 sinonsi code dans _ENTITES:
#|                     remplacement = _ENTITES[code]
#|                 si remplacement != Rien:
#|                     resultat.ajouter(remplacement)
#|                     i = fin + 1
#|                     continuer
#|             resultat.ajouter("&")
#|         sinon:
#|             resultat.ajouter(c)
#|         i += 1
#|     retourner "".joindre(resultat)
#|
#|
#| def echapper(texte):
#|     """Échappe les caractères spéciaux HTML d'un texte."""
#|     t = chaine(texte)
#|     t = t.remplacer("&", "&amp;")
#|     t = t.remplacer("<", "&lt;")
#|     t = t.remplacer(">", "&gt;")
#|     t = t.remplacer('"', "&quot;")
#|     t = t.remplacer("'", "&#39;")
#|     retourner t
#|
#|
#| def _trouver_insensible(texte, motif, depart=0):
#|     bas_texte = texte.minuscule()
#|     bas_motif = motif.minuscule()
#|     taille = longueur(bas_motif)
#|     si taille == 0:
#|         retourner depart si depart <= longueur(texte) sinon -1
#|     i = depart
#|     tantque i + taille <= longueur(texte):
#|         si bas_texte[i:i + taille] == bas_motif:
#|             retourner i
#|         i += 1
#|     retourner -1
#|
#|
#| def _fin_balise(html, debut):
#|     i = debut + 1
#|     quote = Rien
#|     tantque i < longueur(html):
#|         c = html[i]
#|         si quote != Rien:
#|             si c == quote:
#|                 quote = Rien
#|         sinon:
#|             si c == '"' ou c == "'":
#|                 quote = c
#|             sinonsi c == ">":
#|                 retourner i
#|         i += 1
#|     retourner longueur(html) - 1
#|
#|
#| def _contenu_balise(html, debut, fin):
#|     si fin > debut:
#|         retourner html[debut + 1:fin]
#|     retourner ""
#|
#|
#| def _nom_balise(contenu):
#|     i = 0
#|     n = longueur(contenu)
#|     tantque i < n et contenu[i] dans " \t\r\n/":
#|         i += 1
#|     debut = i
#|     tantque i < n et non (contenu[i] dans " \t\r\n/>"):
#|         i += 1
#|     retourner contenu[debut:i].minuscule()
#|
#|
#| def _est_fermante(contenu):
#|     i = 0
#|     tantque i < longueur(contenu) et contenu[i] dans " \t\r\n":
#|         i += 1
#|     retourner i < longueur(contenu) et contenu[i] == "/"
#|
#|
#| def _texte_attributs(contenu):
#|     i = 0
#|     n = longueur(contenu)
#|     tantque i < n et contenu[i] dans " \t\r\n/":
#|         i += 1
#|     tantque i < n et non (contenu[i] dans " \t\r\n/>"):
#|         i += 1
#|     reste = contenu[i:].supprimer_espaces()
#|     si reste.finir_par("/"):
#|         reste = reste[:longueur(reste) - 1].supprimer_espaces_droite()
#|     retourner reste
#|
#|
#| def extraire_attributs(balise):
#|     """Extrait les attributs d'une balise HTML ou d'une chaîne d'attributs."""
#|     source = chaine(balise).supprimer_espaces()
#|     si source.commencer_par("<"):
#|         fin = _fin_balise(source, 0)
#|         texte = _texte_attributs(_contenu_balise(source, 0, fin))
#|     sinon:
#|         texte = source
#|     resultat = {}
#|     i = 0
#|     n = longueur(texte)
#|     tantque i < n:
#|         tantque i < n et texte[i] dans " \t\r\n":
#|             i += 1
#|         si i >= n:
#|             casser
#|         si texte[i] == "/" ou texte[i] == ">":
#|             i += 1
#|             continuer
#|         debut_nom = i
#|         tantque i < n et non (texte[i] dans " \t\r\n=/>"):
#|             i += 1
#|         nom = texte[debut_nom:i].minuscule()
#|         si nom == "":
#|             i += 1
#|             continuer
#|         tantque i < n et texte[i] dans " \t\r\n":
#|             i += 1
#|         valeur = ""
#|         si i < n et texte[i] == "=":
#|             i += 1
#|             tantque i < n et texte[i] dans " \t\r\n":
#|                 i += 1
#|             si i < n et (texte[i] == '"' ou texte[i] == "'"):
#|                 quote = texte[i]
#|                 i += 1
#|                 debut = i
#|                 tantque i < n et texte[i] != quote:
#|                     i += 1
#|                 valeur = texte[debut:i]
#|                 si i < n:
#|                     i += 1
#|             sinon:
#|                 debut = i
#|                 tantque i < n et non (texte[i] dans " \t\r\n>"):
#|                     i += 1
#|                 valeur = texte[debut:i]
#|         resultat[nom] = decoder_entites(valeur)
#|     retourner resultat
#|
#|
#| def _est_auto_fermante(contenu, nom):
#|     propre = contenu.supprimer_espaces()
#|     si propre.finir_par("/"):
#|         retourner Vrai
#|     retourner nom dans _BALISES_VIDES
#|
#|
#| def extraire_balises(html, nom=Rien, avec_contenu=Faux):
#|     """Renvoie la liste des balises ouvrantes (nom, attributs, contenu, position)."""
#|     source = chaine(html)
#|     filtre = Rien
#|     si nom != Rien:
#|         filtre = chaine(nom).minuscule()
#|     balises = []
#|     i = 0
#|     n = longueur(source)
#|     tantque i < n:
#|         debut = source.trouver("<", i)
#|         si debut < 0:
#|             casser
#|         si source[debut:debut + 4] == "<!--":
#|             fin_commentaire = source.trouver("-->", debut + 4)
#|             si fin_commentaire < 0:
#|                 casser
#|             i = fin_commentaire + 3
#|             continuer
#|         fin = _fin_balise(source, debut)
#|         contenu = _contenu_balise(source, debut, fin)
#|         i = fin + 1
#|         si contenu == "":
#|             continuer
#|         si _est_fermante(contenu):
#|             continuer
#|         si contenu[0] == "!" ou contenu[0] == "?":
#|             continuer
#|         nom_balise = _nom_balise(contenu)
#|         si nom_balise == "":
#|             continuer
#|         si filtre != Rien et nom_balise != filtre:
#|             continuer
#|         attributs = extraire_attributs(_texte_attributs(contenu))
#|         auto = _est_auto_fermante(contenu, nom_balise)
#|         interieur = ""
#|         si avec_contenu et non auto:
#|             fermeture = "</" + nom_balise
#|             indice_fermeture = _trouver_insensible(source, fermeture, i)
#|             si indice_fermeture >= 0:
#|                 interieur = source[i:indice_fermeture]
#|         balises.ajouter({
#|             "nom": nom_balise,
#|             "attributs": attributs,
#|             "contenu": interieur,
#|             "auto_fermante": auto,
#|             "position": debut
#|         })
#|     retourner balises
#|
#|
#| def retirer_commentaires(html):
#|     """Retire les commentaires HTML d'un texte."""
#|     source = chaine(html)
#|     resultat = source
#|     tantque Vrai:
#|         debut = resultat.trouver("<!--")
#|         si debut < 0:
#|             casser
#|         fin = resultat.trouver("-->", debut + 4)
#|         si fin < 0:
#|             resultat = resultat[:debut]
#|             casser
#|         resultat = resultat[:debut] + resultat[fin + 3:]
#|     retourner resultat
#|
#|
#| def _retirer_bloc(html, nom):
#|     resultat = html
#|     tantque Vrai:
#|         debut = _trouver_insensible(resultat, "<" + nom, 0)
#|         trouve = Faux
#|         tantque debut >= 0:
#|             apres = debut + 1 + longueur(nom)
#|             si apres < longueur(resultat) et resultat[apres] dans " \t\r\n>/":
#|                 trouve = Vrai
#|                 casser
#|             debut = _trouver_insensible(resultat, "<" + nom, debut + 1)
#|         si non trouve:
#|             casser
#|         fin_ouvrante = resultat.trouver(">", debut)
#|         si fin_ouvrante < 0:
#|             retourner resultat[:debut]
#|         indice_fermeture = _trouver_insensible(resultat, "</" + nom, fin_ouvrante + 1)
#|         si indice_fermeture < 0:
#|             retourner resultat[:debut]
#|         fin_fermante = resultat.trouver(">", indice_fermeture)
#|         si fin_fermante < 0:
#|             retourner resultat[:debut]
#|         resultat = resultat[:debut] + " " + resultat[fin_fermante + 1:]
#|     retourner resultat
#|
#|
#| def texte_brut(html, normaliser_espaces=Vrai):
#|     """Renvoie le texte visible d'un fragment HTML, sans balises ni script/style."""
#|     source = chaine(html)
#|     source = retirer_commentaires(source)
#|     source = _retirer_bloc(source, "script")
#|     source = _retirer_bloc(source, "style")
#|     morceaux = []
#|     i = 0
#|     n = longueur(source)
#|     tantque i < n:
#|         c = source[i]
#|         si c == "<":
#|             fin = _fin_balise(source, i)
#|             contenu = _contenu_balise(source, i, fin)
#|             nom_balise = _nom_balise(contenu)
#|             si nom_balise dans _BALISES_BLOC:
#|                 morceaux.ajouter(" ")
#|             i = fin + 1
#|         sinon:
#|             morceaux.ajouter(c)
#|             i += 1
#|     resultat = decoder_entites("".joindre(morceaux))
#|     si normaliser_espaces:
#|         mots = []
#|         pour mot dans resultat.diviser():
#|             si mot != "":
#|                 mots.ajouter(mot)
#|         retourner " ".joindre(mots)
#|     retourner resultat
#|
#|
#| def extraire_texte(html, normaliser_espaces=Vrai):
#|     """Alias de texte_brut."""
#|     retourner texte_brut(html, normaliser_espaces)
#|
#|
#| def extraire_titre(html):
#|     """Renvoie le texte de la première balise title, ou une chaîne vide."""
#|     balises = extraire_balises(html, "title", Vrai)
#|     si longueur(balises) == 0:
#|         retourner ""
#|     retourner texte_brut(balises[0]["contenu"], Vrai)
#|
#|
#| def extraire_liens(html):
#|     """Renvoie la liste des liens : href, texte et titre."""
#|     liens = []
#|     pour balise dans extraire_balises(html, "a", Vrai):
#|         attributs = balise["attributs"]
#|         si "href" dans attributs:
#|             liens.ajouter({
#|                 "href": attributs["href"],
#|                 "texte": texte_brut(balise["contenu"], Vrai),
#|                 "titre": attributs.obtenir("title", "")
#|             })
#|     retourner liens
#|
#|
#| def extraire_images(html):
#|     """Renvoie la liste des images : source, alt, titre, largeur et hauteur."""
#|     images = []
#|     pour balise dans extraire_balises(html, "img"):
#|         attributs = balise["attributs"]
#|         images.ajouter({
#|             "source": attributs.obtenir("src", ""),
#|             "alt": attributs.obtenir("alt", ""),
#|             "titre": attributs.obtenir("title", ""),
#|             "largeur": attributs.obtenir("width", ""),
#|             "hauteur": attributs.obtenir("height", "")
#|         })
#|     retourner images
#|
#|
#| def extraire_tableau(html):
#|     """Extrait le premier tableau HTML sous forme de lignes de cellules texte."""
#|     lignes = []
#|     for rangee dans extraire_balises(html, "tr", Vrai):
#|         cellules = []
#|         contenu = rangee["contenu"]
#|         pour balise dans extraire_balises(contenu, Rien, Vrai):
#|             si balise["nom"] == "td" ou balise["nom"] == "th":
#|                 cellules.ajouter(texte_brut(balise["contenu"], Vrai))
#|         si longueur(cellules) > 0:
#|             lignes.ajouter(cellules)
#|     retourner lignes
#|
#|
#| def composer_balise(nom, contenu="", attributs=Rien, auto_fermante=Faux):
#|     """Fabrique une balise HTML avec ses attributs échappés."""
#|     si chaine(nom).supprimer_espaces() == "":
#|         lever ErreurValeur("le nom de la balise ne peut pas être vide")
#|     texte = "<" + chaine(nom)
#|     si attributs != Rien:
#|         si type(attributs) != type({}):
#|             lever ErreurType("attributs attend un dictionnaire")
#|         pour cle dans attributs.cles():
#|             valeur = attributs[cle]
#|             si type(valeur) == type(Vrai):
#|                 si valeur:
#|                     texte = texte + " " + chaine(cle)
#|             sinonsi valeur != Rien:
#|                 texte = texte + " " + chaine(cle) + '="' + echapper(chaine(valeur)) + '"'
#|     si auto_fermante:
#|         retourner texte + " />"
#|     retourner texte + ">" + chaine(contenu) + "</" + chaine(nom) + ">"
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
