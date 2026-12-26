#@@FRYFRI:PAQUET etats@@
# ==========================================================================
# FRYFRI — paquet « etats »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/etats/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer etats » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_etats():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "etats")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "etats.fy")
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

installer_etats()
afficher("Paquet « etats » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER etats.fy@@
#| """Paquet etats : machines à états finis avec transitions, gardes et actions.
#|
#| Utilisation :
#|     importer etats
#|     m = etats.MachineEtats("arret")
#|     m.ajouter_etat("marche")
#|     m.ajouter_transition("arret", "marche", "demarrer")
#|     m.declencher("demarrer")
#| """
#|
#|
#| def _verifier_texte(valeur, nom):
#|     si type(valeur) != type(""):
#|         lever ErreurType(nom + " doit être une chaîne de caractères")
#|
#|
#| def _id_mermaid(nom):
#|     retourner nom.remplacer(" ", "_").remplacer(":", "_")
#|
#|
#| class MachineEtats:
#|     """Machine à états finis déterministe.
#|
#|     Une transition est identifiée par son état de départ et son événement.
#|     La garde et l'action reçoivent le contexte fourni à declencher() ou
#|     peut_declencher(). Une garde renvoie une valeur vraie pour autoriser la
#|     transition. Si l'action lève une erreur, l'état courant ne change pas.
#|     """
#|
#|     def __init__(soi, etat_initial, nom="machine"):
#|         _verifier_texte(etat_initial, "l'état initial")
#|         si etat_initial.supprimer_espaces() == "":
#|             lever ErreurValeur("l'état initial ne peut pas être vide")
#|         _verifier_texte(nom, "le nom de la machine")
#|         soi.nom = nom
#|         soi._initial = etat_initial
#|         soi._courant = etat_initial
#|         soi._etats = {etat_initial: Vrai}
#|         soi._transitions = []
#|         soi._historique = []
#|
#|     def _verifier_etat(soi, etat, role):
#|         _verifier_texte(etat, role)
#|         si non (etat dans soi._etats):
#|             lever ErreurValeur(
#|                 role + " inconnu : « " + etat + " » (états connus : "
#|                 + ", ".joindre(trier(soi._etats.cles())) + ")"
#|             )
#|
#|     def _trouver(soi, depart, evenement):
#|         pour t dans soi._transitions:
#|             si t["depuis"] == depart et t["evenement"] == evenement:
#|                 retourner t
#|         retourner Rien
#|
#|     def ajouter_etat(soi, nom):
#|         """Ajoute un état. Lève ErreurValeur s'il existe déjà."""
#|         _verifier_texte(nom, "le nom de l'état")
#|         si nom.supprimer_espaces() == "":
#|             lever ErreurValeur("le nom de l'état ne peut pas être vide")
#|         si nom dans soi._etats:
#|             lever ErreurValeur("l'état « " + nom + " » existe déjà dans la machine")
#|         soi._etats[nom] = Vrai
#|
#|     def ajouter_transition(soi, depart, vers, evenement, action=Rien, garde=Rien):
#|         """Ajoute une transition depuis un état vers un autre pour un événement.
#|
#|         Lève ErreurValeur si un état est inconnu ou si une transition existe
#|         déjà pour ce couple (départ, événement).
#|         """
#|         soi._verifier_etat(depart, "état de départ")
#|         soi._verifier_etat(vers, "état d'arrivée")
#|         _verifier_texte(evenement, "l'événement")
#|         si evenement.supprimer_espaces() == "":
#|             lever ErreurValeur("l'événement ne peut pas être vide")
#|         si action != Rien et non appelable(action):
#|             lever ErreurType("action doit être une fonction appelable ou Rien")
#|         si garde != Rien et non appelable(garde):
#|             lever ErreurType("garde doit être une fonction appelable ou Rien")
#|         si soi._trouver(depart, evenement) != Rien:
#|             lever ErreurValeur(
#|                 "une transition existe déjà depuis « " + depart
#|                 + " » pour l'événement « " + evenement + " »"
#|             )
#|         soi._transitions.ajouter({
#|             "depuis": depart,
#|             "vers": vers,
#|             "evenement": evenement,
#|             "action": action,
#|             "garde": garde,
#|         })
#|
#|     def _garde_ok(soi, transition, contexte):
#|         si transition["garde"] == Rien:
#|             retourner Vrai
#|         resultat = transition["garde"](contexte)
#|         si resultat:
#|             retourner Vrai
#|         retourner Faux
#|
#|     def etat_courant(soi):
#|         """État courant de la machine."""
#|         retourner soi._courant
#|
#|     def etats(soi):
#|         """Liste triée des états connus."""
#|         retourner trier(soi._etats.cles())
#|
#|     def transitions(soi):
#|         """Liste des transitions, dans l'ordre d'ajout."""
#|         copie = []
#|         pour t dans soi._transitions:
#|             copie.ajouter(t.copier())
#|         retourner copie
#|
#|     def historique(soi):
#|         """Liste des transitions déclenchées, dans l'ordre."""
#|         copie = []
#|         pour h dans soi._historique:
#|             copie.ajouter(h.copier())
#|         retourner copie
#|
#|     def peut_declencher(soi, evenement, contexte=Rien):
#|         """Vrai si l'événement peut être déclenché depuis l'état courant."""
#|         _verifier_texte(evenement, "l'événement")
#|         t = soi._trouver(soi._courant, evenement)
#|         si t == Rien:
#|             retourner Faux
#|         retourner soi._garde_ok(t, contexte)
#|
#|     def evenements_possibles(soi, contexte=Rien):
#|         """Liste des événements acceptés depuis l'état courant (gardes vérifiées)."""
#|         noms = []
#|         pour t dans soi._transitions:
#|             si t["depuis"] == soi._courant et soi._garde_ok(t, contexte):
#|                 noms.ajouter(t["evenement"])
#|         retourner noms
#|
#|     def declencher(soi, evenement, contexte=Rien):
#|         """Déclenche un événement depuis l'état courant et renvoie le nouvel état.
#|
#|         Lève ErreurValeur si l'événement est inconnu depuis l'état courant ou
#|         si la garde refuse la transition. L'action éventuelle est appelée avec
#|         le contexte ; sa valeur de retour est enregistrée dans l'historique.
#|         """
#|         _verifier_texte(evenement, "l'événement")
#|         t = soi._trouver(soi._courant, evenement)
#|         si t == Rien:
#|             departs = []
#|             disponibles = []
#|             pour tr dans soi._transitions:
#|                 si tr["evenement"] == evenement:
#|                     departs.ajouter(tr["depuis"])
#|                 si tr["depuis"] == soi._courant:
#|                     disponibles.ajouter(tr["evenement"])
#|             si longueur(departs) > 0:
#|                 lever ErreurValeur(
#|                     "transition impossible depuis « " + soi._courant
#|                     + " » pour l'événement « " + evenement
#|                     + " » (états de départ possibles : "
#|                     + ", ".joindre(trier(departs)) + ")"
#|                 )
#|             liste = "aucun"
#|             si longueur(disponibles) > 0:
#|                 liste = ", ".joindre(disponibles)
#|             lever ErreurValeur(
#|                 "événement inconnu depuis « " + soi._courant + " » : « "
#|                 + evenement + " » (événements possibles : " + liste + ")"
#|             )
#|         si non soi._garde_ok(t, contexte):
#|             lever ErreurValeur(
#|                 "transition refusée par la garde pour l'événement « "
#|                 + evenement + " » depuis « " + soi._courant + " »"
#|             )
#|         precedent = soi._courant
#|         resultat = Rien
#|         si t["action"] != Rien:
#|             resultat = t["action"](contexte)
#|         soi._courant = t["vers"]
#|         soi._historique.ajouter({
#|             "etat_precedent": precedent,
#|             "evenement": evenement,
#|             "etat": soi._courant,
#|             "resultat": resultat,
#|         })
#|         retourner soi._courant
#|
#|
#|     def reinitialiser(soi):
#|         """Ramène la machine à son état initial et vide l'historique."""
#|         soi._courant = soi._initial
#|         soi._historique = []
#|
#|     def etats_atteignables(soi):
#|         """Liste triée des états accessibles depuis l'état initial."""
#|         vus = {soi._initial: Vrai}
#|         file = [soi._initial]
#|         i = 0
#|         tantque i < longueur(file):
#|             courant = file[i]
#|             i += 1
#|             pour t dans soi._transitions:
#|                 si t["depuis"] == courant et non (t["vers"] dans vus):
#|                     vus[t["vers"]] = Vrai
#|                     file.ajouter(t["vers"])
#|         retourner trier(vus.cles())
#|
#|     def est_atteignable(soi, etat):
#|         """Vrai si l'état peut être atteint depuis l'état initial."""
#|         soi._verifier_etat(etat, "état")
#|         retourner etat dans soi.etats_atteignables()
#|
#|     def verifier(soi):
#|         """Liste des problèmes de cohérence de la machine (vide si tout va bien).
#|
#|         Signale les états inatteignables et les transitions inatteignables.
#|         """
#|         problemes = []
#|         atteignables = soi.etats_atteignables()
#|         pour etat dans soi.etats():
#|             si non (etat dans atteignables):
#|                 problemes.ajouter(
#|                     "état inatteignable depuis « " + soi._initial + " » : « " + etat + " »"
#|                 )
#|         pour t dans soi._transitions:
#|             si non (t["depuis"] dans atteignables):
#|                 problemes.ajouter(
#|                     "transition inatteignable : " + t["depuis"]
#|                     + " --(" + t["evenement"] + ")--> " + t["vers"]
#|                 )
#|         retourner problemes
#|
#|     def diagramme_mermaid(soi):
#|         """Diagramme Mermaid stateDiagram-v2 de la machine."""
#|         lignes = ["stateDiagram-v2", "    [*] --> " + _id_mermaid(soi._initial)]
#|         pour t dans soi._transitions:
#|             etiquette = t["evenement"]
#|             si t["garde"] != Rien:
#|                 etiquette += " [garde]"
#|             si t["action"] != Rien:
#|                 etiquette += " / action"
#|             lignes.ajouter(
#|                 "    " + _id_mermaid(t["depuis"]) + " --> " + _id_mermaid(t["vers"])
#|                 + " : " + etiquette
#|             )
#|         retourner "\n".joindre(lignes)
#|
#|     def __str__(soi):
#|         retourner (
#|             "MachineEtats(" + soi.nom + ", état=" + soi._courant
#|             + ", " + chaine(longueur(soi._etats)) + " états)"
#|         )
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
