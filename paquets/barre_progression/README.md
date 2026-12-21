# barre_progression

Barres de progression, durées et débits en **Frython pur**, inspiré de `tqdm`.
Aucune dépendance, aucune impression directe : les fonctions renvoient du texte.

## Fonctions

| Fonction | Rôle |
|---|---|
| `formater_barre(actuel, total, largeur=30, rempli="█", vide="░")` | Barre `[████░░░░] 42 %`. |
| `formater_progression(...)` | Barre avec préfixe, suffixe, débit et temps restant. |
| `resume(actuel, total, ecoule, largeur, unite)` | Ligne complète : barre, compte, débit, reste. |
| `pourcentage(actuel, total)` | Avancement en pourcentage (0 à 100). |
| `formater_compte(actuel, total)` | Compte `3/10`. |
| `temps_restant(actuel, total, ecoule)` | Estimation en secondes, ou `Rien`. |
| `debit(actuel, ecoule)` | Éléments traités par seconde. |
| `formater_debit(actuel, ecoule, unite)` | Débit arrondi avec virgule française. |
| `formater_duree(secondes)` | `12 s`, `2 min 05 s`, `1 h 02 min 03 s`. |
| `phases(nombre, largeur)` | Liste de barres de 0 à `nombre`. |

## Exemple

```frython
importer barre_progression

afficher(barre_progression.formater_barre(3, 10))
afficher(barre_progression.resume(3, 10, 2.0, 20))
afficher(barre_progression.formater_duree(3725))
```
