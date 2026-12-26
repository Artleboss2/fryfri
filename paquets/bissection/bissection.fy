#@@FRYFRI:PAQUET bissection@@
# ==========================================================================
# FRYFRI — paquet « bissection »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/bissection/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer bissection » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_bissection():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "bissection")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "bissection.fy")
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

installer_bissection()
afficher("Paquet « bissection » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER bissection.fy@@
#| """Paquet bissection : recherche dichotomique et insertion dans une liste triée.
#|
#| Inspiré de bisect. Chaque recherche s'effectue en O(log n) comparaisons, sans
#| copie de la liste. Les fonctions acceptent des nombres ou des chaînes tant que
#| les éléments restent comparables entre eux.
#|
#| Utilisation :
#|     importer bissection
#|     afficher(bissection.indice_gauche([1, 3, 5, 7], 5))
#| """
#|
#|
#| def _verifier_liste(liste_triee):
#|     si type(liste_triee) != type([]):
#|         lever ErreurType("une liste triée est attendue")
#|
#|
#| def indice_gauche(liste_triee, valeur, debut=0, fin=Rien):
#|     """Premier indice où insérer valeur pour garder l'ordre (premier élément >= valeur)."""
#|     _verifier_liste(liste_triee)
#|     if debut == Rien:
#|         debut = 0
#|     si fin == Rien:
#|         fin = longueur(liste_triee)
#|     gauche = debut
#|     droite = fin
#|     tantque gauche < droite:
#|         milieu = (gauche + droite) // 2
#|         si liste_triee[milieu] < valeur:
#|             gauche = milieu + 1
#|         sinon:
#|             droite = milieu
#|     retourner gauche
#|
#|
#| def indice_droite(liste_triee, valeur, debut=0, fin=Rien):
#|     """Premier indice où valeur est strictement plus petite que l'élément (après les égaux)."""
#|     _verifier_liste(liste_triee)
#|     si debut == Rien:
#|         debut = 0
#|     si fin == Rien:
#|         fin = longueur(liste_triee)
#|     gauche = debut
#|     droite = fin
#|     tantque gauche < droite:
#|         milieu = (gauche + droite) // 2
#|         si valeur < liste_triee[milieu]:
#|             droite = milieu
#|         sinon:
#|             gauche = milieu + 1
#|     retourner gauche
#|
#|
#| def recherche(liste_triee, valeur):
#|     """Indice de valeur dans la liste triée, ou -1 si elle est absente."""
#|     i = indice_gauche(liste_triee, valeur)
#|     si i < longueur(liste_triee) et liste_triee[i] == valeur:
#|         retourner i
#|     retourner -1
#|
#|
#| def contient(liste_triee, valeur):
#|     """Vrai si valeur est présente dans la liste triée, en O(log n)."""
#|     retourner recherche(liste_triee, valeur) >= 0
#|
#|
#| def inserer_gauche(liste_triee, valeur):
#|     """Insère valeur avant les éléments égaux et renvoie sa position."""
#|     position = indice_gauche(liste_triee, valeur)
#|     liste_triee.inserer(position, valeur)
#|     retourner position
#|
#|
#| def inserer_droite(liste_triee, valeur):
#|     """Insère valeur après les éléments égaux et renvoie sa position."""
#|     position = indice_droite(liste_triee, valeur)
#|     liste_triee.inserer(position, valeur)
#|     retourner position
#|
#|
#| def inserer(liste_triee, valeur):
#|     """Insère valeur à sa place (après les égaux) et renvoie sa position."""
#|     retourner inserer_droite(liste_triee, valeur)
#|
#|
#| def plage(liste_triee, bas, haut, bas_inclus=Vrai, haut_inclus=Faux):
#|     """Indices [debut, fin[ des éléments compris entre bas et haut."""
#|     si bas_inclus:
#|         debut = indice_gauche(liste_triee, bas)
#|     sinon:
#|         debut = indice_droite(liste_triee, bas)
#|     si haut_inclus:
#|         fin = indice_droite(liste_triee, haut)
#|     sinon:
#|         fin = indice_gauche(liste_triee, haut)
#|     si fin < debut:
#|         fin = debut
#|     retourner (debut, fin)
#|
#|
#| def extraire_plage(liste_triee, bas, haut, bas_inclus=Vrai, haut_inclus=Faux):
#|     """Copie des éléments compris entre bas et haut."""
#|     debut, fin = plage(liste_triee, bas, haut, bas_inclus, haut_inclus)
#|     retourner liste_triee[debut:fin]
#|
#|
#| def compter_plage(liste_triee, bas, haut, bas_inclus=Vrai, haut_inclus=Faux):
#|     """Nombre d'éléments compris entre bas et haut."""
#|     debut, fin = plage(liste_triee, bas, haut, bas_inclus, haut_inclus)
#|     retourner fin - debut
#|
#|
#| def premier_superieur(liste_triee, valeur):
#|     """Plus petit élément strictement supérieur à valeur, ou Rien."""
#|     i = indice_droite(liste_triee, valeur)
#|     si i < longueur(liste_triee):
#|         retourner liste_triee[i]
#|     retourner Rien
#|
#|
#| def dernier_inferieur(liste_triee, valeur):
#|     """Plus grand élément strictement inférieur à valeur, ou Rien."""
#|     i = indice_gauche(liste_triee, valeur) - 1
#|     si i >= 0:
#|         retourner liste_triee[i]
#|     retourner Rien
#|
#|
#| def fusionner(liste_a, liste_b):
#|     """Fusionne deux listes triées en O(n + m)."""
#|     resultat = []
#|     i = 0
#|     j = 0
#|     tantque i < longueur(liste_a) et j < longueur(liste_b):
#|         si liste_a[i] <= liste_b[j]:
#|             resultat.ajouter(liste_a[i])
#|             i += 1
#|         sinon:
#|             resultat.ajouter(liste_b[j])
#|             j += 1
#|     tantque i < longueur(liste_a):
#|         resultat.ajouter(liste_a[i])
#|         i += 1
#|     tantque j < longueur(liste_b):
#|         resultat.ajouter(liste_b[j])
#|         j += 1
#|     retourner resultat
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
