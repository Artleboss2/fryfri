# agents

Agents à outils, mémoire de conversation et boucle raisonner-agir en **Frython pur**, inspirés des agents de `LangChain` (schéma ReAct) et construits sur le paquet fryfri `langgraph`.

> **Projet non officiel.** Ce paquet a été écrit par Arthur Godart (@Artleboss2). Il n'est ni publié, ni approuvé par LangChain, LangGraph ou leurs auteurs, et il ne provient pas de leurs dépôts. « LangChain » et « LangGraph » appartiennent à leurs propriétaires respectifs. C'est une réimplémentation pédagogique en Frython, sans dépendance externe ni service externe : le raisonneur est une fonction Frython que vous fournissez (aucun modèle de langage n'est appelé).

## Installation

Le paquet s'appuie sur `langgraph` (paquet fryfri non officiel) : installez-le d'abord.

```bash
frython --install langgraph
frython --install agents
```

Puis, dans un programme Frython :

```python
importer langgraph
importer agents
```

## Fonctionnement

Un agent reçoit un message et répète une boucle jusqu'à une réponse finale :

1. **Raisonner** : la fonction `raisonneur(etat)` de l'utilisateur lit l'état et décide soit d'appeler un outil, soit de répondre.
2. **Agir** : si un outil est demandé, l'agent appelle sa fonction avec l'entrée texte. Une erreur d'outil ou un nom d'outil inconnu devient une observation `Erreur : ...` ; la boucle continue.
3. **Observer** : le résultat texte est ajouté aux messages, puis l'agent revient à l'étape 1.

La boucle est un graphe d'états `langgraph` : nœuds `raisonner`, `agir` et `terminer`, avec un routage conditionnel depuis `raisonner` et une arête `agir → raisonner`. `agent.graphe()` renvoie le graphe finalisé de langgraph (`reprendre`, `diagramme_mermaid`, et `invoke`/`flux` pour un usage avancé avec l'état interne) et `agent.diagramme_mermaid()` son diagramme.

### Le raisonneur

`raisonneur(etat)` reçoit un dictionnaire (une copie) :

| Clé | Contenu |
|---|---|
| `question` | Le message envoyé par l'utilisateur pour cet échange. |
| `messages` | La conversation en cours : mémoire de l'agent, pensées et observations de l'échange. |
| `outils` | Liste `{"nom", "description"}` des outils disponibles. |
| `tours` | Nombre d'appels d'outils déjà faits dans cet échange (`0` au départ). |
| `trace` | Étapes déjà enregistrées (même format que `trace` du résultat, voir plus bas). |
| `pensee` | Pensée de la décision précédente, ou `""`. |
| `observation` | Résultat du dernier outil, ou `Rien` avant le premier outil. |
| `reponse` | `Rien` tant que la réponse finale n'est pas donnée. |
| `outil`, `entree` | Dernier outil demandé et son entrée, ou `""`. |

Le raisonneur renvoie un dictionnaire, avec une clé `pensee` facultative :

```python
# Appeler un outil
{"pensee": "Je double 21.", "outil": "double", "entree": "21"}

# Donner la réponse finale
{"pensee": "J'ai le résultat.", "reponse": "Le double de 21 est 42."}
```

- `entree` est facultative et vaut `""` par défaut ; c'est toujours une chaîne.
- Renvoyer à la fois `outil` et `reponse`, ou aucun des deux, lève `ErreurValeur`.
- `reponse` doit être un texte non vide ; une décision invalide lève `ErreurType` ou `ErreurValeur`.
- Au plus `max_tours` appels d'outils par échange (8 par défaut). Au-delà, l'agent lève `ErreurValeur` avec le message `limite de tours atteinte (N) sans réponse finale`.

## API

| Élément | Rôle |
|---|---|
| `Outil(nom, description, fonction)` | Un outil : `appeler(entree)` appelle `fonction(entree)` (résultat quelconque), `en_texte()` renvoie `nom : description`, attributs `.nom`, `.description`, `.fonction`. |
| `BoiteOutils(outils=Rien)` | Ensemble d'outils : `ajouter(outil)` (refuse un nom déjà pris), `obtenir(nom)`, `appeler(nom, entree)`, `contient(nom)`, `noms()` (triés), `descriptions()` (`{"nom", "description"}`), `texte()` (catalogue lisible), `taille()`. |
| `MemoireConversation()` | Mémoire de conversation : `ajouter(role, contenu)`, `utilisateur(contenu)`, `assistant(contenu)`, `pensee(contenu)`, `observation(contenu)`, `messages(role=Rien)`, `dernier(role=Rien)`, `taille(role=Rien)`, `texte(role=Rien)`, `remplacer(messages)`, `copier()`, `vider()`. |
| `ROLE_UTILISATEUR`, `ROLE_ASSISTANT`, `ROLE_PENSEE`, `ROLE_OBSERVATION` | Rôles prédéfinis : `"utilisateur"`, `"assistant"`, `"pensee"`, `"observation"`. |
| `Agent(raisonneur, outils=Rien, memoire=Rien, max_tours=8, nom="agent")` | Agent complet. `outils` accepte une `BoiteOutils`, une liste d'`Outil` ou `Rien` ; `memoire` accepte une `MemoireConversation` ou `Rien` (créée sinon). Attributs `.boite`, `.memoire`, `.raisonneur`, `.max_tours`, `.nom`. |
| `agent.ajouter_outil(outil)` | Ajoute un outil et renvoie l'agent. |
| `agent.demander(message, options=Rien)` | Déroule un échange et renvoie `{"reponse", "tours", "trace", "messages"}`. `options` est transmis à `invoke` de langgraph (`sur_etape`, `memoire` de points de contrôle, `fil`, `limite`, `interruption_avant`) ; dans `options`, la clé `memoire` désigne une `langgraph.Memoire` de points de contrôle, pas la mémoire de conversation de l'agent. |
| `agent.reprendre(fil, mises_a_jour=Rien, options=Rien)` | Reprend un fil suspendu avec une `langgraph.Memoire` de points de contrôle (clé `memoire` de `options`), applique `mises_a_jour`, met à jour la mémoire de conversation et renvoie `{"reponse", "tours", "trace", "messages"}`. |
| `agent.graphe()` | Graphe `langgraph` finalisé de l'agent : `reprendre`, `diagramme_mermaid`, et `invoke`/`flux` pour un usage avancé. `invoke` et `flux` attendent l'état interne complet (`question`, `messages`, `outils`, `tours`, `trace`, `pensee`, `observation`, `reponse`, `outil`, `entree`, `termine`) : préférez `demander` et `reprendre`. |
| `agent.diagramme_mermaid()` | Diagramme Mermaid du graphe (`raisonner`, `agir`, `terminer`). |

### Mémoire de conversation

`agent.memoire` garde les échanges entre les appels : les messages `utilisateur`, les réponses finales `assistant` et les rôles personnalisés (par exemple `systeme`) sont conservés. Les pensées (`pensee`) et les observations des outils restent dans `trace` et dans l'état du graphe ; ils ne sont pas conservés dans la mémoire après l'échange. Vous pouvez fournir une mémoire existante (`Agent(..., memoire=memoire)`) pour préremplir ou partager la conversation. Si un échange échoue ou est interrompu avant sa réponse finale, la mémoire est remise dans son état précédent.

### Résultat de `demander` et `reprendre`

- `reponse` : la réponse finale (texte).
- `tours` : nombre d'appels d'outils effectués (y compris les erreurs et les outils inconnus).
- `trace` : liste des étapes. Chaque étape est un dictionnaire `{"tour", "pensee", "outil", "entree", "observation", "reponse"}` : `reponse` vaut `Rien` pour une étape d'outil (avec `tour` à partir de 1), et pour l'étape finale `outil`, `entree` valent `""` et `observation` vaut `Rien`.
- `messages` : copie des messages de la mémoire après l'échange.

### Points de contrôle

`agent.demander(message, {"memoire": points, "fil": "essai", "interruption_avant": ["agir"]})` suspend le graphe avant le nœud demandé et lève `ErreurValeur` (message contenant `interrompu`) ; la mémoire de conversation reste sans ce message. Le fil se reprend avec `agent.reprendre("essai", Rien, {"memoire": points})`, qui continue le graphe, met à jour la mémoire et renvoie `{"reponse", "tours", "trace", "messages"}`. Les clés `memoire` et `fil` sont obligatoires pour les points de contrôle ; `agent.demander` refuse une `Memoire` sans `fil`.

## Exemple

```frython
importer agents

def double(entree):
    retourner chaine(entier(entree) * 2)

def raisonneur(etat):
    si etat["observation"] == Rien:
        retourner {"pensee": "Je double 21.", "outil": "double", "entree": "21"}
    retourner {"pensee": "J'ai le résultat.", "reponse": "Le double de 21 est " + etat["observation"] + "."}

boite = agents.BoiteOutils([agents.Outil("double", "Double un nombre entier.", double)])
agent = agents.Agent(raisonneur, boite)
resultat = agent.demander("Quel est le double de 21 ?")
afficher(resultat["reponse"])     # Le double de 21 est 42.
afficher(resultat["tours"])       # 1
afficher(agent.memoire.taille())  # 2
afficher(agent.diagramme_mermaid())
```

## Démonstration

Après avoir installé `langgraph` et `agents`, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
