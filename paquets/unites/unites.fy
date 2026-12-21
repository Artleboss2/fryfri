#@@FRYFRI:PAQUET unites@@
# ==========================================================================
# FRYFRI — paquet « unites »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/unites/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer unites » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_unites():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "unites")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "unites.fy")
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

installer_unites()
afficher("Paquet « unites » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER unites.fy@@
#| """Paquet unites : conversions de températures, longueurs, masses, volumes et vitesses.
#|
#| Utilisation :
#|     importer unites
#|     afficher(unites.celsius_vers_fahrenheit(20))
#| """
#|
#| de unites.conversions importer celsius_vers_fahrenheit, fahrenheit_vers_celsius, celsius_vers_kelvin, kelvin_vers_celsius, fahrenheit_vers_kelvin, kelvin_vers_fahrenheit, km_vers_miles, miles_vers_km, metres_vers_pieds, pieds_vers_metres, centimetres_vers_pouces, pouces_vers_centimetres, kg_vers_livres, livres_vers_kg, litres_vers_gallons_us, gallons_us_vers_litres
#| de unites.vitesse importer kmh_vers_ms, ms_vers_kmh, kmh_vers_mph, mph_vers_kmh, noeuds_vers_kmh, kmh_vers_noeuds
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER conversions.fy@@
#| """Conversions d'unités courantes : températures, longueurs, masses et volumes."""
#|
#|
#| def celsius_vers_fahrenheit(c):
#|     """Convertit des degrés Celsius en degrés Fahrenheit."""
#|     retourner c * 9 / 5 + 32
#|
#|
#| def fahrenheit_vers_celsius(f):
#|     """Convertit des degrés Fahrenheit en degrés Celsius."""
#|     retourner (f - 32) * 5 / 9
#|
#|
#| def celsius_vers_kelvin(c):
#|     """Convertit des degrés Celsius en kelvins."""
#|     retourner c + 273.15
#|
#|
#| def kelvin_vers_celsius(k):
#|     """Convertit des kelvins en degrés Celsius."""
#|     retourner k - 273.15
#|
#|
#| def fahrenheit_vers_kelvin(f):
#|     """Convertit des degrés Fahrenheit en kelvins."""
#|     retourner (f - 32) * 5 / 9 + 273.15
#|
#|
#| def kelvin_vers_fahrenheit(k):
#|     """Convertit des kelvins en degrés Fahrenheit."""
#|     retourner (k - 273.15) * 9 / 5 + 32
#|
#|
#| def km_vers_miles(km):
#|     """Convertit des kilomètres en miles terrestres."""
#|     retourner km * 0.621371
#|
#|
#| def miles_vers_km(miles):
#|     """Convertit des miles terrestres en kilomètres."""
#|     retourner miles / 0.621371
#|
#|
#| def metres_vers_pieds(metres):
#|     """Convertit des mètres en pieds."""
#|     retourner metres * 3.28084
#|
#|
#| def pieds_vers_metres(pieds):
#|     """Convertit des pieds en mètres."""
#|     retourner pieds / 3.28084
#|
#|
#| def centimetres_vers_pouces(cm):
#|     """Convertit des centimètres en pouces."""
#|     retourner cm / 2.54
#|
#|
#| def pouces_vers_centimetres(pouces):
#|     """Convertit des pouces en centimètres."""
#|     retourner pouces * 2.54
#|
#|
#| def kg_vers_livres(kg):
#|     """Convertit des kilogrammes en livres."""
#|     retourner kg * 2.2046226218
#|
#|
#| def livres_vers_kg(livres):
#|     """Convertit des livres en kilogrammes."""
#|     retourner livres / 2.2046226218
#|
#|
#| def litres_vers_gallons_us(litres):
#|     """Convertit des litres en gallons américains."""
#|     retourner litres * 0.2641720524
#|
#|
#| def gallons_us_vers_litres(gallons):
#|     """Convertit des gallons américains en litres."""
#|     retourner gallons / 0.2641720524
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER vitesse.fy@@
#| """Conversions de vitesses."""
#|
#|
#| def kmh_vers_ms(v):
#|     """Convertit des kilomètres par heure en mètres par seconde."""
#|     retourner v / 3.6
#|
#|
#| def ms_vers_kmh(v):
#|     """Convertit des mètres par seconde en kilomètres par heure."""
#|     retourner v * 3.6
#|
#|
#| def kmh_vers_mph(v):
#|     """Convertit des kilomètres par heure en miles par heure."""
#|     retourner v * 0.621371
#|
#|
#| def mph_vers_kmh(v):
#|     """Convertit des miles par heure en kilomètres par heure."""
#|     retourner v / 0.621371
#|
#|
#| def noeuds_vers_kmh(v):
#|     """Convertit des nœuds en kilomètres par heure."""
#|     retourner v * 1.852
#|
#|
#| def kmh_vers_noeuds(v):
#|     """Convertit des kilomètres par heure en nœuds."""
#|     retourner v / 1.852
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
