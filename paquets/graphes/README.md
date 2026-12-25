# graphes

Graphes, parcours et plus courts chemins en **Frython pur**, inspiré de `networkx`.
Un graphe est un dictionnaire : chaque sommet associe un dictionnaire de ses voisins et de leurs poids.

## Fonctions

| Fonction | Rôle |
|---|---|
| `creer_graphe()` | Graphe vide. |
| `ajouter_sommet(graphe, sommet)` | Ajoute un sommet isolé. |
| `ajouter_arete(graphe, a, b, poids)` | Arête non orientée. |
| `ajouter_arc(graphe, a, b, poids)` | Arc orienté. |
| `depuis_aretes(liste)` | Construit un graphe depuis des couples `(a, b)` ou triplets `(a, b, poids)`. |
| `sommets(graphe)`, `voisins(graphe, sommet)`, `degre(graphe, sommet)` | Voisinage. |
| `aretes(graphe)`, `arcs(graphe)` | Liste des arêtes (sans doublon) ou des arcs. |
| `poids(graphe, a, b)` | Poids d'une arête ou d'un arc. |
| `parcours_largeur(graphe, depart)` / `parcours_profondeur(graphe, depart)` | Ordres de visite. |
| `distances(graphe, depart)` | Distances en nombre d'arêtes. |
| `chemin_court(graphe, depart, arrivee)` | Plus court chemin non pondéré, ou `Rien`. |
| `dijkstra(graphe, depart)` | Distances minimales pondérées. |
| `chemin_pondere(graphe, depart, arrivee)` | Couple `(distance, chemin)`, ou `Rien`. |
| `composantes(graphe)`, `est_connecte(graphe)` | Composantes connexes. |
| `contient_cycle(graphe)` | Détection de cycle (graphe non orienté). |
| `tri_topologique(graphe)` | Tri topologique d'un graphe orienté sans cycle. |
| `matrice_adjacence(graphe, ordre)` | Matrice 0/1. |

## Exemple

```frython
importer graphes

g = graphes.depuis_aretes([("A", "B", 2), ("B", "C", 3), ("A", "C", 10)])
afficher(graphes.chemin_pondere(g, "A", "C"))
afficher(graphes.parcours_largeur(g, "A"))
```

## Licence

MIT.
