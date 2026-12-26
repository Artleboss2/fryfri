#@@FRYFRI:PAQUET journal@@
# ==========================================================================
# FRYFRI — paquet « journal »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/journal/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer journal » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_journal():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "journal")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "journal.fy")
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

installer_journal()
afficher("Paquet « journal » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER journal.fy@@
#| """Paquet journal : journalisation structurée à niveaux en mémoire.
#|
#| Inspiré de logging. Les messages passent par des gestionnaires en mémoire ou
#| des rappels ; aucun accès disque ni réseau n'est utilisé. Les journaux forment une
#| hiérarchie par nom (par exemple « app » et « app.reseau »).
#|
#| Utilisation :
#|     importer journal
#|     j = journal.obtenir("app")
#|     j.information("démarrage", version="3.5")
#| """
#|
#| importer temps
#|
#| DEBUG = 10
#| INFORMATION = 20
#| AVERTISSEMENT = 30
#| ERREUR = 40
#| CRITIQUE = 50
#|
#| _NOMS_NIVEAUX = {
#|     10: "DEBUG",
#|     20: "INFORMATION",
#|     30: "AVERTISSEMENT",
#|     40: "ERREUR",
#|     50: "CRITIQUE",
#| }
#|
#|
#| def nom_niveau(niveau):
#|     retourner _NOMS_NIVEAUX.obtenir(niveau, "NIVEAU " + chaine(niveau))
#|
#|
#| class Enregistrement:
#|     """Un événement journalisé."""
#|
#|     def __init__(soi, nom_journal, niveau, message, champs=Rien, horodatage=Rien):
#|         soi.nom_journal = nom_journal
#|         soi.niveau = niveau
#|         soi.nom_niveau = nom_niveau(niveau)
#|         soi.message = message
#|         soi.champs = {}
#|         si champs != Rien:
#|             pour cle, valeur dans champs.elements():
#|                 soi.champs[cle] = valeur
#|         si horodatage == Rien:
#|             soi.horodatage = temps.temps()
#|         sinon:
#|             soi.horodatage = horodatage
#|
#|     def texte_champs(soi):
#|         si longueur(soi.champs) == 0:
#|             retourner ""
#|         morceaux = []
#|         pour cle dans trier(soi.champs.cles(), key=lambda c: chaine(c)):
#|             morceaux.ajouter(chaine(cle) + "=" + chaine(soi.champs[cle]))
#|         retourner " ".joindre(morceaux)
#|
#|     def __str__(soi):
#|         retourner "[" + soi.nom_niveau + "] " + soi.nom_journal + ": " + soi.message
#|
#|
#| class Formateur:
#|     """Formate un enregistrement avec un modèle texte."""
#|
#|     def __init__(soi, modele="{niveau} {nom} : {message}"):
#|         soi.modele = modele
#|
#|     def formater(soi, enregistrement):
#|         texte = soi.modele
#|         texte = texte.remplacer("{niveau}", enregistrement.nom_niveau)
#|         texte = texte.remplacer("{nom}", enregistrement.nom_journal)
#|         texte = texte.remplacer("{message}", enregistrement.message)
#|         texte = texte.remplacer("{champs}", enregistrement.texte_champs())
#|         texte = texte.remplacer("{temps}", chaine(enregistrement.horodatage))
#|         retourner texte
#|
#|
#| class GestionnaireMemoire:
#|     """Conserve les enregistrements et leurs lignes formatées."""
#|
#|     def __init__(soi, formateur=Rien, niveau=DEBUG):
#|         soi.formateur = formateur
#|         soi.niveau = niveau
#|         soi.enregistrements = []
#|         soi.lignes_formatees = []
#|
#|     def niveau_accepte(soi, niveau):
#|         retourner niveau >= soi.niveau
#|
#|     def emettre(soi, enregistrement):
#|         soi.enregistrements.ajouter(enregistrement)
#|         si soi.formateur != Rien:
#|             soi.lignes_formatees.ajouter(soi.formateur.formater(enregistrement))
#|         sinon:
#|             soi.lignes_formatees.ajouter(chaine(enregistrement))
#|
#|     def lignes(soi):
#|         retourner soi.lignes_formatees.copier()
#|
#|     def vider(soi):
#|         soi.enregistrements = []
#|         soi.lignes_formatees = []
#|
#|
#| class GestionnaireRappel:
#|     """Appelle une fonction pour chaque enregistrement accepté."""
#|
#|     def __init__(soi, rappel, niveau=DEBUG):
#|         si non appelable(rappel):
#|             lever ErreurType("rappel doit être appelable")
#|         soi.rappel = rappel
#|         soi.niveau = niveau
#|
#|     def niveau_accepte(soi, niveau):
#|         retourner niveau >= soi.niveau
#|
#|     def emettre(soi, enregistrement):
#|         soi.rappel(enregistrement)
#|
#|
#| class Journal:
#|     """Journal nommé, avec niveau minimal, gestionnaires et propagation."""
#|
#|     def __init__(soi, nom="", niveau=AVERTISSEMENT):
#|         soi.nom = nom
#|         soi.niveau = niveau
#|         soi.gestionnaires = []
#|         soi.parent = Rien
#|         soi.enfants = {}
#|         soi.propager = Vrai
#|
#|     def definir_niveau(soi, niveau):
#|         si type(niveau) != type(0):
#|             lever ErreurType("le niveau doit être un entier")
#|         soi.niveau = niveau
#|
#|     def niveau_effectif(soi):
#|         courant = soi
#|         tantque courant != Rien:
#|             si courant.niveau != 0:
#|                 retourner courant.niveau
#|             courant = courant.parent
#|         retourner AVERTISSEMENT
#|
#|     def ajouter_gestionnaire(soi, gestionnaire):
#|         si non appelable(gestionnaire.emettre):
#|             lever ErreurType("le gestionnaire doit avoir une méthode emettre")
#|         soi.gestionnaires.ajouter(gestionnaire)
#|
#|     def retirer_gestionnaire(soi, gestionnaire):
#|         si gestionnaire dans soi.gestionnaires:
#|             soi.gestionnaires.retirer(gestionnaire)
#|             retourner Vrai
#|         retourner Faux
#|
#|     def enfant(soi, suffixe):
#|         nom = suffixe
#|         si soi.nom != "":
#|             nom = soi.nom + "." + suffixe
#|         si nom dans soi.enfants:
#|             retourner soi.enfants[nom]
#|         nouveau = Journal(nom, 0)
#|         nouveau.parent = soi
#|         soi.enfants[nom] = nouveau
#|         global _JOURNAUX
#|         _JOURNAUX[nom] = nouveau
#|         retourner nouveau
#|
#|     def noter(soi, niveau, message, **champs):
#|         si type(niveau) != type(0):
#|             lever ErreurType("le niveau doit être un entier")
#|         si niveau < soi.niveau_effectif():
#|             retourner
#|         enregistrement = Enregistrement(soi.nom, niveau, chaine(message), champs)
#|         soi._diffuser(enregistrement, Vrai)
#|
#|     def _diffuser(soi, enregistrement, premier):
#|         pour gestionnaire dans soi.gestionnaires:
#|             si gestionnaire.niveau_accepte(enregistrement.niveau):
#|                 gestionnaire.emettre(enregistrement)
#|         si soi.propager et soi.parent != Rien:
#|             soi.parent._diffuser(enregistrement, Faux)
#|
#|     def debug(soi, message, **champs):
#|         soi.noter(DEBUG, message, **champs)
#|
#|     def information(soi, message, **champs):
#|         soi.noter(INFORMATION, message, **champs)
#|
#|     def info(soi, message, **champs):
#|         soi.noter(INFORMATION, message, **champs)
#|
#|     def avertissement(soi, message, **champs):
#|         soi.noter(AVERTISSEMENT, message, **champs)
#|
#|     def erreur(soi, message, **champs):
#|         soi.noter(ERREUR, message, **champs)
#|
#|     def critique(soi, message, **champs):
#|         soi.noter(CRITIQUE, message, **champs)
#|
#|
#| _JOURNAUX = {}
#|
#|
#| def obtenir(nom="", niveau=Rien):
#|     """Renvoie le journal du nom donné, en le créant au besoin."""
#|     si nom dans _JOURNAUX:
#|         j = _JOURNAUX[nom]
#|         si niveau != Rien:
#|             j.definir_niveau(niveau)
#|         retourner j
#|     j = Journal(nom, AVERTISSEMENT)
#|     si niveau != Rien:
#|         j.definir_niveau(niveau)
#|     _JOURNAUX[nom] = j
#|     si "." dans nom:
#|         parties = nom.diviser(".")
#|         parent_nom = ".".join(parties[:longueur(parties) - 1])
#|         parent = obtenir(parent_nom)
#|         j.parent = parent
#|         parent.enfants[nom] = j
#|     retourner j
#|
#|
#| def reinitialiser():
#|     """Vide le registre des journaux (utile pour les tests)."""
#|     _JOURNAUX.vider()
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
