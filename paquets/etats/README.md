# etats

Machines à états finis : transitions, gardes, actions, historique et diagramme Mermaid.

## Installation

```bash
fryfri --installer etats
```

Puis, dans un programme Frython :

```python
importer etats
```

## API

- `MachineEtats(etat_initial, nom="machine")` : crée la machine avec son état initial.
  - `ajouter_etat(nom)` : ajoute un état.
  - `ajouter_transition(depuis, vers, evenement, action=Rien, garde=Rien)` : ajoute une transition (unique par couple départ + événement).
  - `declencher(evenement, contexte=Rien)` : exécute la garde puis l'action et renvoie le nouvel état. Lève `ErreurValeur` avec les états de départ possibles si la transition est impossible.
  - `peut_declencher(evenement, contexte=Rien)` : `Vrai` si la transition existe et que la garde l'accepte.
  - `evenements_possibles(contexte=Rien)` : événements acceptés depuis l'état courant.
  - `etat_courant()`, `etats()`, `transitions()`, `historique()`, `reinitialiser()`.
  - `etats_atteignables()`, `est_atteignable(etat)`, `verifier()` : cohérence (états et transitions inatteignables).
  - `diagramme_mermaid()` : diagramme `stateDiagram-v2`.

La garde et l'action reçoivent le `contexte` fourni. Une garde qui renvoie une valeur vraie autorise la transition. Si l'action lève une erreur, l'état courant ne change pas.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
