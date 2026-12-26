#@@FRYFRI:PAQUET affichage_joli@@
# ==========================================================================
# FRYFRI — paquet « affichage_joli »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/affichage_joli/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer affichage_joli » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_affichage_joli():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "affichage_joli")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "affichage_joli.fy")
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

installer_affichage_joli()
afficher("Paquet « affichage_joli » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER affichage_joli.fy@@
#| """Paquet affichage_joli : affichage indenté des structures imbriquées.
#|
#| Inspiré de pprint. Les structures courtes restent sur une ligne ; les
#| structures longues sont coupées proprement selon une largeur cible. Le rendu
#| est déterministe, avec clés triées en option.
#|
#| Utilisation :
#|     importer affichage_joli
#|     afficher(affichage_joli.joli({"nom": "Frython", "versions": [3, 5, 0]}))
#| """
#|
#|
#| def _est_conteneur(valeur):
#|     t = type(valeur)
#|     retourner t == type([]) ou t == type(()) ou t == type({}) ou t == type(ensemble([]))
#|
#|
#| def _chaine_echappee(texte):
#|     morceaux = ['"']
#|     pour c dans texte:
#|         si c == "\\":
#|             morceaux.ajouter("\\\\")
#|         sinonsi c == '"':
#|             morceaux.ajouter('\\"')
#|         sinonsi c == "\n":
#|             morceaux.ajouter("\\n")
#|         sinonsi c == "\t":
#|             morceaux.ajouter("\\t")
#|         sinonsi c == "\r":
#|             morceaux.ajouter("\\r")
#|         sinon:
#|             morceaux.ajouter(c)
#|     morceaux.ajouter('"')
#|     retourner "".joindre(morceaux)
#|
#|
#| def _scalaire(valeur):
#|     t = type(valeur)
#|     si t == type(""):
#|         retourner _chaine_echappee(valeur)
#|     si valeur == Rien:
#|         retourner "Rien"
#|     si t == type(Vrai):
#|         si valeur:
#|             retourner "Vrai"
#|         retourner "Faux"
#|     si t == type(0) ou t == type(0.0):
#|         retourner chaine(valeur)
#|     retourner representation(valeur)
#|
#|
#| def _compact(valeur, profondeur=Rien, trier_cles=Faux, niveau=0):
#|     si non _est_conteneur(valeur):
#|         retourner _scalaire(valeur)
#|     t = type(valeur)
#|     si profondeur != Rien et niveau >= profondeur:
#|         si t == type({}):
#|             retourner "{...}"
#|         si t == type(()):
#|             retourner "(...)"
#|         si t == type([]):
#|             retourner "[...]"
#|         retourner "{...}"
#|     si t == type([]) ou t == type(()):
#|         morceaux = []
#|         pour element dans valeur:
#|             morceaux.ajouter(_compact(element, profondeur, trier_cles, niveau + 1))
#|         interieur = ", ".joindre(morceaux)
#|         si t == type(()):
#|             si longueur(valeur) == 1:
#|                 retourner "(" + interieur + ",)"
#|             retourner "(" + interieur + ")"
#|         retourner "[" + interieur + "]"
#|     si t == type({}):
#|         cles = valeur.cles()
#|         si trier_cles:
#|             cles = trier(cles, key=lambda c: chaine(c))
#|         morceaux = []
#|         pour cle dans cles:
#|             morceaux.ajouter(_compact(cle, profondeur, trier_cles, niveau + 1) + ": " + _compact(valeur[cle], profondeur, trier_cles, niveau + 1))
#|         retourner "{" + ", ".joindre(morceaux) + "}"
#|     elements = liste(valeur)
#|     elements = trier(elements, key=lambda x: chaine(x))
#|     morceaux = []
#|     pour element dans elements:
#|         morceaux.ajouter(_compact(element, profondeur, trier_cles, niveau + 1))
#|     retourner "{" + ", ".joindre(morceaux) + "}"
#|
#|
#| def _joli(valeur, largeur, retrait, profondeur, trier_cles, compact, niveau):
#|     prefixe = " ".joindre([])
#|     pour i dans intervalle(niveau * retrait):
#|         prefixe += " "
#|     si non _est_conteneur(valeur):
#|         retourner prefixe + _scalaire(valeur)
#|     t = type(valeur)
#|     essai = _compact(valeur, profondeur, trier_cles, niveau)
#|     si compact ou longueur(prefixe) + longueur(essai) <= largeur:
#|         retourner prefixe + essai
#|     si t == type([]) ou t == type(()):
#|         ouvrant = "["
#|         fermant = "]"
#|         si t == type(()):
#|             ouvrant = "("
#|             fermant = ")"
#|         si longueur(valeur) == 0:
#|             retourner prefixe + ouvrant + fermant
#|         lignes = [prefixe + ouvrant]
#|         pour element dans valeur:
#|             lignes.ajouter(_joli(element, largeur, retrait, profondeur, trier_cles, compact, niveau + 1) + ",")
#|         lignes.ajouter(prefixe + fermant)
#|         retourner "\n".joindre(lignes)
#|     si t == type({}):
#|         cles = valeur.cles()
#|         si trier_cles:
#|             cles = trier(cles, key=lambda c: chaine(c))
#|         si longueur(cles) == 0:
#|             retourner prefixe + "{}"
#|         lignes = [prefixe + "{"]
#|         sous_prefixe = prefixe + " " * retrait
#|         pour cle dans cles:
#|             ktxt = _compact(cle, profondeur, trier_cles, niveau + 1)
#|             val = valeur[cle]
#|             vtxt = _compact(val, profondeur, trier_cles, niveau + 1)
#|             si compact ou longueur(sous_prefixe) + longueur(ktxt) + 2 + longueur(vtxt) + 1 <= largeur:
#|                 lignes.ajouter(sous_prefixe + ktxt + ": " + vtxt + ",")
#|             sinon:
#|                 lignes.ajouter(sous_prefixe + ktxt + ":")
#|                 lignes.ajouter(_joli(val, largeur, retrait, profondeur, trier_cles, compact, niveau + 1) + ",")
#|         lignes.ajouter(prefixe + "}")
#|         retourner "\n".joindre(lignes)
#|     elements = trier(liste(valeur), key=lambda x: chaine(x))
#|     si longueur(elements) == 0:
#|         retourner prefixe + "set()"
#|     lignes = [prefixe + "{"]
#|     pour element dans elements:
#|         lignes.ajouter(_joli(element, largeur, retrait, profondeur, trier_cles, compact, niveau + 1) + ",")
#|     lignes.ajouter(prefixe + "}")
#|     retourner "\n".joindre(lignes)
#|
#|
#| def joli(valeur, largeur=80, retrait=2, profondeur=Rien, trier_cles=Faux, compact=Faux):
#|     """Formate une valeur en texte lisible, sur plusieurs lignes si besoin."""
#|     si type(largeur) != type(0) or largeur < 10:
#|         lever ErreurValeur("largeur doit être un entier supérieur ou égal à 10")
#|     si type(retrait) != type(0) ou retrait < 1:
#|         lever ErreurValeur("retrait doit être un entier strictement positif")
#|     si profondeur != Rien:
#|         si type(profondeur) != type(0) ou profondeur < 0:
#|             lever ErreurValeur("profondeur doit être un entier positif ou nul")
#|     retourner _joli(valeur, largeur, retrait, profondeur, trier_cles, compact, 0)
#|
#|
#| def formater(valeur, **options):
#|     """Alias de joli avec options nommées."""
#|     retourner joli(
#|         valeur,
#|         options.obtenir("largeur", 80),
#|         options.obtenir("retrait", 2),
#|         options.obtenir("profondeur", Rien),
#|         options.obtenir("trier_cles", Faux),
#|         options.obtenir("compact", Faux),
#|     )
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
