#@@FRYFRI:PAQUET couleurs_terminal@@
# ==========================================================================
# FRYFRI — paquet « couleurs_terminal »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/couleurs_terminal/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer couleurs_terminal » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_couleurs_terminal():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "couleurs_terminal")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "couleurs_terminal.fy")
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

installer_couleurs_terminal()
afficher("Paquet « couleurs_terminal » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER couleurs_terminal.fy@@
#| """Paquet couleurs_terminal : colorer du texte pour le terminal (ANSI).
#|
#| Inspiré de colorama, écrit en Frython pur. Les fonctions renvoient des chaînes
#| contenant les codes d'échappement ANSI ; elles n'écrivent rien elles-mêmes.
#| Le paramètre « actif » permet de désactiver facilement les couleurs.
#|
#| Utilisation :
#|     importer couleurs_terminal
#|     afficher(couleurs_terminal.couleur("Succès", "vert"))
#| """
#|
#| _ECHAPPEMENT = caractere(27)
#|
#| _COULEURS = {
#|     "noir": 30,
#|     "rouge": 31,
#|     "vert": 32,
#|     "jaune": 33,
#|     "bleu": 34,
#|     "magenta": 35,
#|     "cyan": 36,
#|     "blanc": 37,
#|     "gris": 90,
#|     "rouge_vif": 91,
#|     "vert_vif": 92,
#|     "jaune_vif": 93,
#|     "bleu_vif": 94,
#|     "magenta_vif": 95,
#|     "cyan_vif": 96,
#|     "blanc_vif": 97
#| }
#|
#| _FONDS = {
#|     "noir": 40,
#|     "rouge": 41,
#|     "vert": 42,
#|     "jaune": 43,
#|     "bleu": 44,
#|     "magenta": 45,
#|     "cyan": 46,
#|     "blanc": 47,
#|     "gris": 100,
#|     "rouge_vif": 101,
#|     "vert_vif": 102,
#|     "jaune_vif": 103,
#|     "bleu_vif": 104,
#|     "magenta_vif": 105,
#|     "cyan_vif": 106,
#|     "blanc_vif": 107
#| }
#|
#| _STYLES = {
#|     "gras": 1,
#|     "attenue": 2,
#|     "italique": 3,
#|     "souligne": 4,
#|     "clignotant": 5,
#|     "inverse": 7,
#|     "cache": 8,
#|     "barre": 9
#| }
#|
#|
#| def _sequence(code):
#|     retourner _ECHAPPEMENT + "[" + chaine(code) + "m"
#|
#|
#| def _chercher_code(nom, table, categorie):
#|     si type(nom) != type(""):
#|         lever ErreurType("le nom de " + categorie + " doit être une chaîne")
#|     cle = nom.minuscule()
#|     si cle dans table:
#|         retourner table[cle]
#|     lever ErreurValeur(categorie + " inconnue : « " + nom + " »")
#|
#|
#| def code_couleur(nom):
#|     """Renvoie la séquence ANSI qui active une couleur de texte."""
#|     retourner _sequence(_chercher_code(nom, _COULEURS, "couleur"))
#|
#|
#| def code_fond(nom):
#|     """Renvoie la séquence ANSI qui active une couleur de fond."""
#|     retourner _sequence(_chercher_code(nom, _FONDS, "couleur de fond"))
#|
#|
#| def code_style(nom):
#|     """Renvoie la séquence ANSI qui active un style (gras, italique...)."""
#|     retourner _sequence(_chercher_code(nom, _STYLES, "style"))
#|
#|
#| def retablir():
#|     """Renvoie la séquence ANSI qui remet le style du terminal à zéro."""
#|     retourner _sequence(0)
#|
#|
#| def depouiller(texte):
#|     """Retire toutes les séquences ANSI d'un texte."""
#|     resultat = []
#|     i = 0
#|     n = longueur(texte)
#|     tantque i < n:
#|         c = texte[i]
#|         si c == _ECHAPPEMENT:
#|             i += 1
#|             tantque i < n et texte[i] != "m":
#|                 i += 1
#|             i += 1
#|             continuer
#|         resultat.ajouter(c)
#|         i += 1
#|     retourner "".joindre(resultat)
#|
#|
#| def colorer(texte, couleur=Rien, fond=Rien, styles=Rien, actif=Vrai):
#|     """Colorer un texte avec une couleur, un fond et/ou des styles ANSI."""
#|     si non actif:
#|         retourner chaine(texte)
#|     morceaux = [_sequence(_chercher_code(couleur, _COULEURS, "couleur"))] si couleur != Rien sinon []
#|     si fond != Rien:
#|         morceaux.ajouter(_sequence(_chercher_code(fond, _FONDS, "couleur de fond")))
#|     si styles != Rien:
#|         si type(styles) == type(""):
#|             morceaux.ajouter(code_style(styles))
#|         sinonsi type(styles) == type([]):
#|             pour style dans styles:
#|                 morceaux.ajouter(code_style(style))
#|         sinon:
#|             lever ErreurType("styles attend une chaîne ou une liste de chaînes")
#|     retourner "".joindre(morceaux) + chaine(texte) + retablir()
#|
#|
#| def couleur(texte, nom, actif=Vrai):
#|     """Raccourci : colorer le texte avec une couleur de premier plan."""
#|     retourner colorer(texte, nom, Rien, Rien, actif)
#|
#|
#| def fond(texte, nom, actif=Vrai):
#|     """Raccourci : colorer le texte avec une couleur de fond."""
#|     retourner colorer(texte, Rien, nom, Rien, actif)
#|
#|
#| def gras(texte, actif=Vrai):
#|     """Rend un texte en gras."""
#|     retourner colorer(texte, Rien, Rien, "gras", actif)
#|
#|
#| def attenue(texte, actif=Vrai):
#|     """Rend un texte atténué (grisé)."""
#|     retourner colorer(texte, Rien, Rien, "attenue", actif)
#|
#|
#| def italique(texte, actif=Vrai):
#|     """Rend un texte en italique."""
#|     retourner colorer(texte, Rien, Rien, "italique", actif)
#|
#|
#| def souligne(texte, actif=Vrai):
#|     """Souligne un texte."""
#|     retourner colorer(texte, Rien, Rien, "souligne", actif)
#|
#|
#| def inverse(texte, actif=Vrai):
#|     """Inverse les couleurs de premier plan et de fond."""
#|     retourner colorer(texte, Rien, Rien, "inverse", actif)
#|
#|
#| def barre(texte, actif=Vrai):
#|     """Barre un texte."""
#|     retourner colorer(texte, Rien, Rien, "barre", actif)
#|
#|
#| def nuances():
#|     """Renvoie la liste des noms de couleurs disponibles."""
#|     retourner liste(_COULEURS.cles())
#|
#|
#| def styles_disponibles():
#|     """Renvoie la liste des noms de styles disponibles."""
#|     retourner liste(_STYLES.cles())
#|
#|
#| def bandeau(texte, nom_couleur="blanc", nom_fond="bleu", largeur=0):
#|     """Produit un bandeau coloré, éventuellement centré sur une largeur donnée."""
#|     contenu = chaine(texte)
#|     si largeur > longueur(contenu):
#|         contenu = contenu.centrer(largeur)
#|     retourner colorer(contenu, nom_couleur, nom_fond, "gras")
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
