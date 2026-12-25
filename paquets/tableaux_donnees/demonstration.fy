importer tableaux_donnees

"""Démonstration du paquet tableaux_donnees."""

ventes = [
    {"ville": "Paris", "produit": "clavier", "mois": "janvier", "montant": 120},
    {"ville": "Lyon", "produit": "souris", "mois": "janvier", "montant": 40},
    {"ville": "Paris", "produit": "écran", "mois": "février", "montant": 300},
    {"ville": "Lille", "produit": "clavier", "mois": "février", "montant": 90},
    {"ville": "Lyon", "produit": "écran", "mois": "février", "montant": 250}
]

afficher("Colonnes :", tableaux_donnees.colonnes(ventes))
afficher("Total :", tableaux_donnees.somme_colonne(ventes, "montant"), "€")
afficher("Moyenne :", tableaux_donnees.moyenne_colonne(ventes, "montant"), "€")
afficher("Paris :")
afficher(tableaux_donnees.formater(tableaux_donnees.filtrer(ventes, "ville", "Paris")))
afficher("Tri par montant :")
afficher(tableaux_donnees.formater(tableaux_donnees.trier_par(ventes, "montant", Vrai), ["produit", "ville", "montant"]))
afficher("Total par ville :", tableaux_donnees.resumer_groupe(ventes, "ville", "montant", "somme"))
afficher("Tableau croisé ville × mois :")
afficher(tableaux_donnees.formater(tableaux_donnees.pivoter(ventes, "ville", "mois", "montant")))

avec_prix = tableaux_donnees.ajouter_colonne(ventes, "tva", lambda ligne: arrondir(ligne["montant"] * 0.2, 2))
afficher("Avec TVA :")
afficher(tableaux_donnees.formater(tableaux_donnees.tete(avec_prix, 2), ["ville", "montant", "tva"]))

produits = [
    {"produit": "clavier", "categorie": "périphérique"},
    {"produit": "écran", "categorie": "affichage"}
]
joint = tableaux_donnees.joindre(ventes, produits, "produit")
afficher("Jointure :", longueur(joint), "lignes |", joint[0]["categorie"])
afficher("Statistiques :", tableaux_donnees.statistiques(ventes, "montant"))
afficher("Valeurs distinctes :", tableaux_donnees.unique(ventes, "ville"))
afficher("Comptes :", tableaux_donnees.compter_valeurs(ventes, "ville"))

affirmer(tableaux_donnees.somme_colonne(ventes, "montant") == 800)
affirmer(longueur(tableaux_donnees.filtrer(ventes, "ville", "Paris")) == 2)
affirmer(tableaux_donnees.trier_par(ventes, "montant")[0]["montant"] == 40)
affirmer(tableaux_donnees.resumer_groupe(ventes, "ville", "montant", "somme")["Lyon"] == 290)
affirmer(tableaux_donnees.statistiques(ventes, "montant")["maximum"] == 300)
affirmer(tableaux_donnees.renommer_colonne(ventes, "ville", "cité")[0]["cité"] == "Paris")
affirmer(longueur(tableaux_donnees.joindre(ventes, produits, "produit")) == 4)
afficher("tableaux_donnees : démonstration OK")
