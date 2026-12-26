importer etats

m = etats.MachineEtats("arret", "porte")
m.ajouter_etat("verrouillee")
m.ajouter_etat("ouverte")
m.ajouter_etat("inutilisee")
m.ajouter_transition("arret", "verrouillee", "initialiser")

def garde_code(contexte):
    si type(contexte) != type({}):
        retourner Faux
    retourner contexte.obtenir("code", "") == "1234"

def action_ouvrir(contexte):
    contexte["ouvertures"] = contexte.obtenir("ouvertures", 0) + 1
    retourner "ouverte"

m.ajouter_transition("verrouillee", "ouverte", "deverrouiller", action_ouvrir, garde_code)
m.ajouter_transition("ouverte", "verrouillee", "verrouiller")

affirmer(m.etat_courant() == "arret")
affirmer(m.declencher("initialiser") == "verrouillee")
affirmer(non m.peut_declencher("deverrouiller", {"code": "0000"}))
affirmer(m.peut_declencher("deverrouiller", {"code": "1234"}))
contexte = {"code": "1234"}
affirmer(m.declencher("deverrouiller", contexte) == "ouverte")
affirmer(contexte["ouvertures"] == 1)
affirmer(m.historique()[1]["resultat"] == "ouverte")
affirmer(m.etats() == ["arret", "inutilisee", "ouverte", "verrouillee"])
affirmer(m.evenements_possibles() == ["verrouiller"])
problemes = m.verifier()
affirmer(longueur(problemes) == 1)
affirmer("inutilisee" dans problemes[0])
diagramme = m.diagramme_mermaid()
affirmer(diagramme.commencer_par("stateDiagram-v2"))
affirmer("deverrouiller [garde] / action" dans diagramme)
m.reinitialiser()
affirmer(m.etat_courant() == "arret" et longueur(m.historique()) == 0)
afficher("etats :", m.etat_courant(), m)
