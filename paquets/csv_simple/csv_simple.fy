#@@FRYFRI:PAQUET csv_simple@@
# ==========================================================================
# FRYFRI — paquet « csv_simple »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/csv_simple/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer csv_simple » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_csv_simple():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "csv_simple")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "csv_simple.fy")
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

installer_csv_simple()
afficher("Paquet « csv_simple » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER csv_simple.fy@@
#| """Paquet csv_simple : lecture et écriture de CSV simples sans dépendance externe.
#|
#| Gère les champs entre guillemets, les guillemets doublés et les séparateurs personnalisés.
#|
#| Utilisation :
#|     importer csv_simple
#|     lignes = csv_simple.analyser_texte("nom,age\\nAlice,30\\nBob,25\\n")
#|     afficher(lignes[0]["nom"])
#| """
#|
#|
#|
#| def echapper_champ(valeur, separateur=","):
#|     """Échappe un champ CSV si nécessaire."""
#|     texte = chaine(valeur)
#|     si '"' dans texte ou separateur dans texte ou "\n" dans texte:
#|         retourner '"' + texte.remplacer('"', '""') + '"'
#|     retourner texte
#|
#|
#| def decouper_ligne(ligne, separateur=","):
#|     """Découpe une ligne CSV en tenant compte des guillemets."""
#|     champs = []
#|     courant = ""
#|     entre_guillemets = Faux
#|     i = 0
#|     n = longueur(ligne)
#|     tantque i < n:
#|         c = ligne[i]
#|         si entre_guillemets:
#|             si c == '"':
#|                 si i + 1 < n et ligne[i + 1] == '"':
#|                     courant += '"'
#|                     i += 1
#|                 sinon:
#|                     entre_guillemets = Faux
#|             sinon:
#|                 courant += c
#|         sinon:
#|             si c == '"':
#|                 entre_guillemets = Vrai
#|             sinonsi c == separateur:
#|                 champs.ajouter(courant)
#|                 courant = ""
#|             sinon:
#|                 courant += c
#|         i += 1
#|     champs.ajouter(courant)
#|     retourner champs
#|
#|
#| def analyser_texte(texte, separateur=",", entetes=Vrai):
#|     """Analyse un texte CSV ; renvoie une liste de dictionnaires ou de listes."""
#|     lignes = [l.remplacer("\r", "") pour l in texte.diviser("\n") if l.supprimer_espaces() != ""]
#|     si longueur(lignes) == 0:
#|         retourner []
#|     si non entetes:
#|         retourner [decouper_ligne(l, separateur) pour l in lignes]
#|     noms = decouper_ligne(lignes[0], separateur)
#|     resultats = []
#|     pour i dans intervalle(1, longueur(lignes)):
#|         valeurs = decouper_ligne(lignes[i], separateur)
#|         ligne = {}
#|         pour j dans intervalle(longueur(noms)):
#|             si j < longueur(valeurs):
#|                 ligne[noms[j]] = valeurs[j]
#|             sinon:
#|                 ligne[noms[j]] = ""
#|         resultats.ajouter(ligne)
#|     retourner resultats
#|
#|
#| def vers_csv(lignes, separateur=","):
#|     """Transforme une liste de listes en texte CSV."""
#|     si longueur(lignes) == 0:
#|         retourner ""
#|     sorties = []
#|     pour ligne dans lignes:
#|         champs = [echapper_champ(v, separateur) pour v dans ligne]
#|         sorties.ajouter(separateur.joindre(champs))
#|     retourner "\n".joindre(sorties)
#|
#|
#| def dicts_vers_csv(dictionnaires, colonnes=Rien, separateur=","):
#|     """Transforme une liste de dictionnaires en texte CSV avec en-tête."""
#|     si longueur(dictionnaires) == 0:
#|         retourner ""
#|     si colonnes == Rien:
#|         colonnes = liste(dictionnaires[0].cles())
#|     lignes = [colonnes]
#|     pour d dans dictionnaires:
#|         lignes.ajouter([d.obtenir(c, "") pour c dans colonnes])
#|     retourner vers_csv(lignes, separateur)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
