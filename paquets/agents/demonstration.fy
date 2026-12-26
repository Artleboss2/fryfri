importer langgraph
importer agents

"""Démonstration du paquet agents (non officiel, écrit par Artleboss2)."""

# 1. Outils et boîte à outils.
def double(entree):
    retourner chaine(entier(entree.supprimer_espaces()) * 2)

def compter_mots(entree):
    mots = []
    pour morceau dans entree.diviser(" "):
        si morceau.supprimer_espaces() != "":
            mots.ajouter(morceau)
    retourner longueur(mots)

outil_double = agents.Outil("double", "Double un nombre entier écrit en chiffres.", double)
boite = agents.BoiteOutils([outil_double])
boite.ajouter(agents.Outil("compter_mots", "Compte les mots d'un texte.", compter_mots))
afficher("Outils :", boite.noms())
affirmer(boite.noms() == ["compter_mots", "double"])
affirmer(boite.taille() == 2)
affirmer(boite.contient("double") et non boite.contient("traduire"))
affirmer(outil_double.appeler(" 21 ") == "42")
affirmer(outil_double.en_texte() == "double : Double un nombre entier écrit en chiffres.")
affirmer(boite.descriptions()[0] == {"nom": "compter_mots", "description": "Compte les mots d'un texte."})
affirmer("- double : Double un nombre entier écrit en chiffres." dans boite.texte())
erreur = Faux
essayer:
    boite.ajouter(agents.Outil("double", "Doublon", double))
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
erreur = Faux
essayer:
    boite.appeler("traduire", "bonjour")
sauf ErreurValeur comme e:
    erreur = Vrai
    affirmer("outil inconnu" dans e.message et "compter_mots" dans e.message)
affirmer(erreur)

# 2. Boucle raisonner-agir simple : un outil, puis une réponse finale.
def raisonneur_double(etat):
    si etat["observation"] == Rien:
        noms_outils = [outil["nom"] pour outil in etat["outils"]]
        si "double" dans noms_outils:
            retourner {"pensee": "Je vais doubler 21.", "outil": "double", "entree": "21"}
        retourner {"reponse": "Outil double absent."}
    retourner {"pensee": "J'ai le résultat.", "reponse": "Le double de 21 est " + etat["observation"] + "."}

agent = agents.Agent(raisonneur_double, boite, nom="assistant calculs")
resultat = agent.demander("Quel est le double de 21 ?")
afficher("Réponse :", resultat["reponse"])
affirmer(resultat["reponse"] == "Le double de 21 est 42.")
affirmer(resultat["tours"] == 1)
affirmer(longueur(resultat["trace"]) == 2)
affirmer(resultat["trace"][0]["tour"] == 1 and resultat["trace"][0]["outil"] == "double")
affirmer(resultat["trace"][0]["pensee"] == "Je vais doubler 21." and resultat["trace"][0]["observation"] == "42")
affirmer(resultat["trace"][0]["reponse"] == Rien and resultat["trace"][0]["entree"] == "21")
affirmer(resultat["trace"][1]["reponse"] == "Le double de 21 est 42." and resultat["trace"][1]["observation"] == Rien)
affirmer(resultat["trace"][1]["outil"] == "")
affirmer(longueur(resultat["messages"]) == 2)
affirmer(resultat["messages"][0] == {"role": "utilisateur", "contenu": "Quel est le double de 21 ?"})
affirmer(resultat["messages"][1] == {"role": "assistant", "contenu": "Le double de 21 est 42."})
affirmer(agent.memoire.taille() == 2)

# 3. Plusieurs outils dans un même échange.
def raisonneur_deux_outils(etat):
    si etat["tours"] == 0:
        retourner {"pensee": "Je double 7.", "outil": "double", "entree": "7"}
    si etat["tours"] == 1:
        retourner {"pensee": "Je compte les mots.", "outil": "compter_mots", "entree": "bonjour le monde"}
    observations = []
    pour message dans etat["messages"]:
        si message["role"] == "observation":
            observations.ajouter(message["contenu"])
    retourner {"pensee": "Je combine les observations.", "reponse": "Double : " + observations[0] + " ; mots : " + observations[1] + "."}

agent_deux = agents.Agent(raisonneur_deux_outils, boite)
resultat_deux = agent_deux.demander("Double 7 puis compte les mots.")
afficher("Deux outils :", resultat_deux["reponse"])
affirmer(resultat_deux["reponse"] == "Double : 14 ; mots : 3.")
affirmer(resultat_deux["tours"] == 2 and longueur(resultat_deux["trace"]) == 3)
affirmer(resultat_deux["trace"][0]["observation"] == "14" and resultat_deux["trace"][1]["observation"] == "3")
affirmer(resultat_deux["trace"][2]["tour"] == 2 and resultat_deux["trace"][2]["pensee"] == "Je combine les observations.")
affirmer(longueur(resultat_deux["messages"]) == 2)

# 4. Mémoire de conversation entre les échanges.
def nom_depuis(texte):
    nom = texte[longueur("Je m'appelle "):].supprimer_espaces()
    si nom.finir_par("."):
        nom = nom[:longueur(nom) - 1].supprimer_espaces()
    retourner nom

def raisonneur_memoire(etat):
    si etat["question"].commencer_par("Je m'appelle "):
        nom = nom_depuis(etat["question"])
        retourner {"pensee": "Je retiens le nom.", "reponse": "Bonjour " + nom + ", je retiens ton nom."}
    messages = etat["messages"]
    i = longueur(messages) - 1
    tantque i >= 0:
        si messages[i]["role"] == "utilisateur" et messages[i]["contenu"].commencer_par("Je m'appelle "):
            retourner {"pensee": "Je relis la conversation.", "reponse": "Tu t'appelles " + nom_depuis(messages[i]["contenu"]) + "."}
        i -= 1
    retourner {"reponse": "Je ne connais pas ton nom."}

agent_memoire = agents.Agent(raisonneur_memoire, nom="memoire")
premier = agent_memoire.demander("Je m'appelle Alice.")
second = agent_memoire.demander("Quel est mon nom ?")
afficher("Tour 1 :", premier["reponse"])
afficher("Tour 2 :", second["reponse"])
affirmer(premier["reponse"] == "Bonjour Alice, je retiens ton nom.")
affirmer(second["reponse"] == "Tu t'appelles Alice.")
affirmer(agent_memoire.memoire.taille() == 4)
affirmer(agent_memoire.memoire.taille("utilisateur") == 2 and agent_memoire.memoire.taille("assistant") == 2)
affirmer(agent_memoire.memoire.dernier("utilisateur")["contenu"] == "Quel est mon nom ?")
affirmer(agent_memoire.memoire.dernier()["role"] == "assistant")
affirmer("Alice" dans agent_memoire.memoire.texte())
affirmer(agent_memoire.memoire.messages("assistant")[0]["contenu"] == "Bonjour Alice, je retiens ton nom.")
affirmer(second["messages"] == agent_memoire.memoire.messages())
copie_memoire = agent_memoire.memoire.copier()
copie_memoire.vider()
affirmer(copie_memoire.taille() == 0 and agent_memoire.memoire.taille() == 4)
autre_memoire = agents.MemoireConversation()
autre_memoire.ajouter("journal", "note 1").ajouter("journal", "note 2")
affirmer(autre_memoire.taille("journal") == 2)
affirmer(autre_memoire.messages("journal")[1]["contenu"] == "note 2")
affirmer(autre_memoire.dernier("inconnu") == Rien)
autre_memoire.remplacer([{"role": "utilisateur", "contenu": "seul message"}])
affirmer(autre_memoire.taille() == 1 and autre_memoire.dernier()["contenu"] == "seul message")
affirmer(agents.MemoireConversation().dernier() == Rien)

# 5. Erreurs d'outil et outil inconnu transformés en observations.
def panne(entree):
    lever ErreurValeur("division impossible")

def raisonneur_erreurs(etat):
    si etat["tours"] == 0:
        retourner {"pensee": "J'essaie un outil inconnu.", "outil": "traduire", "entree": "bonjour"}
    si etat["tours"] == 1:
        retourner {"pensee": "J'essaie un outil en panne.", "outil": "panne", "entree": ""}
    observations = []
    pour message dans etat["messages"]:
        si message["role"] == "observation":
            observations.ajouter(message["contenu"])
    retourner {"pensee": "Je signale les erreurs.", "reponse": " | ".joindre(observations)}

boite_erreurs = agents.BoiteOutils([agents.Outil("panne", "Lève toujours une erreur.", panne)])
agent_erreurs = agents.Agent(raisonneur_erreurs, boite_erreurs)
resultat_erreurs = agent_erreurs.demander("Essaie les outils.")
afficher("Erreurs observées :", resultat_erreurs["reponse"])
affirmer(resultat_erreurs["tours"] == 2 and longueur(resultat_erreurs["trace"]) == 3)
affirmer("outil inconnu" dans resultat_erreurs["trace"][0]["observation"])
affirmer("traduire" dans resultat_erreurs["trace"][0]["observation"])
affirmer(resultat_erreurs["trace"][1]["observation"] == "Erreur : division impossible")
affirmer("division impossible" dans resultat_erreurs["reponse"])

# 6. Résultats Rien ou vides, rôles personnalisés et réponse directe sans outil.
def rien_du_tout(entree):
    retourner Rien

def texte_vide(entree):
    retourner ""

def raisonneur_valeur(etat):
    si etat["tours"] == 0:
        retourner {"outil": "valeur", "entree": ""}
    retourner {"reponse": "Observation : " + etat["observation"]}

agent_rien = agents.Agent(raisonneur_valeur, [agents.Outil("valeur", "Renvoie Rien.", rien_du_tout)])
resultat_rien = agent_rien.demander("Test Rien")
afficher("Résultat Rien :", resultat_rien["reponse"])
affirmer(resultat_rien["reponse"] == "Observation : (aucun résultat)")
agent_texte = agents.Agent(raisonneur_valeur, [agents.Outil("valeur", "Renvoie un texte vide.", texte_vide)])
resultat_texte = agent_texte.demander("Test texte vide")
afficher("Résultat texte vide :", resultat_texte["reponse"])
affirmer(resultat_texte["reponse"] == "Observation : (texte vide)")
memoire_roles = agents.MemoireConversation()
memoire_roles.ajouter("systeme", "Réponds toujours en français.")
agent_roles = agents.Agent(lambda etat: {"reponse": "Messages reçus : " + chaine(longueur(etat["messages"]))}, memoire=memoire_roles)
resultat_roles = agent_roles.demander("Bonjour")
afficher("Rôles personnalisés :", resultat_roles["reponse"])
affirmer(resultat_roles["reponse"] == "Messages reçus : 2")
affirmer(memoire_roles.taille() == 3 and memoire_roles.taille("systeme") == 1)
affirmer(memoire_roles.messages("systeme")[0]["contenu"] == "Réponds toujours en français.")
affirmer([m["role"] pour m in memoire_roles.messages()] == ["systeme", "utilisateur", "assistant"])
agent_direct = agents.Agent(lambda etat: {"reponse": "Réponse immédiate."})
direct = agent_direct.demander("Bonjour")
afficher("Direct :", direct["reponse"])
affirmer(direct["reponse"] == "Réponse immédiate." and direct["tours"] == 0 and longueur(direct["trace"]) == 1)
affirmer(longueur(direct["messages"]) == 2 and direct["trace"][0]["reponse"] == "Réponse immédiate.")

# 7. Limite de tours et décisions invalides.
def raisonneur_infini(etat):
    retourner {"pensee": "Encore un double.", "outil": "double", "entree": "1"}

agent_limite = agents.Agent(raisonneur_infini, [outil_double], max_tours=2)
limite_atteinte = Faux
essayer:
    agent_limite.demander("Boucle sans fin")
sauf ErreurValeur comme e:
    limite_atteinte = Vrai
    afficher("Limite :", e.message)
    affirmer("limite de tours atteinte (2)" dans e.message)
affirmer(limite_atteinte)
affirmer(agent_limite.memoire.taille() == 0)
def raisonneur_vide(etat):
    retourner {"pensee": "Je ne sais pas quoi faire."}

agent_invalide = agents.Agent(raisonneur_vide)
erreur = Faux
essayer:
    agent_invalide.demander("Test")
sauf ErreurValeur comme e:
    erreur = Vrai
    affirmer("« reponse » ou « outil »" dans e.message)
affirmer(erreur and agent_invalide.memoire.taille() == 0)
agent_options = agents.Agent(lambda etat: {"reponse": "ok"})
erreur = Faux
essayer:
    agent_options.demander("Test", {"memoire": langgraph.Memoire()})
sauf ErreurValeur comme e:
    erreur = Vrai
    affirmer("fil" dans e.message)
affirmer(erreur and agent_options.memoire.taille() == 0)
def raisonneur_double_decision(etat):
    retourner {"reponse": "fini", "outil": "double", "entree": "1"}

erreur = Faux
essayer:
    agents.Agent(raisonneur_double_decision, [outil_double]).demander("Test")
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
erreur = Faux
essayer:
    agents.Agent("pas une fonction")
sauf ErreurType:
    erreur = Vrai
affirmer(erreur)
erreur = Faux
essayer:
    agents.Agent(lambda etat: {"reponse": "ok"}, max_tours=0)
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
erreur = Faux
essayer:
    agent.demander("   ")
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)
erreur = Faux
essayer:
    agent.demander(123)
sauf ErreurType:
    erreur = Vrai
affirmer(erreur)

# 8. Graphe langgraph, diagramme, rappel sur_etape et points de contrôle.
diagramme = agent.diagramme_mermaid()
afficher(diagramme)
affirmer("graph TD" dans diagramme)
affirmer("raisonner" dans diagramme and "agir" dans diagramme and "terminer" dans diagramme)
affirmer("raisonner -.->|\"terminer\"| terminer" dans diagramme)
etapes = []
def noter(etape):
    etapes.ajouter(etape["noeud"])
resultat_sur_etape = agent.demander("Quel est le double de 21 ?", {"sur_etape": noter})
affirmer(etapes == ["raisonner", "agir", "raisonner", "terminer"])
affirmer(resultat_sur_etape["reponse"] == "Le double de 21 est 42.")
affirmer(agent.memoire.taille() == 4)
def raisonneur_court(etat):
    si etat["observation"] == Rien:
        retourner {"outil": "double", "entree": "4"}
    retourner {"reponse": "Résultat : " + etat["observation"]}

agent_points = agents.Agent(raisonneur_court, [outil_double])
points = langgraph.Memoire()
suspendu = Faux
essayer:
    agent_points.demander("Double 4", {"memoire": points, "fil": "essai", "interruption_avant": ["agir"]})
sauf ErreurValeur comme e:
    suspendu = Vrai
    affirmer("interrompu" dans e.message and "agir" dans e.message and "agent.reprendre" dans e.message)
affirmer(suspendu and agent_points.memoire.taille() == 0)
point = points.charger("essai")
affirmer(point["interrompu"] == "agir" and point["etat"]["tours"] == 0)
reprise = agent_points.reprendre("essai", Rien, {"memoire": points})
afficher("Reprise :", reprise["reponse"])
affirmer(reprise["reponse"] == "Résultat : 8" and reprise["tours"] == 1)
affirmer(agent_points.memoire.taille() == 2)
affirmer([m["role"] pour m in agent_points.memoire.messages()] == ["utilisateur", "assistant"])
affirmer(agent_points.memoire.dernier()["contenu"] == "Résultat : 8")
apres_reprise = agent_points.demander("Encore une fois.")
affirmer(apres_reprise["reponse"] == "Résultat : 8" and apres_reprise["tours"] == 1)
affirmer(agent_points.memoire.taille() == 4)
affirmer([m["role"] pour m in apres_reprise["messages"]] == ["utilisateur", "assistant", "utilisateur", "assistant"])
erreur = Faux
essayer:
    agent_points.reprendre("inconnu", Rien, {"memoire": points})
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur and agent_points.memoire.taille() == 4)
erreur = Faux
essayer:
    agent_points.reprendre("essai")
sauf ErreurValeur comme e:
    erreur = Vrai
    affirmer("Memoire" dans e.message)
affirmer(erreur)
afficher("agents : démonstration OK")
