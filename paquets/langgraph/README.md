# langgraph

Graphes d'états, routage conditionnel, branches parallèles, points de contrôle et reprise en **Frython pur**, inspiré de `LangGraph`.

> **Projet non officiel.** Ce paquet a été écrit par Arthur Godart (@Artleboss2). Il n'est ni publié, ni approuvé par le projet LangGraph officiel, et il ne provient pas de son dépôt. « LangGraph » appartient à ses propriétaires respectifs. C'est une réimplémentation pédagogique en Frython, sans dépendance externe ni service externe (pas de base de données : la mémoire des points de contrôle est en RAM).

## Fonctions

| Fonction | Rôle |
|---|---|
| `DEBUT`, `FIN` | Constantes désignant le point de départ et la fin du graphe. |
| `reducteur_remplacer(ancien, nouveau)` | Remplace la valeur de l'état (comportement par défaut). |
| `reducteur_ajouter(ancien, nouveau)` | Concatène des listes (ou ajoute une valeur à une liste). |
| `reducteur_unique(ancien, nouveau)` | Concatène des listes en retirant les doublons. |
| `reducteur_fusionner(ancien, nouveau)` | Fusionne deux dictionnaires. |
| `reducteur_additionner(ancien, nouveau)` | Additionne des nombres (`Rien` vaut 0). |
| `reducteur_maximum(ancien, nouveau)`, `reducteur_minimum(ancien, nouveau)` | Garde le plus grand ou le plus petit nombre. |
| `Memoire()` | Stocke les points de contrôle par fil : `sauvegarder(fil, instantané)`, `charger(fil)`, `historique(fil)`, `fils()`, `oublier(fil)`. |
| `GrapheEtat(reducteurs, nom)` | Graphe à construire : `ajouter_noeud(nom, fonction)`, `ajouter_arete(depart, arrivee)`, `ajouter_arete_conditionnelle(depart, routeur, correspondance)`, `definir_entree(nom)`, `diagramme_mermaid()`, `finaliser()`. |
| `GrapheCompile` (graphe finalisé) | Graphe prêt à l'emploi : `invoke(etat, options)`, `flux(etat, options)`, `reprendre(fil, mises_a_jour, options)`, `point(memoire, fil)`, `diagramme_mermaid()`. |
| `invoke(etat_initial, options)` | Exécute le graphe et renvoie l'état final. `options` : `memoire`, `fil`, `limite`, `interruption_avant`, `sur_etape`. |
| `reprendre(fil, mises_a_jour, options)` | Reprend un fil suspendu après un arrêt (validations humaines, par exemple). |
| `flux(etat_initial, options)` | Renvoie les étapes détaillées : `{"etapes", "etat", "interrompu", "termine"}`. |
| `diagramme_mermaid()` | Produit un diagramme Mermaid du graphe (nœuds, arêtes, routages conditionnels). |

## Exemple

```frython
importer langgraph

def verifier(etat):
    retourner {"journal": ["vérifié"]}

def router(etat):
    retourner "ok" si etat["score"] >= 5 sinon "ko"

def repondre(etat):
    retourner {"message": "trouvé"}

def escalader(etat):
    retourner {"message": "escaladé"}

graphe = langgraph.GrapheEtat({"journal": langgraph.reducteur_ajouter}, "exemple")
graphe.ajouter_noeud("verifier", verifier)
graphe.ajouter_noeud("repondre", repondre)
graphe.ajouter_noeud("escalader", escalader)
graphe.ajouter_arete(langgraph.DEBUT, "verifier")
graphe.ajouter_arete_conditionnelle("verifier", router, {"ok": "repondre", "ko": "escalader"})
graphe.ajouter_arete("repondre", langgraph.FIN)
graphe.ajouter_arete("escalader", langgraph.FIN)

application = graphe.finaliser()
afficher(application.invoke({"score": 7, "journal": []}))   # message : trouvé
afficher(application.diagramme_mermaid())
```

Un nœud reçoit une copie de l'état et renvoie un dictionnaire de mises à jour. Chaque clé est fusionnée par son réducteur (`GrapheEtat(reducteurs)`), par défaut `reducteur_remplacer`. Plusieurs nœuds peuvent être actifs au même niveau (arêtes depuis `DEBUT` ou vers un même nœud depuis plusieurs branches) et forment une branche parallèle.

Pour suspendre un graphe avant certains nœuds, passez `{"memoire": memoire, "fil": "fil-1", "interruption_avant": ["noeud"]}` : l'état renvoyé contient la clé `__interrompu__`. `reprendre("fil-1", mises_a_jour, {"memoire": memoire})` applique ensuite les mises à jour et continue le fil. La limite de superpositions (`limite`, 25 par défaut) arrête les cycles trop longs avec `ErreurValeur`.

## Licence

MIT.
