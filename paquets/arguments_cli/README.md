# arguments_cli

Analyse d'arguments de ligne de commande en **Frython pur**, inspirée de `argparse` et `click`.
Aucune dépendance externe.

## Fonctions

| Fonction | Rôle |
|---|---|
| `analyser(arguments, specification, positionnels_attendus)` | Analyse une liste d'arguments et renvoie un dictionnaire (options, valeurs par défaut, `positionnels`). |
| `decouper_ligne(commande)` | Découpe une ligne de commande en jetons, guillemets et échappements respectés. |
| `formater_aide(specification, description, programme)` | Texte d'aide lisible (alias, type, choix, défaut, obligatoire). |

## Spécification d'une option

```frython
specification = {
    "sortie": {"alias": "-s", "defaut": "resultat.txt", "description": "Fichier de sortie", "valeur": "CHEMIN"},
    "nombre": {"type": "entier", "defaut": 10},          # type : chaine (défaut), entier, decimal
    "verbeux": {"alias": "-v", "drapeau": Vrai},         # option booléenne sans valeur
    "format": {"choix": ["texte", "json"], "defaut": "texte"},
    "etiquette": {"alias": "-e", "multiple": Vrai},      # valeur répétable → liste
    "cle": {"obligatoire": Vrai}
}
```

Formes acceptées : `--nom valeur`, `--nom=valeur`, alias court `-n valeur`, fin des options avec `--`.
Les erreurs (option inconnue, valeur manquante, choix invalide, option obligatoire) lèvent `ErreurValeur`.

## Exemple

```frython
importer arguments_cli

spec = {"nombre": {"alias": "-n", "type": "entier", "defaut": 10}, "verbeux": {"alias": "-v", "drapeau": Vrai}}
resultat = arguments_cli.analyser(arguments_cli.decouper_ligne("-n 5 --verbeux fichier.txt"), spec, 1)
afficher(resultat["nombre"], resultat["verbeux"], resultat["positionnels"])
afficher(arguments_cli.formater_aide(spec, "Mon outil.", "mon_outil"))
```

## Licence

MIT.
