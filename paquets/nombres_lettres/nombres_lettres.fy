#@@FRYFRI:PAQUET nombres_lettres@@
# ==========================================================================
# FRYFRI — paquet « nombres_lettres »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/nombres_lettres/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer nombres_lettres » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_nombres_lettres():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "nombres_lettres")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "nombres_lettres.fy")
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

installer_nombres_lettres()
afficher("Paquet « nombres_lettres » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER nombres_lettres.fy@@
#| """Paquet nombres_lettres : nombres entiers écrits en toutes lettres en français.
#|
#| Inspiré de num2words. Gère les unités, dizaines, centaines, mille, million,
#| milliard et billion, les règles de pluriel (quatre-vingts, deux cents) et les
#| ordinaux. Aucun accès externe.
#|
#| Utilisation :
#|     importer nombres_lettres
#|     afficher(nombres_lettres.en_lettres(2026))
#| """
#|
#| _UNITES = ["zéro", "un", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix", "onze", "douze", "treize", "quatorze", "quinze", "seize"]
#| _DIZAINES = ["", "", "vingt", "trente", "quarante", "cinquante", "soixante"]
#| _GROUPES = ["", "mille", "million", "milliard", "billion"]
#|
#|
#| def _sous_cent(n):
#|     si n < 17:
#|         retourner _UNITES[n]
#|     si n < 20:
#|         retourner "dix-" + _UNITES[n - 10]
#|     si n < 70:
#|         dizaine = n // 10
#|         unite = n % 10
#|         mot = _DIZAINES[dizaine]
#|         si unite == 0:
#|             retourner mot
#|         si unite == 1:
#|             retourner mot + " et un"
#|         retourner mot + "-" + _UNITES[unite]
#|     si n < 80:
#|         si n == 71:
#|             retourner "soixante et onze"
#|         retourner "soixante-" + _sous_cent(n - 60)
#|     si n == 80:
#|         retourner "quatre-vingts"
#|     retourner "quatre-vingt-" + _sous_cent(n - 80)
#|
#|
#| def _sous_mille(n):
#|     si n < 100:
#|         retourner _sous_cent(n)
#|     centaines = n // 100
#|     reste = n % 100
#|     si centaines == 1:
#|         mot = "cent"
#|     sinon:
#|         mot = _UNITES[centaines] + " cent"
#|     si reste == 0:
#|         si centaines > 1:
#|             mot += "s"
#|         retourner mot
#|     retourner mot + " " + _sous_cent(reste)
#|
#|
#| def en_lettres(nombre):
#|     """Écrit un entier en toutes lettres (0 à 999 999 999 999 999)."""
#|     si type(nombre) != type(0):
#|         lever ErreurType("en_lettres attend un entier")
#|     si nombre < 0:
#|         retourner "moins " + en_lettres(-nombre)
#|     si nombre > 999999999999999:
#|         lever ErreurValeur("nombre trop grand (maximum 999 999 999 999 999)")
#|     si nombre == 0:
#|         retourner "zéro"
#|     groupes = []
#|     reste = nombre
#|     tantque reste > 0:
#|         groupes.ajouter(reste % 1000)
#|         reste = reste // 1000
#|     morceaux = []
#|     i = longueur(groupes) - 1
#|     tantque i >= 0:
#|         groupe = groupes[i]
#|         si groupe > 0:
#|             si i == 0:
#|                 morceaux.ajouter(_sous_mille(groupe))
#|             sinonsi i == 1:
#|                 si groupe == 1:
#|                     morceaux.ajouter("mille")
#|                 sinon:
#|                     texte = _sous_mille(groupe)
#|                     # Devant « mille », cent et vingt ne prennent pas de s.
#|                     si texte.finir_par("s"):
#|                         texte = texte[:longueur(texte) - 1]
#|                     morceaux.ajouter(texte + " mille")
#|             sinon:
#|                 texte = _sous_mille(groupe)
#|                 nom = _GROUPES[i]
#|                 si groupe > 1:
#|                     nom += "s"
#|                 morceaux.ajouter(texte + " " + nom)
#|         i -= 1
#|     retourner " ".joindre(morceaux)
#|
#|
#| def ordinal(nombre, feminin=Faux):
#|     """Écrit un ordinal : 1 → premier, 2 → deuxième, 21 → vingt et unième."""
#|     si type(nombre) != type(0):
#|         lever ErreurType("ordinal attend un entier")
#|     si nombre < 0:
#|         lever ErreurValeur("ordinal attend un entier positif ou nul")
#|     si nombre == 1:
#|         si feminin:
#|             retourner "première"
#|         retourner "premier"
#|     mots = en_lettres(nombre)
#|     if " " dans mots:
#|         morceaux = mots.diviser(" ")
#|         dernier = morceaux[longueur(morceaux) - 1]
#|         transforme = _vers_ordinal_mot(dernier)
#|         morceaux[longueur(morceaux) - 1] = transforme
#|         retourner " ".joindre(morceaux)
#|     retourner _vers_ordinal_mot(mots)
#|
#|
#| def _vers_ordinal_mot(mot):
#|     si mot.finir_par("e"):
#|         mot = mot[:longueur(mot) - 1]
#|     si mot.finir_par("s"):
#|         mot = mot[:longueur(mot) - 1]
#|     si mot.finir_par("f"):
#|         mot = mot[:longueur(mot) - 1] + "v"
#|     si mot.finir_par("q"):
#|         mot += "u"
#|     si mot.finir_par("cinq"):
#|         mot = mot[:longueur(mot) - 1] + "u"
#|     retourner mot + "ième"
#|
#|
#| def _pluriel_mot(mot, nombre):
#|     si nombre > 1:
#|         retourner mot + "s"
#|     retourner mot
#|
#|
#| def montant_en_lettres(valeur, devise="euro", devise_pluriel="euros", sous_unite="centime", sous_unite_pluriel="centimes"):
#|     """Écrit un montant en lettres : 12.5 → « douze euros et cinquante centimes »."""
#|     si type(valeur) != type(0) and type(valeur) != type(0.0):
#|         lever ErreurType("montant_en_lettres attend un nombre")
#|     negatif = valeur < 0
#|     centimes_total = entier(arrondir(absolu(valeur) * 100.0 + 0.000001))
#|     unites = centimes_total // 100
#|     centimes = centimes_total % 100
#|     morceaux = []
#|     si unites > 0 ou centimes == 0:
#|         si unites == 0:
#|             morceaux.ajouter("zéro " + devise)
#|         sinon:
#|             morceaux.ajouter(en_lettres(unites) + " " + _pluriel_mot(devise, unites))
#|     si centimes > 0:
#|         morceaux.ajouter(en_lettres(centimes) + " " + _pluriel_mot(sous_unite, centimes))
#|     texte = " et ".joindre(morceaux)
#|     si negatif:
#|         texte = "moins " + texte
#|     retourner texte
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
