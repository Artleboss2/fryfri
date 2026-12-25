# schemas

Validation de dictionnaires avec un schéma en **Frython pur**, inspiré de `pydantic`.
Aucune dépendance externe.

## Constructeurs de champs

| Fonction | Rôle |
|---|---|
| `champ_chaine(obligatoire, defaut, min_longueur, max_longueur)` | Texte avec bornes de longueur. |
| `champ_entier(obligatoire, defaut, minimum, maximum, forcer)` | Entier borné ; `forcer` accepte `"42"`. |
| `champ_decimal(obligatoire, defaut, minimum, maximum, forcer)` | Décimal borné ; `forcer` accepte `"42.5"`. |
| `champ_booleen(obligatoire, defaut, forcer)` | Booléen ; `forcer` accepte oui/non, vrai/faux, 1/0. |
| `champ_choix(choix, obligatoire, defaut)` | Valeur parmi une liste. |
| `champ_liste(element, obligatoire, defaut)` | Liste dont chaque élément suit un champ. |
| `champ_dictionnaire(obligatoire, defaut)` | Dictionnaire libre. |
| `champ_personnalise(verificateur, message, obligatoire, defaut)` | Validé par une fonction `valeur → booléen`. |

## Validation

| Fonction | Rôle |
|---|---|
| `construire_modele(nom, champs)` | Crée un modèle nommé. |
| `valider(modele, donnees)` | Renvoie `{"valide", "donnees", "erreurs"}` ; `erreurs` contient `{"champ", "message"}`. |
| `valider_ou_lever(modele, donnees)` | Renvoie les données validées ou lève `ErreurValeur`. |
| `formater_erreurs(resultat)` | Texte des erreurs, une par ligne. |

Un champ obligatoire absent ou une valeur invalide produit une erreur ; un champ facultatif absent
ne figure pas dans `donnees`. Les éléments de liste sont signalés par un chemin comme `scores[1]`.

## Exemple

```frython
importer schemas

modele = schemas.construire_modele("utilisateur", {
    "nom": schemas.champ_chaine(min_longueur=2),
    "age": schemas.champ_entier(minimum=0, forcer=Vrai),
    "role": schemas.champ_choix(["admin", "membre"], defaut="membre")
})
resultat = schemas.valider(modele, {"nom": "Ada", "age": "36"})
afficher(resultat["valide"], resultat["donnees"])
afficher(schemas.formater_erreurs(resultat))
```

## Licence

MIT.
