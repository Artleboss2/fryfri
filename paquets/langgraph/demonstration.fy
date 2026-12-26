importer langgraph

"""Démonstration du paquet langgraph (non officiel, écrit par Artleboss2)."""

# 1. Graphe linéaire avec réducteur d'ajout.
def preparer(etat):
    retourner {"journal": ["préparé"], "total": 1}

def calculer(etat):
    retourner {"resultat": etat["total"] * 10, "journal": ["calculé"]}

g = langgraph.GrapheEtat({"journal": langgraph.reducteur_ajouter}, "linéaire")
g.ajouter_noeud("preparer", preparer).ajouter_noeud("calculer", calculer)
g.ajouter_arete(langgraph.DEBUT, "preparer").ajouter_arete("preparer", "calculer").ajouter_arete("calculer", langgraph.FIN)
lineaire = g.finaliser()
etat = lineaire.invoke({"journal": ["début"]})
afficher("Linéaire :", etat)
affirmer(etat["resultat"] == 10)
affirmer(etat["journal"] == ["début", "préparé", "calculé"])
trace = lineaire.flux({"journal": []})
afficher("Étapes du flux :", [etape["noeud"] pour etape in trace["etapes"]])
affirmer(trace["termine"] et longueur(trace["etapes"]) == 2)
affirmer(trace["etapes"][0]["noeud"] == "preparer" et trace["etapes"][1]["noeud"] == "calculer")

# 2. Routage conditionnel.
def verifier(etat):
    retourner {"journal": ["vérifié"]}

def router_score(etat):
    retourner "trouve" si etat["score"] >= 5 sinon "absent"

def repondre(etat):
    retourner {"message": "trouvé"}

def escalader(etat):
    retourner {"message": "escaladé", "journal": ["escalade"]}

g2 = langgraph.GrapheEtat({"journal": langgraph.reducteur_ajouter}, "conditionnel")
g2.ajouter_noeud("verifier", verifier).ajouter_noeud("repondre", repondre).ajouter_noeud("escalader", escalader)
g2.ajouter_arete(langgraph.DEBUT, "verifier")
g2.ajouter_arete_conditionnelle("verifier", router_score, {"trouve": "repondre", "absent": "escalader"})
g2.ajouter_arete("repondre", langgraph.FIN).ajouter_arete("escalader", langgraph.FIN)
conditionnel = g2.finaliser()
bon = conditionnel.invoke({"score": 7, "journal": []})
afficher("Score 7 :", bon)
affirmer(bon["message"] == "trouvé" et bon["journal"] == ["vérifié"])
faible = conditionnel.invoke({"score": 2, "journal": []})
afficher("Score 2 :", faible)
affirmer(faible["message"] == "escaladé")
affirmer(faible["journal"] == ["vérifié", "escalade"])
diagramme = conditionnel.diagramme_mermaid()
afficher(diagramme)
affirmer("graph TD" dans diagramme)
affirmer("DEBUT --> verifier" dans diagramme)
affirmer("repondre" dans diagramme et "escalader" dans diagramme)

# 3. Branches parallèles avec réducteurs ajouter et additionner.
def branche_a(etat):
    retourner {"resultats": ["a"]}

def branche_b(etat):
    retourner {"resultats": ["b"], "total": 2}

def fusionner(etat):
    retourner {"fusion": longueur(etat["resultats"])}

g3 = langgraph.GrapheEtat({"resultats": langgraph.reducteur_ajouter, "total": langgraph.reducteur_additionner}, "parallèle")
g3.ajouter_noeud("a", branche_a).ajouter_noeud("b", branche_b).ajouter_noeud("fusion", fusionner)
g3.ajouter_arete(langgraph.DEBUT, "a").ajouter_arete(langgraph.DEBUT, "b")
g3.ajouter_arete("a", "fusion").ajouter_arete("b", "fusion")
g3.ajouter_arete("fusion", langgraph.FIN)
parallele = g3.finaliser()
resultat = parallele.invoke({"total": 1})
afficher("Parallèle :", resultat)
affirmer(resultat["resultats"] == ["a", "b"])
affirmer(resultat["total"] == 3)
affirmer(resultat["fusion"] == 2)

# 4. Cycle contrôlé par condition et limite de superpositions.
def boucle(etat):
    retourner {"n": etat.obtenir("n", 0) + 1}

def router_boucle(etat):
    retourner "encore" si etat["n"] < 3 sinon "stop"

g4 = langgraph.GrapheEtat()
g4.ajouter_noeud("boucle", boucle)
g4.ajouter_arete(langgraph.DEBUT, "boucle")
g4.ajouter_arete_conditionnelle("boucle", router_boucle, {"encore": "boucle", "stop": langgraph.FIN})
cyclique = g4.finaliser()
resultat = cyclique.invoke({})
afficher("Cycle :", resultat)
affirmer(resultat["n"] == 3)
erreur = Faux
essayer:
    cyclique.invoke({}, {"limite": 2})
sauf ErreurValeur:
    erreur = Vrai
affirmer(erreur)

# 5. Suspension, mémoire de points de contrôle et reprise.
def e1(etat):
    retourner {"etapes": ["e1"]}

def e2(etat):
    retourner {"etapes": ["e2"], "note": etat["note"] + " puis e2"}

def e3(etat):
    retourner {"etapes": ["e3"], "fini": Vrai}

g5 = langgraph.GrapheEtat({"etapes": langgraph.reducteur_ajouter})
g5.ajouter_noeud("e1", e1).ajouter_noeud("e2", e2).ajouter_noeud("e3", e3)
g5.ajouter_arete(langgraph.DEBUT, "e1").ajouter_arete("e1", "e2").ajouter_arete("e2", "e3").ajouter_arete("e3", langgraph.FIN)
memoire_graphe = g5.finaliser()
memoire = langgraph.Memoire()
options = {"memoire": memoire, "fil": "fil-1", "interruption_avant": ["e2"]}
suspendu = memoire_graphe.invoke({"note": "départ", "etapes": []}, options)
afficher("Suspendu :", suspendu)
affirmer(suspendu["__interrompu__"] == "e2")
affirmer(suspendu["etapes"] == ["e1"])
affirmer(non ("fini" dans suspendu))
reprise = memoire_graphe.reprendre("fil-1", {"note": "validé par humain"}, {"memoire": memoire})
afficher("Reprise :", reprise)
affirmer(reprise["etapes"] == ["e1", "e2", "e3"])
affirmer(reprise["note"] == "validé par humain puis e2")
affirmer(reprise["fini"] == Vrai)
affirmer(longueur(memoire.historique("fil-1")) >= 3)
affirmer(memoire.fils() == ["fil-1"])
point = memoire_graphe.point(memoire, "fil-1")
affirmer(point["termine"] == Vrai)
memoire_graphe.invoke(Rien, {"memoire": memoire, "fil": "fil-1"})
final = memoire_graphe.invoke(Rien, {"memoire": memoire, "fil": "fil-1"})
afficher("État du fil relu :", final)
affirmer(final["fini"] == Vrai et final["etapes"] == ["e1", "e2", "e3"])
memoire.oublier("fil-1")
affirmer(memoire.charger("fil-1") == Rien et longueur(memoire.fils()) == 0)
memoire_flux = langgraph.Memoire()
memoire_graphe.invoke({"note": "départ", "etapes": []}, {"memoire": memoire_flux, "fil": "fil-2", "interruption_avant": ["e2"]})
trace_reprise = memoire_graphe.flux(Rien, {"memoire": memoire_flux, "fil": "fil-2"})
afficher("Flux après reprise :", [etape["noeud"] pour etape dans trace_reprise["etapes"]])
affirmer(trace_reprise["termine"] == Vrai)
affirmer([etape["noeud"] pour etape dans trace_reprise["etapes"]] == ["e2", "e3"])
affirmer(trace_reprise["etat"]["fini"] == Vrai)

# 6. Réducteurs directs.
afficher("Fusionner :", langgraph.reducteur_fusionner({"a": 1}, {"b": 2}))
afficher("Unique :", langgraph.reducteur_unique([1, 2], [2, 3]))
afficher("Maximum :", langgraph.reducteur_maximum(4, 9), "Minimum :", langgraph.reducteur_minimum(4, 9))
affirmer(langgraph.reducteur_fusionner({"a": 1}, {"b": 2}) == {"a": 1, "b": 2})
affirmer(langgraph.reducteur_unique([1, 2], [2, 3]) == [1, 2, 3])
affirmer(langgraph.reducteur_maximum(4, 9) == 9 and langgraph.reducteur_minimum(4, 9) == 4)
affirmer(langgraph.reducteur_additionner(Rien, 5) == 5)
afficher("langgraph : démonstration OK")
