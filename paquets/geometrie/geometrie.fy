#@@FRYFRI:PAQUET geometrie@@
# ==========================================================================
# FRYFRI — paquet « geometrie »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/geometrie/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer geometrie » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_geometrie():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "geometrie")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "geometrie.fy")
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

installer_geometrie()
afficher("Paquet « geometrie » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER geometrie.fy@@
#| """Paquet geometrie : calculs de géométrie plane, solides et angles.
#|
#| Utilisation :
#|     importer geometrie
#|     afficher(geometrie.aire_cercle(3))
#| """
#|
#| de geometrie.plan importer aire_rectangle, perimetre_rectangle, aire_carre, perimetre_carre, aire_triangle, aire_cercle, perimetre_cercle, aire_trapeze, aire_parallelogramme, distance, pythagore
#| de geometrie.solides importer volume_cube, volume_pave, volume_sphere, volume_cylindre, volume_cone, aire_sphere, aire_cylindre, aire_totale_cylindre
#| de geometrie.angles importer degres_vers_radians, radians_vers_degres, normaliser_angle, angle_complementaire, angle_supplementaire, est_angle_aigu, est_angle_obtus, est_angle_droit
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER angles.fy@@
#| """Conversion et calculs d'angles en degrés et radians."""
#|
#| PI = 3.141592653589793
#|
#|
#| def degres_vers_radians(degres):
#|     """Convertit des degrés en radians."""
#|     retourner degres * PI / 180
#|
#|
#| def radians_vers_degres(radians):
#|     """Convertit des radians en degrés."""
#|     retourner radians * 180 / PI
#|
#|
#| def normaliser_angle(angle):
#|     """Ramène un angle dans l'intervalle [0, 360)."""
#|     retourner angle % 360
#|
#|
#| def angle_complementaire(angle):
#|     """Angle qui complète angle pour former 90 degrés."""
#|     retourner 90 - angle
#|
#|
#| def angle_supplementaire(angle):
#|     """Angle qui complète angle pour former 180 degrés."""
#|     retourner 180 - angle
#|
#|
#| def est_angle_aigu(angle):
#|     """Vrai si l'angle normalisé est strictement compris entre 0 et 90."""
#|     a = normaliser_angle(angle)
#|     retourner a > 0 et a < 90
#|
#|
#| def est_angle_obtus(angle):
#|     """Vrai si l'angle normalisé est strictement compris entre 90 et 180."""
#|     a = normaliser_angle(angle)
#|     retourner a > 90 et a < 180
#|
#|
#| def est_angle_droit(angle):
#|     """Vrai si l'angle normalisé vaut 90 degrés."""
#|     retourner normaliser_angle(angle) == 90
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER plan.fy@@
#| """Géométrie plane : aires, périmètres et distances.
#|
#| Toutes les longueurs sont exprimées dans la même unité ; les angles sont en degrés.
#| """
#|
#| PI = 3.141592653589793
#|
#|
#| def aire_rectangle(largeur, hauteur):
#|     """Aire d'un rectangle."""
#|     si largeur < 0 ou hauteur < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner largeur * hauteur
#|
#|
#| def perimetre_rectangle(largeur, hauteur):
#|     """Périmètre d'un rectangle."""
#|     si largeur < 0 ou hauteur < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner 2 * (largeur + hauteur)
#|
#|
#| def aire_carre(cote):
#|     """Aire d'un carré."""
#|     si cote < 0:
#|         lever ErreurValeur("le côté doit être positif")
#|     retourner cote * cote
#|
#|
#| def perimetre_carre(cote):
#|     """Périmètre d'un carré."""
#|     si cote < 0:
#|         lever ErreurValeur("le côté doit être positif")
#|     retourner 4 * cote
#|
#|
#| def aire_triangle(base, hauteur):
#|     """Aire d'un triangle."""
#|     si base < 0 ou hauteur < 0:
#|         lever ErreurValeur("la base et la hauteur doivent être positives")
#|     retourner base * hauteur / 2
#|
#|
#| def aire_cercle(rayon):
#|     """Aire d'un disque."""
#|     si rayon < 0:
#|         lever ErreurValeur("le rayon doit être positif")
#|     retourner PI * rayon ** 2
#|
#|
#| def perimetre_cercle(rayon):
#|     """Circonférence d'un cercle."""
#|     si rayon < 0:
#|         lever ErreurValeur("le rayon doit être positif")
#|     retourner 2 * PI * rayon
#|
#|
#| def aire_trapeze(grande_base, petite_base, hauteur):
#|     """Aire d'un trapèze."""
#|     si grande_base < 0 ou petite_base < 0 ou hauteur < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner (grande_base + petite_base) * hauteur / 2
#|
#|
#| def aire_parallelogramme(base, hauteur):
#|     """Aire d'un parallélogramme."""
#|     si base < 0 ou hauteur < 0:
#|         lever ErreurValeur("la base et la hauteur doivent être positives")
#|     retourner base * hauteur
#|
#|
#| def distance(x1, y1, x2, y2):
#|     """Distance euclidienne entre deux points du plan."""
#|     retourner ((x2 - x1) ** 2 + (y2 - y1) ** 2) ** 0.5
#|
#|
#| def pythagore(a, b):
#|     """Longueur de l'hypoténuse à partir des deux cathètes."""
#|     si a < 0 ou b < 0:
#|         lever ErreurValeur("les longueurs doivent être positives")
#|     retourner (a ** 2 + b ** 2) ** 0.5
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER solides.fy@@
#| """Géométrie dans l'espace : volumes et aires des solides usuels."""
#|
#| PI = 3.141592653589793
#|
#|
#| def volume_cube(cote):
#|     """Volume d'un cube."""
#|     si cote < 0:
#|         lever ErreurValeur("le côté doit être positif")
#|     retourner cote ** 3
#|
#|
#| def volume_pave(longueur, largeur, hauteur):
#|     """Volume d'un pavé droit."""
#|     si longueur < 0 ou largeur < 0 ou hauteur < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner longueur * largeur * hauteur
#|
#|
#| def volume_sphere(rayon):
#|     """Volume d'une sphère."""
#|     si rayon < 0:
#|         lever ErreurValeur("le rayon doit être positif")
#|     retourner 4 / 3 * PI * rayon ** 3
#|
#|
#| def volume_cylindre(rayon, hauteur):
#|     """Volume d'un cylindre droit."""
#|     si rayon < 0 ou hauteur < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner PI * rayon ** 2 * hauteur
#|
#|
#| def volume_cone(rayon, hauteur):
#|     """Volume d'un cône droit."""
#|     si rayon < 0 ou hauteur < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner PI * rayon ** 2 * hauteur / 3
#|
#|
#| def aire_sphere(rayon):
#|     """Aire d'une sphère."""
#|     si rayon < 0:
#|         lever ErreurValeur("le rayon doit être positif")
#|     retourner 4 * PI * rayon ** 2
#|
#|
#| def aire_cylindre(rayon, hauteur):
#|     """Aire latérale d'un cylindre (sans les bases)."""
#|     si rayon < 0 ou hauteur < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner 2 * PI * rayon * hauteur
#|
#|
#| def aire_totale_cylindre(rayon, hauteur):
#|     """Aire totale d'un cylindre (bases comprises)."""
#|     si rayon < 0 ou hauteur < 0:
#|         lever ErreurValeur("les dimensions doivent être positives")
#|     retourner 2 * PI * rayon * (rayon + hauteur)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
