# donnees_fictives

Générateur reproductible de fausses données françaises en **Frython pur**, inspiré de `Faker`.
Aucune dépendance externe : deux générateurs créés avec la même graine produisent la même suite.

## Classe `Generateur`

`Generateur(graine=0)` — `creer(graine)` est un raccourci. `reinitialiser(graine)` remet le compteur
à zéro (même graine par défaut).

| Méthode | Rôle |
|---|---|
| `prenom()`, `nom()`, `nom_complet()` | Identité fictive. |
| `ville()`, `code_postal()`, `rue()`, `adresse()` | Adresse postale fictive. |
| `email()` | Courriel en domaine réservé `.test` (accents retirés). |
| `telephone()` | Mobile fictif `06 XX XX XX XX`. |
| `societe()`, `produit()`, `couleur()`, `prix(minimum, maximum)` | Données commerciales. |
| `date_naissance(age_min, age_max, annee_reference)` | Date `JJ/MM/AAAA`. |
| `mot()`, `phrase(nombre_mots)`, `paragraphe(nombre_phrases)` | Texte français. |
| `adresse_ip()`, `identifiant(prefixe)` | Identifiants techniques. |
| `personne()` | Dictionnaire cohérent prenom, nom, email, telephone, adresse, ville, date_naissance. |
| `echantillon(liste, nombre)` | Éléments distincts tirés sans modifier la liste. |

## Exemple

```frython
importer donnees_fictives

generateur = donnees_fictives.Generateur(42)
afficher(generateur.personne())
afficher(generateur.societe(), generateur.adresse())
afficher(generateur.phrase(8))
```

## Licence

MIT.
