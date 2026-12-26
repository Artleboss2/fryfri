#@@FRYFRI:PAQUET formats_humains@@
# ==========================================================================
# FRYFRI — paquet « formats_humains »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/formats_humains/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer formats_humains » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_formats_humains():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "formats_humains")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "formats_humains.fy")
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

installer_formats_humains()
afficher("Paquet « formats_humains » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER formats_humains.fy@@
#| """Paquet formats_humains : tailles, durées, nombres et listes en français.
#|
#| Inspiré de humanize. Les conversions se font par arithmétique entière et
#| arrondis explicites, sans expressions régulières ni accès disque.
#|
#| Utilisation :
#|     importer formats_humains
#|     afficher(formats_humains.taille_octets(1536000))
#| """
#|
#|
#| def _est_nombre(valeur):
#|     t = type(valeur)
#|     retourner t == type(0) ou t == type(0.0)
#|
#|
#| def _deux_chiffres(nombre):
#|     si nombre < 10:
#|         retourner "0" + chaine(nombre)
#|     retourner chaine(nombre)
#|
#|
#| def _grouper(chiffres, separateur):
#|     morceaux = []
#|     position = longueur(chiffres)
#|     tantque position > 3:
#|         morceaux.inserer(0, chiffres[position - 3:position])
#|         position -= 3
#|     morceaux.inserer(0, chiffres[:position])
#|     retourner separateur.joindre(morceaux)
#|
#|
#| def _verifier_decimales(decimales):
#|     si type(decimales) != type(0) or decimales < 0 ou decimales > 6:
#|         lever ErreurValeur("decimales doit être un entier entre 0 et 6")
#|
#|
#| def _formater_nombre(valeur, decimales):
#|     si decimales < 0 ou decimales > 6:
#|         lever ErreurValeur("decimales doit être un entier entre 0 et 6")
#|     signe = ""
#|     si valeur < 0:
#|         signe = "-"
#|         valeur = -valeur
#|     facteur = 10 ** decimales
#|     total = entier(arrondir(valeur * facteur))
#|     si decimales == 0:
#|         retourner signe + chaine(total)
#|     partie = total // facteur
#|     reste = total % facteur
#|     si reste == 0:
#|         retourner signe + chaine(partie)
#|     chiffres = chaine(reste)
#|     tantque longueur(chiffres) < decimales:
#|         chiffres = "0" + chiffres
#|     tantque longueur(chiffres) > 0 et chiffres[longueur(chiffres) - 1] == "0":
#|         chiffres = chiffres[:longueur(chiffres) - 1]
#|     retourner signe + chaine(partie) + "," + chiffres
#|
#|
#| def taille_octets(nombre, binaire=Faux, decimales=1):
#|     """Formate une taille en octets : « 1,5 Ko » ou « 1,5 Kio »."""
#|     si non _est_nombre(nombre):
#|         lever ErreurType("taille_octets attend un nombre")
#|     _verifier_decimales(decimales)
#|     base = 1000
#|     unites = ["o", "Ko", "Mo", "Go", "To", "Po", "Eo"]
#|     si binaire:
#|         base = 1024
#|         unites = ["o", "Kio", "Mio", "Gio", "Tio", "Pio", "Eio"]
#|     signe = ""
#|     valeur = decimal(nombre)
#|     si valeur < 0:
#|         signe = "-"
#|         valeur = -valeur
#|     indice = 0
#|     tantque valeur >= base et indice < longueur(unites) - 1:
#|         valeur = valeur / base
#|         indice += 1
#|     si indice == 0:
#|         retourner signe + _formater_nombre(valeur, 0) + " " + unites[0]
#|     retourner signe + _formater_nombre(valeur, decimales) + " " + unites[indice]
#|
#|
#| def duree(secondes, long=Vrai):
#|     """Formate une durée en secondes en texte long ou court."""
#|     si non _est_nombre(secondes):
#|         lever ErreurType("duree attend un nombre de secondes")
#|     total = entier(arrondir(secondes))
#|     signe = ""
#|     si total < 0:
#|         signe = "-"
#|         total = -total
#|     jours = total // 86400
#|     heures = (total % 86400) // 3600
#|     minutes = (total % 3600) // 60
#|     sec = total % 60
#|     si long:
#|         morceaux = []
#|         si jours > 0:
#|             si jours == 1:
#|                 morceaux.ajouter("1 jour")
#|             sinon:
#|                 morceaux.ajouter(chaine(jours) + " jours")
#|         si heures > 0:
#|             si heures == 1:
#|                 morceaux.ajouter("1 heure")
#|             sinon:
#|                 morceaux.ajouter(chaine(heures) + " heures")
#|         si minutes > 0:
#|             si minutes == 1:
#|                 morceaux.ajouter("1 minute")
#|             sinon:
#|                 morceaux.ajouter(chaine(minutes) + " minutes")
#|         si sec > 0 ou longueur(morceaux) == 0:
#|             si sec <= 1:
#|                 morceaux.ajouter(chaine(sec) + " seconde")
#|             sinon:
#|                 morceaux.ajouter(chaine(sec) + " secondes")
#|         retourner signe + " ".joindre(morceaux)
#|     si jours > 0:
#|         morceaux = [chaine(jours) + " j"]
#|         si heures > 0:
#|             morceaux.ajouter(chaine(heures) + " h")
#|         sinonsi minutes > 0:
#|             morceaux.ajouter(chaine(minutes) + " min")
#|         retourner signe + " ".joindre(morceaux)
#|     si heures > 0:
#|         si minutes > 0 ou sec > 0:
#|             retourner signe + chaine(heures) + " h " + _deux_chiffres(minutes) + " min"
#|         retourner signe + chaine(heures) + " h"
#|     si minutes > 0:
#|         si sec > 0:
#|             retourner signe + chaine(minutes) + " min " + _deux_chiffres(sec) + " s"
#|         retourner signe + chaine(minutes) + " min"
#|     retourner signe + chaine(sec) + " s"
#|
#|
#| def date_relative(secondes):
#|     """Exprime un décalage en secondes : « il y a 5 minutes », « dans 2 heures »."""
#|     si non _est_nombre(secondes):
#|         lever ErreurType("date_relative attend un nombre de secondes")
#|     valeur = decimal(secondes)
#|     absolu = valeur
#|     si absolu < 0:
#|         absolu = -absolu
#|     si absolu < 60:
#|         retourner "à l'instant"
#|     if absolu < 3600:
#|         nombre = entier(absolu // 60)
#|         libelle = "minute" si nombre <= 1 sinon "minutes"
#|     sinonsi absolu < 86400:
#|         nombre = entier(absolu // 3600)
#|         libelle = "heure" si nombre <= 1 sinon "heures"
#|     sinonsi absolu < 604800:
#|         nombre = entier(absolu // 86400)
#|         libelle = "jour" si nombre <= 1 sinon "jours"
#|     sinonsi absolu < 2629800:
#|         nombre = entier(absolu // 604800)
#|         libelle = "semaine" si nombre <= 1 sinon "semaines"
#|     sinonsi absolu < 31557600:
#|         nombre = entier(absolu // 2629800)
#|         libelle = "mois"
#|     sinon:
#|         nombre = entier(absolu // 31557600)
#|         libelle = "an" si nombre <= 1 sinon "ans"
#|     si valeur >= 0:
#|         retourner "dans " + chaine(nombre) + " " + libelle
#|     retourner "il y a " + chaine(nombre) + " " + libelle
#|
#|
#| def nombre_compact(nombre, decimales=1):
#|     """Abrège un grand nombre : « 1,5 k », « 1,2 M », « 2 Md »."""
#|     si non _est_nombre(nombre):
#|         lever ErreurType("nombre_compact attend un nombre")
#|     _verifier_decimales(decimales)
#|     signe = ""
#|     valeur = decimal(nombre)
#|     si valeur < 0:
#|         signe = "-"
#|         valeur = -valeur
#|     if valeur < 1000:
#|         retourner signe + _formater_nombre(valeur, 0)
#|     unites = ["", "k", "M", "Md"]
#|     indice = 0
#|     tantque valeur >= 1000 et indice < longueur(unites) - 1:
#|         valeur = valeur / 1000
#|         indice += 1
#|     retourner signe + _formater_nombre(valeur, decimales) + " " + unites[indice]
#|
#|
#| def separateur_milliers(nombre, separateur=" "):
#|     """Insère un séparateur entre les groupes de trois chiffres."""
#|     si type(nombre) != type(0):
#|         lever ErreurType("separateur_milliers attend un entier")
#|     signe = ""
#|     valeur = nombre
#|     si valeur < 0:
#|         signe = "-"
#|         valeur = -valeur
#|     retourner signe + _grouper(chaine(valeur), separateur)
#|
#|
#| def prix(montant, symbole="€"):
#|     """Formate un prix avec deux décimales, virgule française et espace fine."""
#|     si non _est_nombre(montant):
#|         lever ErreurType("prix attend un nombre")
#|     if type(symbole) != type(""):
#|         lever ErreurType("le symbole doit être une chaîne")
#|     signe = ""
#|     valeur = decimal(montant)
#|     si valeur < 0:
#|         signe = "-"
#|         valeur = -valeur
#|     total = entier(arrondir(valeur * 100))
#|     partie = total // 100
#|     centimes = total % 100
#|     retourner signe + _grouper(chaine(partie), " ") + "," + _deux_chiffres(centimes) + " " + symbole
#|
#|
#| def pourcentage(valeur, decimales=1):
#|     """Formate un pourcentage avec le symbole « % »."""
#|     si non _est_nombre(valeur):
#|         lever ErreurType("pourcentage attend un nombre")
#|     _verifier_decimales(decimales)
#|     retourner _formater_nombre(decimal(valeur), decimales) + " %"
#|
#|
#| def ordinal(nombre):
#|     """Renvoie « 1er », « 2e », etc."""
#|     si type(nombre) != type(0):
#|         lever ErreurType("ordinal attend un entier")
#|     si nombre == 1:
#|         retourner "1er"
#|     retourner chaine(nombre) + "e"
#|
#|
#| def pluriel(mot, nombre, pluriel=Rien):
#|     """Accorde un mot selon le nombre : « 2 chats », « 3 chevaux »."""
#|     si type(mot) != type(""):
#|         lever ErreurType("le mot doit être une chaîne")
#|     si non _est_nombre(nombre):
#|         lever ErreurType("pluriel attend un nombre")
#|     forme = mot
#|     if nombre > 1:
#|         si pluriel != Rien:
#|             si type(pluriel) != type(""):
#|                 lever ErreurType("le pluriel doit être une chaîne")
#|             forme = pluriel
#|         sinon:
#|             forme = mot + "s"
#|     retourner chaine(nombre) + " " + forme
#|
#|
#| def liste_francaise(elements, conjonction="et"):
#|     """Assemble une liste en français : « a, b et c »."""
#|     si type(elements) != type([]) et type(elements) != type(()):
#|         lever ErreurType("liste_francaise attend une liste")
#|     si type(conjonction) != type(""):
#|         lever ErreurType("la conjonction doit être une chaîne")
#|     n = longueur(elements)
#|     si n == 0:
#|         retourner ""
#|     si n == 1:
#|         retourner chaine(elements[0])
#|     si n == 2:
#|         retourner chaine(elements[0]) + " " + conjonction + " " + chaine(elements[1])
#|     debut = []
#|     pour i dans intervalle(n - 1):
#|         debut.ajouter(chaine(elements[i]))
#|     retourner ", ".joindre(debut) + " " + conjonction + " " + chaine(elements[n - 1])
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
