#@@FRYFRI:PAQUET xml_simple@@
# ==========================================================================
# FRYFRI — paquet « xml_simple »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/xml_simple/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer xml_simple » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_xml_simple():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "xml_simple")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "xml_simple.fy")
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

installer_xml_simple()
afficher("Paquet « xml_simple » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER xml_simple.fy@@
#| """Paquet xml_simple : arbre XML, recherche et sérialisation en texte.
#|
#| Inspiré de xml.etree.ElementTree. Le parseur refuse les déclarations DOCTYPE
#| et les entités personnalisées pour éviter les expansions abusives, et ne lit
#| rien sur le disque : tout se passe en mémoire.
#|
#| Utilisation :
#|     importer xml_simple
#|     racine = xml_simple.analyser("<livre id='1'><titre>Frython</titre></livre>")
#|     afficher(racine.trouver("titre").texte)
#| """
#|
#| _ENTITES = {"amp": "&", "lt": "<", "gt": ">", "quot": '"', "apos": "'"}
#|
#|
#| def decoder_entites(texte):
#|     """Remplace les entités XML prédéfinies et numériques."""
#|     resultat = []
#|     i = 0
#|     n = longueur(texte)
#|     tantque i < n:
#|         c = texte[i]
#|         si c == "&":
#|             fin = texte.trouver(";", i + 1)
#|             si fin > 0:
#|                 nom = texte[i + 1:fin]
#|                 remplacement = Rien
#|                 si nom dans _ENTITES:
#|                     remplacement = _ENTITES[nom]
#|                 sinonsi nom.commencer_par("#x") ou nom.commencer_par("#X"):
#|                     code = 0
#|                     valide = longueur(nom) > 2
#|                     pour j dans intervalle(2, longueur(nom)):
#|                         c2 = ordinal(nom[j])
#|                         d = -1
#|                         si c2 >= 48 et c2 <= 57:
#|                             d = c2 - 48
#|                         sinonsi c2 >= 65 et c2 <= 70:
#|                             d = c2 - 55
#|                         sinonsi c2 >= 97 et c2 <= 102:
#|                             d = c2 - 87
#|                         si d < 0:
#|                             valide = Faux
#|                         code = code * 16 + d
#|                     si valide:
#|                         remplacement = caractere(code)
#|                 sinonsi nom.commencer_par("#"):
#|                     code = 0
#|                     valide = longueur(nom) > 1
#|                     pour j dans intervalle(1, longueur(nom)):
#|                         c2 = ordinal(nom[j])
#|                         si c2 < 48 ou c2 > 57:
#|                             valide = Faux
#|                         code = code * 10 + (c2 - 48)
#|                     si valide:
#|                         remplacement = caractere(code)
#|                 si remplacement != Rien:
#|                     resultat.ajouter(remplacement)
#|                     i = fin + 1
#|                     continuer
#|         resultat.ajouter(c)
#|         i += 1
#|     retourner "".joindre(resultat)
#|
#|
#| def encoder_entites(texte):
#|     """Échappe &, <, > et " pour une insertion sûre dans un document XML."""
#|     texte = texte.remplacer("&", "&amp;")
#|     texte = texte.remplacer("<", "&lt;")
#|     texte = texte.remplacer(">", "&gt;")
#|     texte = texte.remplacer('"', "&quot;")
#|     retourner texte
#|
#|
#| class Noeud:
#|     """Élément XML : nom, attributs, texte et enfants."""
#|
#|     def __init__(soi, nom, attributs=Rien, texte=""):
#|         soi.nom = nom
#|         soi.attributs = {}
#|         si attributs != Rien:
#|             pour cle, valeur dans attributs.elements():
#|                 soi.attributs[cle] = valeur
#|         soi.texte = texte
#|         soi.enfants = []
#|         soi.parent = Rien
#|
#|     def ajouter(soi, enfant):
#|         enfant.parent = soi
#|         soi.enfants.ajouter(enfant)
#|         retourner enfant
#|
#|     def creer_enfant(soi, nom, attributs=Rien, texte=""):
#|         enfant = Noeud(nom, attributs, texte)
#|         enfant.parent = soi
#|         soi.enfants.ajouter(enfant)
#|         retourner enfant
#|
#|     def attribut(soi, nom, defaut=Rien):
#|         retourner soi.attributs.obtenir(nom, defaut)
#|
#|     def texte_complet(soi):
#|         morceaux = [soi.texte]
#|         pour enfant dans soi.enfants:
#|             morceaux.ajouter(enfant.texte_complet())
#|         retourner "".joindre(morceaux)
#|
#|     def trouver_tout(soi, chemin):
#|         """Tous les descendants correspondant à un chemin simple : tag, *, a/b, //tag, .//tag."""
#|         resultat = []
#|         soi._chercher(soi, chemin, resultat)
#|         retourner resultat
#|
#|     def _chercher(soi, courant, chemin, resultat):
#|         if chemin.commencer_par("//"):
#|             nom = chemin[2:]
#|             soi._explorer_profondeur(courant, nom, resultat)
#|             retourner
#|         si chemin.commencer_par(".//"):
#|             nom = chemin[3:]
#|             pour enfant dans courant.enfants:
#|                 soi._explorer_profondeur(enfant, nom, resultat)
#|             retourner
#|         segments = chemin.diviser("/")
#|         soi._suivre(courant, segments, 0, resultat)
#|
#|     def _explorer_profondeur(soi, noeud, nom, resultat):
#|         si nom == "*" ou noeud.nom == nom:
#|             resultat.ajouter(noeud)
#|         pour enfant dans noeud.enfants:
#|             soi._explorer_profondeur(enfant, nom, resultat)
#|
#|     def _suivre(soi, courant, segments, position, resultat):
#|         si position >= longueur(segments):
#|             resultat.ajouter(courant)
#|             retourner
#|         segment = segments[position]
#|         si segment == "" or segment == ".":
#|             soi._suivre(courant, segments, position + 1, resultat)
#|             retourner
#|         si segment == "..":
#|             si courant.parent != Rien:
#|                 soi._suivre(courant.parent, segments, position + 1, resultat)
#|             retourner
#|         pour enfant dans courant.enfants:
#|             si segment == "*" ou enfant.nom == segment:
#|                 soi._suivre(enfant, segments, position + 1, resultat)
#|
#|     def trouver(soi, chemin):
#|         resultats = soi.trouver_tout(chemin)
#|         si longueur(resultats) == 0:
#|             retourner Rien
#|         retourner resultats[0]
#|
#|     def vers_texte(soi, joli=Faux, niveau=0):
#|         retourner soi._serialiser(joli, niveau)
#|
#|     def _serialiser(soi, joli, niveau):
#|         morceaux = []
#|         si joli:
#|             pour i dans intervalle(niveau):
#|                 morceaux.ajouter("  ")
#|         morceaux.ajouter("<" + soi.nom)
#|         pour cle, valeur dans soi.attributs.elements():
#|             morceaux.ajouter(" " + cle + '="' + encoder_entites(valeur) + '"')
#|         si longueur(soi.enfants) == 0 et soi.texte == "":
#|             morceaux.ajouter("/>")
#|             si joli:
#|                 morceaux.ajouter("\n")
#|             retourner "".joindre(morceaux)
#|         morceaux.ajouter(">")
#|         si longueur(soi.enfants) == 0:
#|             morceaux.ajouter(encoder_entites(soi.texte))
#|         sinon:
#|             si joli:
#|                 morceaux.ajouter("\n")
#|             pour enfant dans soi.enfants:
#|                 morceaux.ajouter(enfant._serialiser(joli, niveau + 1))
#|             si joli:
#|                 pour i dans intervalle(niveau):
#|                     morceaux.ajouter("  ")
#|         morceaux.ajouter("</" + soi.nom + ">")
#|         si joli:
#|             morceaux.ajouter("\n")
#|         retourner "".joindre(morceaux)
#|
#|     def __str__(soi):
#|         retourner soi.vers_texte(Faux)
#|
#|
#| def _est_blanc(texte):
#|     pour c dans texte:
#|         si c != " " et c != "\t" et c != "\n" et c != "\r":
#|             retourner Faux
#|     retourner Vrai
#|
#|
#| def analyser(texte):
#|     """Analyse un document XML et renvoie le nœud racine."""
#|     si type(texte) != type(""):
#|         lever ErreurType("analyser attend une chaîne XML")
#|     haut = texte.majuscule()
#|     si "<!DOCTYPE" dans haut ou "<!ENTITY" dans haut:
#|         lever ErreurValeur("DOCTYPE et ENTITY sont refusés pour la sécurité")
#|     n = longueur(texte)
#|     i = 0
#|     pile = []
#|     racine = Rien
#|     tantque i < n:
#|         si texte[i] == "<":
#|             si texte[i:i + 4] == "<!--":
#|                 fin = texte.trouver("-->", i + 4)
#|                 si fin < 0:
#|                     lever ErreurValeur("commentaire XML non fermé")
#|                 i = fin + 3
#|             sinonsi texte[i:i + 9] == "<![CDATA[":
#|                 fin = texte.trouver("]]>", i + 9)
#|                 si fin < 0:
#|                     lever ErreurValeur("CDATA non fermé")
#|                 si longueur(pile) > 0:
#|                     pile[longueur(pile) - 1].texte += texte[i + 9:fin]
#|                 i = fin + 3
#|             sinonsi texte[i:i + 2] == "<?":
#|                 fin = texte.trouver("?>", i + 2)
#|                 si fin < 0:
#|                     lever ErreurValeur("instruction XML non fermée")
#|                 i = fin + 2
#|             sinonsi texte[i:i + 2] == "<!":
#|                 lever ErreurValeur("déclaration XML refusée")
#|             sinonsi texte[i:i + 2] == "</":
#|                 fin = texte.trouver(">", i + 2)
#|                 si fin < 0:
#|                     lever ErreurValeur("balise fermante incomplète")
#|                 nom = texte[i + 2:fin].supprimer_espaces()
#|                 si longueur(pile) == 0:
#|                     lever ErreurValeur("balise fermante sans ouverture : " + nom)
#|                 courant = pile.extraire()
#|                 si courant.nom != nom:
#|                     lever ErreurValeur("balise fermante « " + nom + " » alors que « " + courant.nom + " » est ouverte")
#|                 i = fin + 1
#|                 si longueur(pile) == 0:
#|                     i = n
#|             sinon:
#|                 j = i + 1
#|                 tantque j < n et texte[j] != ">" et texte[j] != "/":
#|                     j += 1
#|                 if j >= n:
#|                     lever ErreurValeur("balise ouvrante incomplète")
#|                 interieur = texte[i + 1:j].supprimer_espaces()
#|                 auto_fermee = j < n et texte[j] == "/"
#|                 si auto_fermee:
#|                     si j + 1 >= n ou texte[j + 1] != ">":
#|                         lever ErreurValeur("balise auto-fermante invalide")
#|                     fin_balise = j + 2
#|                 sinon:
#|                     fin_balise = j + 1
#|                 parties = interieur.diviser()
#|                 si longueur(parties) == 0:
#|                     lever ErreurValeur("nom de balise manquant")
#|                 nom = parties[0]
#|                 for c dans nom:
#|                     si c == "<" ou c == '"' or c == "=":
#|                         lever ErreurValeur("nom de balise invalide : " + nom)
#|                 attributs = {}
#|                 k = 1
#|                 tantque k < longueur(parties):
#|                     morceau = parties[k]
#|                     egal = morceau.trouver("=")
#|                     si egal <= 0:
#|                         lever ErreurValeur("attribut invalide : " + morceau)
#|                     cle = morceau[:egal]
#|                     valeur = morceau[egal + 1:]
#|                     si longueur(valeur) >= 2 et ((valeur[0] == '"' et valeur[longueur(valeur) - 1] == '"') or (valeur[0] == "'" et valeur[longueur(valeur) - 1] == "'")):
#|                         valeur = valeur[1:longueur(valeur) - 1]
#|                     sinon:
#|                         lever ErreurValeur("valeur d'attribut non entourée de guillemets")
#|                     si cle dans attributs:
#|                         lever ErreurValeur("attribut en double : " + cle)
#|                     attributs[cle] = decoder_entites(valeur)
#|                     k += 1
#|                 noeud = Noeud(nom, attributs)
#|                 si longueur(pile) > 0:
#|                     pile[longueur(pile) - 1].ajouter(noeud)
#|                 sinon:
#|                     si racine != Rien:
#|                         lever ErreurValeur("plusieurs éléments racine")
#|                     racine = noeud
#|                 si non auto_fermee:
#|                     si longueur(pile) >= 128:
#|                         lever ErreurValeur("profondeur XML maximale dépassée (128)")
#|                     pile.ajouter(noeud)
#|                 i = fin_balise
#|         sinon:
#|             fin = texte.trouver("<", i)
#|             si fin < 0:
#|                 fin = n
#|             morceau = texte[i:fin]
#|             si longueur(pile) > 0:
#|                 si non _est_blanc(morceau):
#|                     pile[longueur(pile) - 1].texte += decoder_entites(morceau)
#|             sinonsi non _est_blanc(morceau):
#|                 lever ErreurValeur("texte hors d'une balise")
#|             i = fin
#|     si longueur(pile) > 0:
#|         lever ErreurValeur("balise non fermée : " + pile[longueur(pile) - 1].nom)
#|     si racine == Rien:
#|         lever ErreurValeur("document XML vide")
#|     retourner racine
#|
#|
#| def formater(noeud, joli=Vrai):
#|     """Sérialise un nœud XML en texte."""
#|     si non estinstance(noeud, Noeud):
#|         lever ErreurType("formater attend un Noeud")
#|     retourner noeud.vers_texte(joli)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
