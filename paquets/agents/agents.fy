#@@FRYFRI:PAQUET agents@@
# ==========================================================================
# FRYFRI — paquet « agents »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/agents/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer agents » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_agents():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "agents")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "agents.fy")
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

installer_agents()
afficher("Paquet « agents » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER agents.fy@@
#| """Paquet agents (non officiel) : agents à outils, mémoire de conversation et boucle raisonner-agir.
#|
#| Réimplémentation pédagogique en Frython pur, écrite par Arthur Godart
#| (@Artleboss2), inspirée des agents de LangChain et du schéma ReAct (raisonner,
#| agir, observer). Ce paquet est un projet NON OFFICIEL : il n'est ni publié, ni
#| approuvé par LangChain, LangGraph ou leurs auteurs, et il ne provient pas de
#| leurs dépôts. Il s'appuie sur le paquet fryfri « langgraph » (lui aussi non
#| officiel) pour le graphe d'états qui porte la boucle.
#|
#| Un agent reçoit un message, réfléchit avec une fonction « raisonneur » fournie
#| par l'utilisateur, appelle un outil si besoin, lit l'observation, puis
#| recommence jusqu'à une réponse finale. La mémoire de conversation garde les
#| messages entre les appels. Un fil suspendu se reprend avec agent.reprendre,
#| qui met aussi la mémoire de conversation à jour.
#|
#| Utilisation :
#|     importer langgraph
#|     importer agents
#|     boite = agents.BoiteOutils([agents.Outil("salutations", "Dit bonjour", lambda entree: "Bonjour " + entree)])
#|     def raisonneur(etat):
#|         si etat["observation"] == Rien:
#|             retourner {"pensee": "Je salue.", "outil": "salutations", "entree": "Frython"}
#|         retourner {"reponse": etat["observation"] + " !"}
#|     agent = agents.Agent(raisonneur, boite)
#|     afficher(agent.demander("Dis bonjour")["reponse"])
#| """
#|
#| importer langgraph
#|
#| ROLE_UTILISATEUR = "utilisateur"
#| ROLE_ASSISTANT = "assistant"
#| ROLE_PENSEE = "pensee"
#| ROLE_OBSERVATION = "observation"
#|
#|
#| def _copier_valeur(valeur):
#|     si type(valeur) == type([]):
#|         retourner [_copier_valeur(element) pour element dans valeur]
#|     si type(valeur) == type({}):
#|         resultat = {}
#|         pour cle dans valeur.cles():
#|             resultat[cle] = _copier_valeur(valeur[cle])
#|         retourner resultat
#|     retourner valeur
#|
#|
#| def _verifier_texte(valeur, nom):
#|     si type(valeur) != type(""):
#|         lever ErreurType(nom + " doit être une chaîne de caractères")
#|     si valeur.supprimer_espaces() == "":
#|         lever ErreurValeur(nom + " ne peut pas être vide")
#|
#|
#| def _verifier_message(message, position):
#|     si type(message) != type({}):
#|         lever ErreurType("le message " + position + " doit être un dictionnaire")
#|     si non ("role" dans message) ou non ("contenu" dans message):
#|         lever ErreurValeur("le message " + position + " doit avoir les clés « role » et « contenu »")
#|     _verifier_texte(message["role"], "le rôle du message " + position)
#|     _verifier_texte(message["contenu"], "le contenu du message " + position)
#|
#|
#| class Outil:
#|     """Outil d'agent : un nom, une description et une fonction appelable.
#|
#|     La fonction reçoit une chaîne (l'entrée choisie par le raisonneur) et
#|     renvoie n'importe quelle valeur ; l'agent la convertit en texte avec chaine().
#|     """
#|
#|     def __init__(soi, nom, description, fonction):
#|         _verifier_texte(nom, "le nom de l'outil")
#|         _verifier_texte(description, "la description de l'outil")
#|         si non appelable(fonction):
#|             lever ErreurType("la fonction de l'outil « " + nom + " » doit être appelable")
#|         soi.nom = nom
#|         soi.description = description
#|         soi.fonction = fonction
#|
#|     def appeler(soi, entree=""):
#|         """Appelle la fonction de l'outil avec une entrée texte et renvoie son résultat."""
#|         si type(entree) != type(""):
#|             lever ErreurType("l'entrée de l'outil « " + soi.nom + " » doit être une chaîne de caractères")
#|         retourner soi.fonction(entree)
#|
#|     def en_texte(soi):
#|         """Résumé lisible de l'outil : « nom : description »."""
#|         retourner soi.nom + " : " + soi.description
#|
#|
#| class BoiteOutils:
#|     """Ensemble nommé d'outils utilisables par un agent."""
#|
#|     def __init__(soi, outils=Rien):
#|         soi._outils = {}
#|         si outils != Rien:
#|             si type(outils) != type([]):
#|                 lever ErreurType("outils doit être une liste d'outils")
#|             pour outil dans outils:
#|                 soi.ajouter(outil)
#|
#|     def ajouter(soi, outil):
#|         """Ajoute un outil et renvoie la boîte ; refuse un nom déjà présent."""
#|         si non estinstance(outil, Outil):
#|             lever ErreurType("la boîte d'outils n'accepte que des Outil")
#|         si outil.nom dans soi._outils:
#|             lever ErreurValeur("un outil nommé « " + outil.nom + " » existe déjà")
#|         soi._outils[outil.nom] = outil
#|         retourner soi
#|
#|     def contient(soi, nom):
#|         """Vrai si un outil porte ce nom."""
#|         si type(nom) != type(""):
#|             lever ErreurType("le nom d'un outil doit être une chaîne de caractères")
#|         retourner nom dans soi._outils
#|
#|     def obtenir(soi, nom):
#|         """Renvoie l'outil de ce nom ; lève ErreurValeur si le nom est inconnu."""
#|         si type(nom) != type(""):
#|             lever ErreurType("le nom d'un outil doit être une chaîne de caractères")
#|         si non (nom dans soi._outils):
#|             message = "outil inconnu : « " + nom + " »"
#|             si longueur(soi._outils) == 0:
#|                 message += " (aucun outil déclaré)"
#|             sinon:
#|                 message += " (outils : " + ", ".joindre(soi.noms()) + ")"
#|             lever ErreurValeur(message)
#|         retourner soi._outils[nom]
#|
#|     def appeler(soi, nom, entree=""):
#|         """Appelle l'outil de ce nom avec l'entrée donnée."""
#|         retourner soi.obtenir(nom).appeler(entree)
#|
#|     def noms(soi):
#|         """Liste triée des noms d'outils."""
#|         retourner trier(soi._outils.cles())
#|
#|     def taille(soi):
#|         """Nombre d'outils."""
#|         retourner longueur(soi._outils)
#|
#|     def descriptions(soi):
#|         """Liste triée de dictionnaires {"nom", "description"} pour le raisonneur."""
#|         resultat = []
#|         pour nom dans soi.noms():
#|             resultat.ajouter({"nom": nom, "description": soi._outils[nom].description})
#|         retourner resultat
#|
#|     def texte(soi):
#|         """Catalogue lisible : une ligne « - nom : description » par outil."""
#|         lignes = []
#|         pour nom dans soi.noms():
#|             lignes.ajouter("- " + soi._outils[nom].en_texte())
#|         retourner "\n".joindre(lignes)
#|
#|
#| class MemoireConversation:
#|     """Mémoire de conversation : liste ordonnée de messages {"role", "contenu"}."""
#|
#|     def __init__(soi):
#|         soi._messages = []
#|
#|     def ajouter(soi, role, contenu):
#|         """Ajoute un message et renvoie la mémoire ; role et contenu sont du texte non vide."""
#|         _verifier_texte(role, "le rôle")
#|         _verifier_texte(contenu, "le contenu du message")
#|         soi._messages.ajouter({"role": role, "contenu": contenu})
#|         retourner soi
#|
#|     def utilisateur(soi, contenu):
#|         """Ajoute un message de l'utilisateur."""
#|         retourner soi.ajouter(ROLE_UTILISATEUR, contenu)
#|
#|     def assistant(soi, contenu):
#|         """Ajoute un message de l'assistant (réponse finale)."""
#|         retourner soi.ajouter(ROLE_ASSISTANT, contenu)
#|
#|     def pensee(soi, contenu):
#|         """Ajoute une pensée intermédiaire du raisonneur."""
#|         retourner soi.ajouter(ROLE_PENSEE, contenu)
#|
#|     def observation(soi, contenu):
#|         """Ajoute le résultat d'un outil."""
#|         retourner soi.ajouter(ROLE_OBSERVATION, contenu)
#|
#|     def messages(soi, role=Rien):
#|         """Copie des messages, filtrés par rôle si role est fourni."""
#|         si role != Rien:
#|             _verifier_texte(role, "le rôle")
#|         resultat = []
#|         pour message dans soi._messages:
#|             si role == Rien ou message["role"] == role:
#|                 resultat.ajouter(_copier_valeur(message))
#|         retourner resultat
#|
#|     def dernier(soi, role=Rien):
#|         """Copie du dernier message (ou du dernier message de ce rôle), ou Rien."""
#|         si role != Rien:
#|             _verifier_texte(role, "le rôle")
#|         i = longueur(soi._messages) - 1
#|         tantque i >= 0:
#|             si role == Rien ou soi._messages[i]["role"] == role:
#|                 retourner _copier_valeur(soi._messages[i])
#|             i -= 1
#|         retourner Rien
#|
#|     def taille(soi, role=Rien):
#|         """Nombre de messages (ou de messages de ce rôle)."""
#|         si role != Rien:
#|             _verifier_texte(role, "le rôle")
#|         si role == Rien:
#|             retourner longueur(soi._messages)
#|         compteur = 0
#|         pour message dans soi._messages:
#|             si message["role"] == role:
#|                 compteur += 1
#|         retourner compteur
#|
#|     def texte(soi, role=Rien):
#|         """Transcription lisible : une ligne « role : contenu » par message."""
#|         lignes = []
#|         pour message dans soi.messages(role):
#|             lignes.ajouter(message["role"] + " : " + message["contenu"])
#|         retourner "\n".joindre(lignes)
#|
#|     def remplacer(soi, messages):
#|         """Remplace tout le contenu par une liste de messages {"role", "contenu"}."""
#|         si type(messages) != type([]):
#|             lever ErreurType("messages doit être une liste")
#|         copies = []
#|         pour i dans intervalle(longueur(messages)):
#|             _verifier_message(messages[i], chaine(i + 1))
#|             copies.ajouter({"role": messages[i]["role"], "contenu": messages[i]["contenu"]})
#|         soi._messages = copies
#|         retourner soi
#|
#|     def copier(soi):
#|         """Nouvelle mémoire indépendante avec les mêmes messages."""
#|         copie = MemoireConversation()
#|         copie.remplacer(soi.messages())
#|         retourner copie
#|
#|     def vider(soi):
#|         """Supprime tous les messages."""
#|         soi._messages = []
#|         retourner soi
#|
#|
#| class Agent:
#|     """Agent à outils : boucle raisonner, agir, observer portée par langgraph.
#|
#|     Le raisonneur reçoit une copie de l'état (question, messages, outils,
#|     tours, trace, pensee, observation, reponse, outil, entree) et renvoie un
#|     dictionnaire :
#|       - {"pensee": "...", "outil": "nom", "entree": "texte"} pour appeler un outil ;
#|       - {"pensee": "...", "reponse": "texte"} pour terminer.
#|     La clé "pensee" est facultative ; "entree" vaut "" par défaut.
#|     """
#|
#|     def __init__(soi, raisonneur, outils=Rien, memoire=Rien, max_tours=8, nom="agent"):
#|         si non appelable(raisonneur):
#|             lever ErreurType("raisonneur doit être appelable")
#|         _verifier_texte(nom, "le nom de l'agent")
#|         si type(max_tours) != type(1) ou max_tours < 1:
#|             lever ErreurValeur("max_tours doit être un entier strictement positif")
#|         soi.nom = nom
#|         soi.raisonneur = raisonneur
#|         soi.max_tours = max_tours
#|         si outils == Rien:
#|             soi.boite = BoiteOutils()
#|         sinonsi estinstance(outils, BoiteOutils):
#|             soi.boite = outils
#|         sinonsi type(outils) == type([]):
#|             soi.boite = BoiteOutils(outils)
#|         sinon:
#|             lever ErreurType("outils doit être une BoiteOutils, une liste d'outils ou Rien")
#|         si memoire == Rien:
#|             soi.memoire = MemoireConversation()
#|         sinonsi estinstance(memoire, MemoireConversation):
#|             soi.memoire = memoire
#|         sinon:
#|             lever ErreurType("memoire doit être une MemoireConversation ou Rien")
#|         soi._graphe = Rien
#|
#|     def ajouter_outil(soi, outil):
#|         """Ajoute un outil à la boîte de l'agent et renvoie l'agent."""
#|         soi.boite.ajouter(outil)
#|         retourner soi
#|
#|     def _noeud_raisonner(soi, etat):
#|         contexte = _copier_valeur(etat)
#|         contexte["outils"] = soi.boite.descriptions()
#|         decision = soi.raisonneur(contexte)
#|         si type(decision) != type({}):
#|             lever ErreurType("le raisonneur doit renvoyer un dictionnaire")
#|         pensee = decision.obtenir("pensee", "")
#|         si type(pensee) != type(""):
#|             lever ErreurType("la pensée du raisonneur doit être une chaîne de caractères")
#|         a_reponse = "reponse" dans decision
#|         a_outil = "outil" dans decision
#|         si a_reponse et a_outil:
#|             lever ErreurValeur("le raisonneur doit renvoyer « reponse » ou « outil », pas les deux")
#|         si non a_reponse et non a_outil:
#|             lever ErreurValeur("le raisonneur doit renvoyer « reponse » ou « outil »")
#|         memoire = MemoireConversation()
#|         memoire.remplacer(etat["messages"])
#|         si pensee.supprimer_espaces() != "":
#|             memoire.pensee(pensee)
#|         si a_reponse:
#|             reponse = decision["reponse"]
#|             si type(reponse) != type(""):
#|                 lever ErreurType("la réponse du raisonneur doit être une chaîne de caractères")
#|             si reponse.supprimer_espaces() == "":
#|                 lever ErreurValeur("la réponse finale ne peut pas être vide")
#|             retourner {"pensee": pensee, "reponse": reponse, "outil": "", "entree": "", "messages": memoire.messages()}
#|         outil = decision["outil"]
#|         _verifier_texte(outil, "le nom de l'outil demandé")
#|         entree = decision.obtenir("entree", "")
#|         si type(entree) != type(""):
#|             lever ErreurType("l'entrée de l'outil doit être une chaîne de caractères")
#|         retourner {"pensee": pensee, "reponse": Rien, "outil": outil, "entree": entree, "messages": memoire.messages()}
#|
#|     def _router_apres_raisonnement(soi, etat):
#|         si etat["reponse"] != Rien:
#|             retourner "terminer"
#|         si etat["tours"] >= soi.max_tours:
#|             lever ErreurValeur("limite de tours atteinte (" + chaine(soi.max_tours) + ") sans réponse finale")
#|         retourner "agir"
#|
#|     def _noeud_agir(soi, etat):
#|         outil = etat["outil"]
#|         entree = etat["entree"]
#|         essayer:
#|             resultat = soi.boite.appeler(outil, entree)
#|             si resultat == Rien:
#|                 observation = "(aucun résultat)"
#|             sinon:
#|                 observation = chaine(resultat)
#|                 si observation.supprimer_espaces() == "":
#|                     observation = "(texte vide)"
#|         sauf Erreur comme erreur:
#|             observation = "Erreur : " + erreur.message
#|         memoire = MemoireConversation()
#|         memoire.remplacer(etat["messages"])
#|         memoire.observation(observation)
#|         trace = etat["trace"][:]
#|         trace.ajouter({
#|             "tour": etat["tours"] + 1,
#|             "pensee": etat["pensee"],
#|             "outil": outil,
#|             "entree": entree,
#|             "observation": observation,
#|             "reponse": Rien,
#|         })
#|         retourner {
#|             "messages": memoire.messages(),
#|             "observation": observation,
#|             "trace": trace,
#|             "tours": etat["tours"] + 1,
#|             "outil": "",
#|             "entree": "",
#|             "reponse": Rien,
#|         }
#|
#|     def _noeud_terminer(soi, etat):
#|         reponse = etat["reponse"]
#|         memoire = MemoireConversation()
#|         memoire.remplacer(etat["messages"])
#|         memoire.assistant(reponse)
#|         trace = etat["trace"][:]
#|         trace.ajouter({
#|             "tour": etat["tours"],
#|             "pensee": etat["pensee"],
#|             "outil": "",
#|             "entree": "",
#|             "observation": Rien,
#|             "reponse": reponse,
#|         })
#|         retourner {"messages": memoire.messages(), "trace": trace, "termine": Vrai}
#|
#|     def graphe(soi):
#|         """Construit (une fois) et renvoie le graphe langgraph finalisé de l'agent."""
#|         si soi._graphe == Rien:
#|             constructeur = langgraph.GrapheEtat({}, soi.nom)
#|             constructeur.ajouter_noeud("raisonner", soi._noeud_raisonner)
#|             constructeur.ajouter_noeud("agir", soi._noeud_agir)
#|             constructeur.ajouter_noeud("terminer", soi._noeud_terminer)
#|             constructeur.ajouter_arete(langgraph.DEBUT, "raisonner")
#|             constructeur.ajouter_arete_conditionnelle(
#|                 "raisonner",
#|                 soi._router_apres_raisonnement,
#|                 {"agir": "agir", "terminer": "terminer"},
#|             )
#|             constructeur.ajouter_arete("agir", "raisonner")
#|             constructeur.ajouter_arete("terminer", langgraph.FIN)
#|             soi._graphe = constructeur.finaliser()
#|         retourner soi._graphe
#|
#|     def diagramme_mermaid(soi):
#|         """Diagramme Mermaid du graphe de l'agent (raisonner, agir, terminer)."""
#|         retourner soi.graphe().diagramme_mermaid()
#|
#|     def _finaliser(soi, final):
#|         si final.obtenir("reponse", Rien) == Rien:
#|             si "__interrompu__" dans final:
#|                 lever ErreurValeur(
#|                     "graphe interrompu avant « " + chaine(final["__interrompu__"])
#|                     + " » : reprenez avec agent.reprendre(...)"
#|                 )
#|             lever ErreurValeur("le graphe s'est arrêté sans réponse finale")
#|         gardes = []
#|         pour element dans final["messages"]:
#|             si element["role"] != ROLE_PENSEE et element["role"] != ROLE_OBSERVATION:
#|                 gardes.ajouter({"role": element["role"], "contenu": element["contenu"]})
#|         soi.memoire.remplacer(gardes)
#|         retourner {
#|             "reponse": final["reponse"],
#|             "tours": final["tours"],
#|             "trace": _copier_valeur(final["trace"]),
#|             "messages": soi.memoire.messages(),
#|         }
#|
#|     def demander(soi, message, options=Rien):
#|         """Envoie un message, déroule la boucle raisonner-agir et renvoie le résultat.
#|
#|         Le message est ajouté à la mémoire de conversation ; à la fin, les rôles
#|         internes pensee et observation sont retirés de la mémoire (ils restent
#|         dans trace) et les autres rôles sont conservés. Si l'échange échoue ou
#|         est interrompu avant la réponse finale, la mémoire est remise dans son
#|         état précédent.
#|         Renvoie {"reponse", "tours", "trace", "messages"}.
#|         options est transmis à invoke de langgraph (memoire de points de
#|         contrôle, fil, limite, interruption_avant, sur_etape).
#|         """
#|         _verifier_texte(message, "le message")
#|         si options != Rien et type(options) != type({}):
#|             lever ErreurType("options doit être un dictionnaire")
#|         opts = {}
#|         si options != Rien:
#|             opts = options.copier()
#|         si opts.obtenir("memoire", Rien) != Rien et opts.obtenir("fil", Rien) == Rien:
#|             lever ErreurValeur("indiquez fil avec memoire pour enregistrer les points de contrôle")
#|         si non ("limite" dans opts):
#|             opts["limite"] = 2 * soi.max_tours + 3
#|         avant = soi.memoire.messages()
#|         soi.memoire.utilisateur(message)
#|         etat_initial = {
#|             "question": message,
#|             "messages": soi.memoire.messages(),
#|             "outils": soi.boite.descriptions(),
#|             "tours": 0,
#|             "trace": [],
#|             "pensee": "",
#|             "observation": Rien,
#|             "reponse": Rien,
#|             "outil": "",
#|             "entree": "",
#|             "termine": Faux,
#|         }
#|         essayer:
#|             final = soi.graphe().invoke(etat_initial, opts)
#|             retourner soi._finaliser(final)
#|         sauf Erreur comme erreur:
#|             soi.memoire.remplacer(avant)
#|             lever erreur
#|
#|     def reprendre(soi, fil, mises_a_jour=Rien, options=Rien):
#|         """Reprend un fil suspendu, met à jour la mémoire et renvoie le résultat.
#|
#|         options doit contenir une Memoire de points de contrôle dans « memoire ».
#|         mises_a_jour est fusionné dans l'état avant de continuer. La mémoire de
#|         conversation est remplacée par les messages du fil repris, sans les
#|         rôles internes pensee et observation. Renvoie {"reponse", "tours",
#|         "trace", "messages"}.
#|         """
#|         si options != Rien et type(options) != type({}):
#|             lever ErreurType("options doit être un dictionnaire")
#|         opts = {}
#|         si options != Rien:
#|             opts = options.copier()
#|         si opts.obtenir("memoire", Rien) == Rien:
#|             lever ErreurValeur("reprendre attend une Memoire de points de contrôle dans options")
#|         si non ("limite" dans opts):
#|             opts["limite"] = 2 * soi.max_tours + 3
#|         final = soi.graphe().reprendre(fil, mises_a_jour, opts)
#|         retourner soi._finaliser(final)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
