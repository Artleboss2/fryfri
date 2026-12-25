#@@FRYFRI:PAQUET tableaux_donnees@@
# ==========================================================================
# FRYFRI — paquet « tableaux_donnees »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/tableaux_donnees/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer tableaux_donnees » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_tableaux_donnees():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "tableaux_donnees")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "tableaux_donnees.fy")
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

installer_tableaux_donnees()
afficher("Paquet « tableaux_donnees » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER tableaux_donnees.fy@@
#| """Paquet tableaux_donnees : manipuler des tableaux de lignes en Frython pur.
#|
#| Inspiré de pandas, sans dépendance externe. Un tableau est une liste de
#| dictionnaires : chaque dictionnaire représente une ligne, avec les noms de
#| colonnes comme clés.
#|
#| Utilisation :
#|     importer tableaux_donnees
#|     ventes = [{"ville": "Paris", "montant": 120}, {"ville": "Lyon", "montant": 80}]
#|     afficher(tableaux_donnees.somme_colonne(ventes, "montant"))
#| """
#|
#|
#| def _verifier_table(table):
#|     si type(table) != type([]):
#|         lever ErreurType("un tableau doit être une liste de dictionnaires")
#|     pour ligne dans table:
#|         si type(ligne) != type({}):
#|             lever ErreurType("chaque ligne doit être un dictionnaire")
#|
#|
#| def _est_nombre(valeur):
#|     retourner type(valeur) == type(1) ou type(valeur) == type(1.0)
#|
#|
#| def _texte_cellule(valeur):
#|     si valeur == Rien:
#|         retourner ""
#|     retourner chaine(valeur)
#|
#|
#| def colonnes(table):
#|     """Renvoie les noms de colonnes dans leur ordre d'apparition."""
#|     _verifier_table(table)
#|     vues = []
#|     pour ligne dans table:
#|         pour cle dans ligne.cles():
#|             si non (cle dans vues):
#|                 vues.ajouter(cle)
#|     retourner vues
#|
#|
#| def tete(table, n=5):
#|     """Renvoie les n premières lignes."""
#|     _verifier_table(table)
#|     si n < 0:
#|         lever ErreurValeur("n doit être positif ou nul")
#|     retourner table[:n]
#|
#|
#| def queue(table, n=5):
#|     """Renvoie les n dernières lignes."""
#|     _verifier_table(table)
#|     si n < 0:
#|         lever ErreurValeur("n doit être positif ou nul")
#|     si n == 0:
#|         retourner []
#|     retourner table[longueur(table) - n:]
#|
#|
#| def selectionner(table, noms):
#|     """Renvoie un tableau limité aux colonnes demandées (Rien si absente d'une ligne)."""
#|     disponibles = colonnes(table)
#|     pour nom dans noms:
#|         si non (nom dans disponibles):
#|             lever ErreurValeur("colonne inconnue : « " + chaine(nom) + " »")
#|     resultat = []
#|     pour ligne dans table:
#|         nouvelle = {}
#|         pour nom dans noms:
#|             nouvelle[nom] = ligne.obtenir(nom, Rien)
#|         resultat.ajouter(nouvelle)
#|     retourner resultat
#|
#|
#| def retirer_colonnes(table, noms):
#|     """Renvoie un tableau sans les colonnes indiquées."""
#|     disponibles = colonnes(table)
#|     pour nom dans noms:
#|         si non (nom dans disponibles):
#|             lever ErreurValeur("colonne inconnue : « " + chaine(nom) + " »")
#|     resultat = []
#|     pour ligne dans table:
#|         nouvelle = {}
#|         pour cle dans ligne.cles():
#|             si non (cle dans noms):
#|                 nouvelle[cle] = ligne[cle]
#|         resultat.ajouter(nouvelle)
#|     retourner resultat
#|
#|
#| def renommer_colonne(table, ancien, nouveau):
#|     """Renvoie un tableau avec une colonne renommée."""
#|     disponibles = colonnes(table)
#|     si non (ancien dans disponibles):
#|         lever ErreurValeur("colonne inconnue : « " + chaine(ancien) + " »")
#|     si nouveau != ancien et nouveau dans disponibles:
#|         lever ErreurValeur("la colonne « " + chaine(nouveau) + " » existe déjà")
#|     resultat = []
#|     pour ligne dans table:
#|         nouvelle = {}
#|         pour cle dans ligne.cles():
#|             si cle == ancien:
#|                 nouvelle[nouveau] = ligne[cle]
#|             sinon:
#|                 nouvelle[cle] = ligne[cle]
#|         resultat.ajouter(nouvelle)
#|     retourner resultat
#|
#|
#| def ajouter_colonne(table, nom, valeur):
#|     """Renvoie un tableau avec une colonne calculée (fonction) ou constante."""
#|     si nom dans colonnes(table):
#|         lever ErreurValeur("la colonne « " + chaine(nom) + " » existe déjà")
#|     resultat = []
#|     pour ligne dans table:
#|         nouvelle = ligne.copier()
#|         si appelable(valeur):
#|             nouvelle[nom] = valeur(ligne)
#|         sinon:
#|             nouvelle[nom] = valeur
#|         resultat.ajouter(nouvelle)
#|     retourner resultat
#|
#|
#| def _verifier_colonne(table, colonne):
#|     disponibles = colonnes(table)
#|     si non (colonne dans disponibles):
#|         lever ErreurValeur("colonne inconnue : « " + chaine(colonne) + " »")
#|
#|
#| def filtrer(table, colonne, valeur):
#|     """Garde les lignes dont la colonne égale valeur, ou satisfait une fonction."""
#|     _verifier_table(table)
#|     _verifier_colonne(table, colonne)
#|     resultat = []
#|     pour ligne dans table:
#|         v = ligne.obtenir(colonne, Rien)
#|         si appelable(valeur):
#|             si valeur(v):
#|                 resultat.ajouter(ligne)
#|         sinonsi v == valeur:
#|             resultat.ajouter(ligne)
#|     retourner resultat
#|
#|
#| def filtrer_fonction(table, fonction):
#|     """Garde les lignes pour lesquelles la fonction renvoie vrai."""
#|     _verifier_table(table)
#|     resultat = []
#|     pour ligne dans table:
#|         si fonction(ligne):
#|             resultat.ajouter(ligne)
#|     retourner resultat
#|
#|
#| def trier_par(table, colonne, inverse=Faux):
#|     """Renvoie les lignes triées selon une colonne."""
#|     _verifier_table(table)
#|     _verifier_colonne(table, colonne)
#|     retourner trier(table, key=lambda ligne: ligne.obtenir(colonne, Rien), inverse=inverse)
#|
#|
#| def grouper_par(table, colonne):
#|     """Groupe les lignes dans un dictionnaire : valeur de la colonne → lignes."""
#|     _verifier_table(table)
#|     _verifier_colonne(table, colonne)
#|     groupes = {}
#|     pour ligne dans table:
#|         cle = ligne.obtenir(colonne, Rien)
#|         si non (cle dans groupes):
#|             groupes[cle] = []
#|         groupes[cle].ajouter(ligne)
#|     retourner groupes
#|
#|
#| def compter_valeurs(table, colonne):
#|     """Compte les occurrences de chaque valeur d'une colonne."""
#|     _verifier_table(table)
#|     _verifier_colonne(table, colonne)
#|     comptes = {}
#|     pour ligne dans table:
#|         cle = ligne.obtenir(colonne, Rien)
#|         si cle dans comptes:
#|             comptes[cle] += 1
#|         sinon:
#|             comptes[cle] = 1
#|     retourner comptes
#|
#|
#| def unique(table, colonne):
#|     """Renvoie les valeurs distinctes d'une colonne, dans leur ordre d'apparition."""
#|     _verifier_table(table)
#|     _verifier_colonne(table, colonne)
#|     vues = []
#|     pour ligne dans table:
#|         valeur = ligne.obtenir(colonne, Rien)
#|         si non (valeur dans vues):
#|             vues.ajouter(valeur)
#|     retourner vues
#|
#|
#| def _valeurs_numeriques(table, colonne):
#|     _verifier_table(table)
#|     _verifier_colonne(table, colonne)
#|     valeurs = []
#|     pour ligne dans table:
#|         valeur = ligne.obtenir(colonne, Rien)
#|         si non _est_nombre(valeur):
#|             lever ErreurValeur("la colonne « " + chaine(colonne) + " » contient une valeur non numérique : " + chaine(valeur))
#|         valeurs.ajouter(valeur)
#|     retourner valeurs
#|
#|
#| def somme_colonne(table, colonne):
#|     """Somme les valeurs numériques d'une colonne."""
#|     retourner somme(_valeurs_numeriques(table, colonne))
#|
#|
#| def moyenne_colonne(table, colonne):
#|     """Moyenne les valeurs numériques d'une colonne."""
#|     valeurs = _valeurs_numeriques(table, colonne)
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("colonne vide : moyenne impossible")
#|     retourner somme(valeurs) / longueur(valeurs)
#|
#|
#| def minimum_colonne(table, colonne):
#|     """Renvoie la plus petite valeur numérique d'une colonne."""
#|     valeurs = _valeurs_numeriques(table, colonne)
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("colonne vide : minimum impossible")
#|     retourner minimum(valeurs)
#|
#|
#| def maximum_colonne(table, colonne):
#|     """Renvoie la plus grande valeur numérique d'une colonne."""
#|     valeurs = _valeurs_numeriques(table, colonne)
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("colonne vide : maximum impossible")
#|     retourner maximum(valeurs)
#|
#|
#| def resumer(table, colonne, operation="somme"):
#|     """Agrège une colonne : somme, moyenne, minimum, maximum ou nombre."""
#|     si operation == "nombre":
#|         _verifier_table(table)
#|         _verifier_colonne(table, colonne)
#|         retourner longueur(table)
#|     valeurs = _valeurs_numeriques(table, colonne)
#|     si operation == "somme":
#|         retourner somme(valeurs)
#|     si operation == "moyenne":
#|         si longueur(valeurs) == 0:
#|             lever ErreurValeur("colonne vide : moyenne impossible")
#|         retourner somme(valeurs) / longueur(valeurs)
#|     si operation == "minimum":
#|         si longueur(valeurs) == 0:
#|             lever ErreurValeur("colonne vide : minimum impossible")
#|         retourner minimum(valeurs)
#|     si operation == "maximum":
#|         si longueur(valeurs) == 0:
#|             lever ErreurValeur("colonne vide : maximum impossible")
#|         retourner maximum(valeurs)
#|     lever ErreurValeur("opération inconnue : « " + chaine(operation) + " » (somme, moyenne, minimum, maximum, nombre)")
#|
#|
#| def resumer_groupe(table, cle, colonne, operation="somme"):
#|     """Groupe selon une colonne puis agrège une autre colonne."""
#|     groupes = grouper_par(table, cle)
#|     resultat = {}
#|     pour valeur in groupes.cles():
#|         resultat[valeur] = resumer(groupes[valeur], colonne, operation)
#|     retourner resultat
#|
#|
#| def statistiques(table, colonne):
#|     """Renvoie un dictionnaire de statistiques pour une colonne numérique."""
#|     valeurs = _valeurs_numeriques(table, colonne)
#|     si longueur(valeurs) == 0:
#|         lever ErreurValeur("colonne vide : statistiques impossibles")
#|     total = somme(valeurs)
#|     retourner {
#|         "nombre": longueur(valeurs),
#|         "somme": total,
#|         "moyenne": total / longueur(valeurs),
#|         "minimum": minimum(valeurs),
#|         "maximum": maximum(valeurs)
#|     }
#|
#|
#| def joindre(gauche, droite, cle, suffixe="_droite"):
#|     """Joint deux tableaux sur une colonne commune (jointure interne)."""
#|     _verifier_table(gauche)
#|     _verifier_table(droite)
#|     _verifier_colonne(gauche, cle)
#|     _verifier_colonne(droite, cle)
#|     index = {}
#|     pour ligne dans droite:
#|         valeur = ligne.obtenir(cle, Rien)
#|         si non (valeur dans index):
#|             index[valeur] = []
#|         index[valeur].ajouter(ligne)
#|     resultat = []
#|     pour g dans gauche:
#|         valeur = g.obtenir(cle, Rien)
#|         si non (valeur dans index):
#|             continuer
#|         pour d dans index[valeur]:
#|             fusion = g.copier()
#|             pour nom dans d.cles():
#|                 si nom == cle:
#|                     continuer
#|                 cible = nom
#|                 si cible dans fusion:
#|                     cible = nom + suffixe
#|                     tantque cible dans fusion:
#|                         cible = cible + suffixe
#|                 fusion[cible] = d[nom]
#|             resultat.ajouter(fusion)
#|     retourner resultat
#|
#|
#| def _agreger_valeurs(valeurs, operation):
#|     si operation == "nombre":
#|         retourner longueur(valeurs)
#|     nombres = []
#|     pour valeur dans valeurs:
#|         si non _est_nombre(valeur):
#|             lever ErreurValeur("valeur non numérique pour l'agrégation : " + chaine(valeur))
#|         nombres.ajouter(valeur)
#|     si operation == "somme":
#|         retourner somme(nombres)
#|     si operation == "moyenne":
#|         retourner somme(nombres) / longueur(nombres)
#|     si operation == "minimum":
#|         retourner minimum(nombres)
#|     si operation == "maximum":
#|         retourner maximum(nombres)
#|     lever ErreurValeur("opération inconnue : « " + chaine(operation) + " » (somme, moyenne, minimum, maximum, nombre)")
#|
#|
#| def pivoter(table, cle_ligne, cle_colonne, cle_valeur=Rien, operation=Rien):
#|     """Tableau croisé : une ligne par valeur de cle_ligne, une colonne par valeur de cle_colonne."""
#|     _verifier_table(table)
#|     _verifier_colonne(table, cle_ligne)
#|     _verifier_colonne(table, cle_colonne)
#|     si cle_valeur != Rien:
#|         _verifier_colonne(table, cle_valeur)
#|     si operation == Rien:
#|         si cle_valeur == Rien:
#|             operation = "nombre"
#|         sinon:
#|             operation = "somme"
#|     si non (operation dans ["somme", "moyenne", "minimum", "maximum", "nombre"]):
#|         lever ErreurValeur("opération inconnue : « " + chaine(operation) + " » (somme, moyenne, minimum, maximum, nombre)")
#|     lignes_vues = []
#|     colonnes_vues = []
#|     cellules = {}
#|     pour ligne dans table:
#|         valeur_ligne = ligne.obtenir(cle_ligne, Rien)
#|         valeur_colonne = ligne.obtenir(cle_colonne, Rien)
#|         si non (valeur_ligne dans lignes_vues):
#|             lignes_vues.ajouter(valeur_ligne)
#|         si non (valeur_colonne dans colonnes_vues):
#|             colonnes_vues.ajouter(valeur_colonne)
#|         cle_cellule = (valeur_ligne, valeur_colonne)
#|         si non (cle_cellule dans cellules):
#|             cellules[cle_cellule] = []
#|         si cle_valeur == Rien:
#|             cellules[cle_cellule].ajouter(Vrai)
#|         sinon:
#|             cellules[cle_cellule].ajouter(ligne.obtenir(cle_valeur, Rien))
#|     resultat = []
#|     pour valeur_ligne dans lignes_vues:
#|         nouvelle = {cle_ligne: valeur_ligne}
#|         pour valeur_colonne dans colonnes_vues:
#|             valeurs = cellules.obtenir((valeur_ligne, valeur_colonne), [])
#|             si longueur(valeurs) == 0:
#|                 si operation == "somme" ou operation == "nombre":
#|                     nouvelle[chaine(valeur_colonne)] = 0
#|                 sinon:
#|                     nouvelle[chaine(valeur_colonne)] = Rien
#|             sinon:
#|                 nouvelle[chaine(valeur_colonne)] = _agreger_valeurs(valeurs, operation)
#|         resultat.ajouter(nouvelle)
#|     retourner resultat
#|
#|
#| def formater(table, colonnes_choisies=Rien):
#|     """Formate un tableau en texte aligné avec en-tête."""
#|     _verifier_table(table)
#|     disponibles = colonnes(table)
#|     si colonnes_choisies == Rien:
#|         choisies = disponibles
#|     sinon:
#|         choisies = colonnes_choisies
#|     pour nom dans choisies:
#|         si non (nom dans disponibles):
#|             lever ErreurValeur("colonne inconnue : « " + chaine(nom) + " »")
#|     si longueur(choisies) == 0:
#|         retourner ""
#|     largeurs = []
#|     pour nom dans choisies:
#|         largeur = longueur(chaine(nom))
#|         pour ligne dans table:
#|             texte = _texte_cellule(ligne.obtenir(nom, Rien))
#|             si longueur(texte) > largeur:
#|                 largeur = longueur(texte)
#|         largeurs.ajouter(largeur)
#|     entete = []
#|     separateur = []
#|     pour i dans intervalle(longueur(choisies)):
#|         entete.ajouter(chaine(choisies[i]).aligner_gauche(largeurs[i]))
#|         separateur.ajouter("-" * largeurs[i])
#|     lignes_texte = [" | ".joindre(entete), "-+-".joindre(separateur)]
#|     pour ligne dans table:
#|         cellules = []
#|         pour i dans intervalle(longueur(choisies)):
#|             texte = _texte_cellule(ligne.obtenir(choisies[i], Rien))
#|             cellules.ajouter(texte.aligner_gauche(largeurs[i]))
#|         lignes_texte.ajouter(" | ".joindre(cellules))
#|     retourner "\n".joindre(lignes_texte)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
