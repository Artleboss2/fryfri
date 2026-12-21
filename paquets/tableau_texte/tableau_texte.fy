#@@FRYFRI:PAQUET tableau_texte@@
# ==========================================================================
# FRYFRI — paquet « tableau_texte »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/tableau_texte/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer tableau_texte » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_tableau_texte():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "tableau_texte")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "tableau_texte.fy")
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

installer_tableau_texte()
afficher("Paquet « tableau_texte » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER tableau_texte.fy@@
#| """Paquet tableau_texte : afficher des tableaux alignés en texte.
#|
#| Inspiré de tabulate, écrit en Frython pur. Gère les listes de listes et les
#| listes de dictionnaires, avec plusieurs styles de bordures et l'alignement
#| par colonne.
#|
#| Utilisation :
#|     importer tableau_texte
#|     afficher(tableau_texte.formater([["nom", "age"], ["Alice", 30]], entetes=Vrai))
#| """
#|
#|
#| def _texte_cellule(valeur):
#|     si valeur == Rien:
#|         retourner ""
#|     si type(valeur) == type(Vrai):
#|         si valeur:
#|             retourner "Vrai"
#|         retourner "Faux"
#|     retourner chaine(valeur)
#|
#|
#| def _normaliser(lignes, entetes=Rien):
#|     si type(lignes) != type([]):
#|         lever ErreurType("les lignes doivent être une liste")
#|     si longueur(lignes) == 0:
#|         si type(entetes) == type([]):
#|             retourner {"entetes": [_texte_cellule(x) pour x dans entetes], "lignes": []}
#|         retourner {"entetes": [], "lignes": []}
#|     premier = lignes[0]
#|     si type(premier) == type({}):
#|         colonnes = []
#|         si type(entetes) == type([]):
#|             colonnes = [_texte_cellule(x) pour x dans entetes]
#|         sinon:
#|             colonnes = [_texte_cellule(x) for x in premier.cles()]
#|         resultat = []
#|         pour ligne dans lignes:
#|             si type(ligne) != type({}):
#|                 lever ErreurType("toutes les lignes doivent être des dictionnaires")
#|             cellules = []
#|             pour colonne dans colonnes:
#|                 cellules.ajouter(_texte_cellule(ligne.obtenir(colonne, "")))
#|             resultat.ajouter(cellules)
#|         retourner {"entetes": colonnes, "lignes": resultat}
#|     rangees = []
#|     pour ligne dans lignes:
#|         si type(ligne) == type([]):
#|             rangees.ajouter([_texte_cellule(x) pour x dans ligne])
#|         sinon:
#|             lever ErreurType("chaque ligne doit être une liste ou un dictionnaire")
#|     si type(entetes) == type(Vrai) et entetes:
#|         retourner {"entetes": rangees[0], "lignes": rangees[1:]}
#|     si type(entetes) == type([]):
#|         retourner {"entetes": [_texte_cellule(x) pour x dans entetes], "lignes": rangees}
#|     retourner {"entetes": [], "lignes": rangees}
#|
#|
#| def _largeurs(tableau):
#|     entetes = tableau["entetes"]
#|     lignes = tableau["lignes"]
#|     nombre = longueur(entetes)
#|     pour ligne dans lignes:
#|         si longueur(ligne) > nombre:
#|             nombre = longueur(ligne)
#|     largeurs = []
#|     pour j dans intervalle(nombre):
#|         largeur = 0
#|         si j < longueur(entetes):
#|             largeur = longueur(entetes[j])
#|         pour ligne dans lignes:
#|             si j < longueur(ligne) et longueur(ligne[j]) > largeur:
#|                 largeur = longueur(ligne[j])
#|         largeurs.ajouter(largeur)
#|     retourner largeurs
#|
#|
#| def largeurs_colonnes(lignes, entetes=Rien):
#|     """Renvoie la largeur maximale en caractères de chaque colonne."""
#|     retourner _largeurs(_normaliser(lignes, entetes))
#|
#|
#| def _alignement_pour(alignements, j, nombre):
#|     choix = "gauche"
#|     si type(alignements) == type(""):
#|         choix = alignements
#|     sinonsi type(alignements) == type([]):
#|         si j < longueur(alignements):
#|             choix = alignements[j]
#|     si choix != "gauche" et choix != "droite" et choix != "centre":
#|         lever ErreurValeur("alignement inconnu : « " + chaine(choix) + " » (gauche, droite ou centre)")
#|     retourner choix
#|
#|
#| def _aligner(texte, largeur, alignement):
#|     si alignement == "droite":
#|         retourner texte.aligner_droite(largeur)
#|     si alignement == "centre":
#|         retourner texte.centrer(largeur)
#|     retourner texte.aligner_gauche(largeur)
#|
#|
#| def _cellules(ligne, largeurs, alignements):
#|     resultat = []
#|     pour j dans intervalle(longueur(largeurs)):
#|         contenu = ""
#|         si j < longueur(ligne):
#|             contenu = ligne[j]
#|         alignement = _alignement_pour(alignements, j, longueur(largeurs))
#|         resultat.ajouter(_aligner(contenu, largeurs[j], alignement))
#|     retourner resultat
#|
#|
#| def _ligne_unicode(cellules):
#|     retourner "│ " + " │ ".joindre(cellules) + " │"
#|
#|
#| def _ligne_simple(cellules):
#|     retourner "| " + " | ".joindre(cellules) + " |"
#|
#|
#| def _separateur(largeurs, gauche, milieu, droite, caractere):
#|     morceaux = []
#|     pour largeur dans largeurs:
#|         morceaux.ajouter(caractere * (largeur + 2))
#|     retourner gauche + milieu.joindre(morceaux) + droite
#|
#|
#| def _style_unicode(tableau, largeurs, alignements):
#|     entetes = tableau["entetes"]
#|     lignes = tableau["lignes"]
#|     if longueur(largeurs) == 0:
#|         retourner ""
#|     sortie = []
#|     sortie.ajouter(_separateur(largeurs, "┌", "┬", "┐", "─"))
#|     si longueur(entetes) > 0:
#|         sortie.ajouter(_ligne_unicode(_cellules(entetes, largeurs, alignements)))
#|         si longueur(lignes) > 0:
#|             sortie.ajouter(_separateur(largeurs, "├", "┼", "┤", "─"))
#|     pour ligne dans lignes:
#|         sortie.ajouter(_ligne_unicode(_cellules(ligne, largeurs, alignements)))
#|     sortie.ajouter(_separateur(largeurs, "└", "┴", "┘", "─"))
#|     retourner "\n".joindre(sortie)
#|
#|
#| def _style_simple(tableau, largeurs, alignements):
#|     entetes = tableau["entetes"]
#|     lignes = tableau["lignes"]
#|     if longueur(largeurs) == 0:
#|         retourner ""
#|     sortie = []
#|     sortie.ajouter(_separateur(largeurs, "+", "+", "+", "-"))
#|     si longueur(entetes) > 0:
#|         sortie.ajouter(_ligne_simple(_cellules(entetes, largeurs, alignements)))
#|         sortie.ajouter(_separateur(largeurs, "+", "+", "+", "-"))
#|     pour ligne dans lignes:
#|         sortie.ajouter(_ligne_simple(_cellules(ligne, largeurs, alignements)))
#|     sortie.ajouter(_separateur(largeurs, "+", "+", "+", "-"))
#|     retourner "\n".joindre(sortie)
#|
#|
#| def _style_compact(tableau, largeurs, alignements):
#|     entetes = tableau["entetes"]
#|     lignes = tableau["lignes"]
#|     if longueur(largeurs) == 0:
#|         retourner ""
#|     sortie = []
#|     si longueur(entetes) > 0:
#|         sortie.ajouter(" | ".joindre(_cellules(entetes, largeurs, alignements)))
#|         tirets = []
#|         pour j dans intervalle(longueur(largeurs)):
#|             tirets.ajouter("-" * largeurs[j])
#|         sortie.ajouter("-+-".joindre(tirets))
#|     pour ligne dans lignes:
#|         sortie.ajouter(" | ".joindre(_cellules(ligne, largeurs, alignements)))
#|     retourner "\n".joindre(sortie)
#|
#|
#| def _cellule_markdown(largeur, alignement):
#|     base = maximum(largeur, 3)
#|     si alignement == "droite":
#|         retourner "-" * (base - 1) + ":"
#|     si alignement == "centre":
#|         si base == 3:
#|             retourner ":-:"
#|         retourner ":" + "-" * (base - 2) + ":"
#|     retourner "-" * base
#|
#|
#| def _style_markdown(tableau, largeurs, alignements):
#|     entetes = tableau["entetes"]
#|     lignes = tableau["lignes"]
#|     if longueur(largeurs) == 0:
#|         retourner ""
#|     if longueur(entetes) == 0:
#|         entetes = []
#|         pour j dans intervalle(longueur(largeurs)):
#|             entetes.ajouter("Colonne " + chaine(j + 1))
#|     sortie = []
#|     sortie.ajouter("| " + " | ".joindre(_cellules(entetes, largeurs, alignements)) + " |")
#|     separateurs = []
#|     pour j dans intervalle(longueur(largeurs)):
#|         separateurs.ajouter(_cellule_markdown(largeurs[j], _alignement_pour(alignements, j, longueur(largeurs))))
#|     sortie.ajouter("| " + " | ".joindre(separateurs) + " |")
#|     pour ligne dans lignes:
#|         sortie.ajouter("| " + " | ".joindre(_cellules(ligne, largeurs, alignements)) + " |")
#|     retourner "\n".joindre(sortie)
#|
#|
#| def formater(lignes, entetes=Rien, bordures="unicode", alignements=Rien):
#|     """Formate un tableau en texte ; bordures : unicode, simple, markdown ou compact."""
#|     style = chaine(bordures).minuscule()
#|     si style == "ascii":
#|         style = "simple"
#|     sinonsi style == "aucune":
#|         style = "compact"
#|     si style != "unicode" et style != "simple" et style != "markdown" et style != "compact":
#|         lever ErreurValeur("style de bordures inconnu : « " + chaine(bordures) + " »")
#|     tableau = _normaliser(lignes, entetes)
#|     largeurs = _largeurs(tableau)
#|     si style == "unicode":
#|         retourner _style_unicode(tableau, largeurs, alignements)
#|     si style == "simple":
#|         retourner _style_simple(tableau, largeurs, alignements)
#|     si style == "markdown":
#|         retourner _style_markdown(tableau, largeurs, alignements)
#|     retourner _style_compact(tableau, largeurs, alignements)
#|
#|
#| def formater_markdown(lignes, entetes=Rien, alignements=Rien):
#|     """Raccourci pour produire un tableau Markdown."""
#|     retourner formater(lignes, entetes, "markdown", alignements)
#|
#|
#| def tronquer_texte(texte, largeur, suffixe="…"):
#|     """Tronque un texte à la largeur donnée en ajoutant un suffixe."""
#|     contenu = chaine(texte)
#|     si largeur <= 0:
#|         retourner ""
#|     si longueur(contenu) <= largeur:
#|         retourner contenu
#|     si longueur(suffixe) >= largeur:
#|         retourner suffixe[:largeur]
#|     retourner contenu[:largeur - longueur(suffixe)] + suffixe
#|
#|
#| def formater_dictionnaire(donnees, bordures="unicode", alignements=Rien):
#|     """Formate un dictionnaire de clés/valeurs en tableau à deux colonnes."""
#|     lignes = []
#|     pour cle dans donnees.cles():
#|         lignes.ajouter([chaine(cle), donnees[cle]])
#|     retourner formater(lignes, ["Clé", "Valeur"], bordures, alignements)
#|
#|
#| def extraire_colonnes(lignes, entetes, colonnes):
#|     """Extrait certaines colonnes d'un tableau (noms ou indices)."""
#|     tableau = _normaliser(lignes, entetes)
#|     noms = tableau["entetes"]
#|     indices = []
#|     pour colonne dans colonnes:
#|         si type(colonne) == type(0):
#|             indices.ajouter(colonne)
#|         sinon:
#|             indice = -1
#|             pour j dans intervalle(longueur(noms)):
#|                 si noms[j] == chaine(colonne):
#|                     indice = j
#|                     casser
#|             si indice < 0:
#|                 lever ErreurValeur("colonne introuvable : « " + chaine(colonne) + " »")
#|             indices.ajouter(indice)
#|     nouveaux_entetes = []
#|     pour indice dans indices:
#|         nouveaux_entetes.ajouter(noms[indice] si indice < longueur(noms) sinon "")
#|     nouvelles_lignes = []
#|     pour ligne dans tableau["lignes"]:
#|         extraite = []
#|         pour indice dans indices:
#|             extraite.ajouter(ligne[indice] si indice < longueur(ligne) sinon "")
#|         nouvelles_lignes.ajouter(extraite)
#|     retourner nouvelles_lignes, nouveaux_entetes
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
