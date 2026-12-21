#@@FRYFRI:PAQUET pourcentages@@
# ==========================================================================
# FRYFRI — paquet « pourcentages »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/pourcentages/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer pourcentages » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_pourcentages():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "pourcentages")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "pourcentages.fy")
    si fichiers.existe(ancien):
        fichiers.effacer(ancien)
    si fichiers.existe(dossier):
        fichiers.effacer(dossier)
    fichiers.creer_dossier(dossier)
    courant = Rien
    contenu = []
    pour ligne dans lignes:
        ligne = ligne.remplacer("\r", "")
        si ligne.commencer_par("#@@FRYFRI:FICHIER "):
            morceau = ligne[18:]
            courant = morceau[0:longueur(morceau) - 2]
            contenu = []
        sinonsi ligne == "#@@FRYFRI:FIN_FICHIER@@":
            si courant != Rien:
                cible = fichiers.joindre(dossier, courant)
                parent = fichiers.dossier_parent(cible)
                si non fichiers.existe(parent):
                    fichiers.creer_dossier(parent)
                fichiers.ecrire_texte(cible, "\n".joindre(contenu) + "\n")
                courant = Rien
                contenu = []
        sinonsi courant != Rien:
            si ligne.commencer_par("#| "):
                contenu.append(ligne[3:])
            sinonsi ligne == "#|":
                contenu.append("")
            sinon:
                contenu.append(ligne)

installer_pourcentages()
afficher("Paquet « pourcentages » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER pourcentages.fy@@
#| """Paquet pourcentages : proportions, remises, taxes et finance simple.
#|
#| Utilisation :
#|     importer pourcentages
#|     afficher(pourcentages.remise(100, 20))
#| """
#|
#| de pourcentages.proportions importer pourcentage, appliquer, remise, augmentation, variation, taux_remise, retirer_taux
#| de pourcentages.finance importer interet_simple, valeur_acquise_simple, interet_compose, interets_gagnes_composes, montant_tva, montant_ttc, montant_ht_depuis_ttc, mensualite_pret
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER finance.fy@@
#| """Intérêts simples et composés, taxes et mensualités de prêt."""
#|
#|
#| def interet_simple(capital, taux_annuel, annees):
#|     """Intérêt simple gagné : capital * taux * années / 100."""
#|     retourner capital * taux_annuel / 100 * annees
#|
#|
#| def valeur_acquise_simple(capital, taux_annuel, annees):
#|     """Capital plus intérêts simples."""
#|     retourner capital + interet_simple(capital, taux_annuel, annees)
#|
#|
#| def interet_compose(capital, taux_annuel, annees, periodes_par_an=1):
#|     """Valeur acquise avec intérêts composés."""
#|     si capital < 0:
#|         lever ErreurValeur("le capital doit être positif")
#|     si periodes_par_an <= 0:
#|         lever ErreurValeur("le nombre de périodes par an doit être positif")
#|     taux_periode = taux_annuel / 100 / periodes_par_an
#|     nombre_periodes = annees * periodes_par_an
#|     retourner capital * (1 + taux_periode) ** nombre_periodes
#|
#|
#| def interets_gagnes_composes(capital, taux_annuel, annees, periodes_par_an=1):
#|     """Intérêts gagnés, capital final moins capital initial."""
#|     retourner interet_compose(capital, taux_annuel, annees, periodes_par_an) - capital
#|
#|
#| def montant_tva(montant_ht, taux_tva):
#|     """Montant de la taxe (TVA/TPS-TVQ) sur un montant hors taxes."""
#|     si montant_ht < 0:
#|         lever ErreurValeur("le montant doit être positif")
#|     retourner montant_ht * taux_tva / 100
#|
#|
#| def montant_ttc(montant_ht, taux_tva):
#|     """Montant toutes taxes comprises."""
#|     retourner montant_ht + montant_tva(montant_ht, taux_tva)
#|
#|
#| def montant_ht_depuis_ttc(montant_ttc, taux_tva):
#|     """Retrouve le montant hors taxes à partir du montant TTC."""
#|     si taux_tva <= -100:
#|         lever ErreurValeur("le taux de taxe doit être supérieur à -100")
#|     retourner montant_ttc / (1 + taux_tva / 100)
#|
#|
#| def mensualite_pret(capital, taux_annuel, mois):
#|     """Mensualité constante d'un prêt amortissable."""
#|     si capital <= 0:
#|         lever ErreurValeur("le capital doit être strictement positif")
#|     si mois <= 0:
#|         lever ErreurValeur("la durée en mois doit être strictement positive")
#|     si taux_annuel < 0:
#|         lever ErreurValeur("le taux annuel doit être positif")
#|     taux_mensuel = taux_annuel / 100 / 12
#|     si taux_mensuel == 0:
#|         retourner capital / mois
#|     facteur = (1 + taux_mensuel) ** mois
#|     retourner capital * taux_mensuel * facteur / (facteur - 1)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:FICHIER proportions.fy@@
#| """Calculs de pourcentages, remises, augmentations et variations."""
#|
#|
#| def pourcentage(partie, total):
#|     """Part d'une partie dans un total, exprimée en pourcentage."""
#|     si total == 0:
#|         lever ErreurDivisionZero("le total ne peut pas être nul")
#|     retourner partie / total * 100
#|
#|
#| def appliquer(valeur, taux):
#|     """Calcule valeur * taux / 100."""
#|     retourner valeur * taux / 100
#|
#|
#| def remise(prix, taux):
#|     """Applique une remise en pourcentage et renvoie le prix remisé."""
#|     si taux < 0 ou taux > 100:
#|         lever ErreurValeur("le taux de remise doit être compris entre 0 et 100")
#|     retourner prix - appliquer(prix, taux)
#|
#|
#| def augmentation(prix, taux):
#|     """Applique une augmentation en pourcentage et renvoie le nouveau prix."""
#|     si taux < 0:
#|         lever ErreurValeur("le taux d'augmentation doit être positif")
#|     retourner prix + appliquer(prix, taux)
#|
#|
#| def variation(valeur_initiale, valeur_finale):
#|     """Variation relative en pourcentage (positive pour une hausse)."""
#|     si valeur_initiale == 0:
#|         lever ErreurDivisionZero("la valeur initiale ne peut pas être nulle")
#|     retourner (valeur_finale - valeur_initiale) / valeur_initiale * 100
#|
#|
#| def taux_remise(prix_initial, prix_final):
#|     """Pourcentage de remise entre un prix initial et un prix final."""
#|     si prix_initial == 0:
#|         lever ErreurDivisionZero("le prix initial ne peut pas être nul")
#|     retourner (prix_initial - prix_final) / prix_initial * 100
#|
#|
#| def retirer_taux(valeur_ttc, taux):
#|     """Retire un taux (par exemple une taxe) d'une valeur TTC."""
#|     si taux <= -100:
#|         lever ErreurValeur("le taux doit être supérieur à -100")
#|     retourner valeur_ttc / (1 + taux / 100)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
