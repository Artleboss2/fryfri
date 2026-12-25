#@@FRYFRI:PAQUET donnees_fictives@@
# ==========================================================================
# FRYFRI — paquet « donnees_fictives »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/donnees_fictives/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer donnees_fictives » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_donnees_fictives():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "donnees_fictives")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "donnees_fictives.fy")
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

installer_donnees_fictives()
afficher("Paquet « donnees_fictives » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER donnees_fictives.fy@@
#| """Paquet donnees_fictives : générateur reproductible de fausses données.
#|
#| Inspiré de Faker, écrit en Frython pur. La classe Generateur produit des noms,
#| adresses, courriels, téléphones, sociétés, phrases et dates en français.
#| Deux générateurs créés avec la même graine produisent la même suite.
#|
#| Utilisation :
#|     importer donnees_fictives
#|     generateur = donnees_fictives.Generateur(42)
#|     afficher(generateur.personne())
#| """
#|
#| _PRENOMS = [
#|     "Amélie", "Antoine", "Camille", "Chloé", "Claire", "Élodie", "Émile",
#|     "Étienne", "Fanny", "Gabriel", "Hélène", "Hugo", "Inès", "Jade", "Julien",
#|     "Léa", "Léo", "Louis", "Lucie", "Manon", "Margaux", "Mathis", "Nicolas",
#|     "Noémie", "Olivier", "Paul", "Pauline", "Quentin", "Sarah", "Thomas",
#|     "Valentin", "Zoé"
#| ]
#|
#| _NOMS = [
#|     "Bernard", "Blanc", "Bonnet", "Chevalier", "Dubois", "Dufour", "Dupont",
#|     "Durand", "Faure", "Fontaine", "Fournier", "Garcia", "Garnier", "Girard",
#|     "Guerin", "Lambert", "Laurent", "Leblanc", "Lefebvre", "Leroy", "Marchand",
#|     "Martin", "Mercier", "Moreau", "Morin", "Muller", "Petit", "Renaud",
#|     "Rousseau", "Roux", "Simon", "Vincent"
#| ]
#|
#| _VILLES = [
#|     "Amiens", "Angers", "Besançon", "Bordeaux", "Brest", "Caen", "Clermont-Ferrand",
#|     "Dijon", "Grenoble", "Le Havre", "Le Mans", "Lille", "Limoges", "Lyon",
#|     "Marseille", "Montpellier", "Nantes", "Nice", "Nîmes", "Orléans", "Paris",
#|     "Perpignan", "Reims", "Rennes", "Rouen", "Saint-Étienne", "Strasbourg",
#|     "Toulon", "Toulouse", "Tours"
#| ]
#|
#| _RUES = [
#|     "des Acacias", "de la République", "Victor Hugo", "Jean Jaurès", "des Écoles",
#|     "du Marché", "de la Gare", "Pasteur", "Gambetta", "des Lilas", "du Moulin",
#|     "de l'Église", "Nationale", "des Tilleuls", "Émile Zola", "de Verdun"
#| ]
#|
#| _TYPES_VOIE = ["rue", "avenue", "boulevard", "place", "impasse", "allée"]
#|
#| _DOMAINES = ["exemple.test", "courriel.test", "boite.test"]
#| _PREFIXES_SOCIETE = ["Groupe", "Atelier", "Maison", "Cabinet", "Société", "Établissements"]
#| _NOMS_SOCIETE = ["Horizon", "Lumière", "Dupont", "Nord", "Soleil", "Rivière", "Manufacture", "Bellevue", "Étoile", "Cèdre"]
#| _COULEURS = ["rouge", "bleu", "vert", "jaune", "orange", "violet", "rose", "noir", "blanc", "gris", "turquoise", "marron"]
#| _PRODUITS = [
#|     "Chaise en bois", "Cafetière", "Vélo de ville", "Lampe de bureau", "Sac à dos",
#|     "Clavier mécanique", "Casque audio", "Montre connectée", "Tapis de souris",
#|     "Bouteille isotherme", "Carnet de notes", "Enceinte portable"
#| ]
#| _MOTS = [
#|     "le", "la", "les", "un", "une", "des", "maison", "jardin", "soleil", "pluie",
#|     "vent", "ville", "rivière", "montagne", "forêt", "chemin", "livre", "café",
#|     "matin", "soir", "nuit", "jour", "lumière", "ombre", "arbre", "fleur",
#|     "pierre", "eau", "feu", "terre", "ciel", "mer", "voile", "train", "gare",
#|     "route", "pont", "porte", "fenêtre", "table", "chaise", "pain", "fromage",
#|     "pomme", "poire", "cerise", "orage", "neige", "glace", "sable", "chanson",
#|     "histoire", "image", "papier", "crayon", "montre", "clé", "horloge"
#| ]
#|
#| _ACCENTS = {
#|     "à": "a", "â": "a", "ä": "a", "á": "a",
#|     "é": "e", "è": "e", "ê": "e", "ë": "e",
#|     "î": "i", "ï": "i", "í": "i",
#|     "ô": "o", "ö": "o", "ó": "o",
#|     "ù": "u", "û": "u", "ü": "u", "ú": "u",
#|     "ç": "c", "ñ": "n", "ÿ": "y", "œ": "oe", "æ": "ae",
#|     "À": "a", "Â": "a", "Ä": "a", "É": "e", "È": "e", "Ê": "e", "Ë": "e",
#|     "Î": "i", "Ï": "i", "Ô": "o", "Ö": "o", "Ù": "u", "Û": "u", "Ü": "u",
#|     "Ç": "c", "Œ": "oe", "Æ": "ae"
#| }
#|
#|
#| def _minuscules(texte):
#|     morceaux = []
#|     pour c dans texte:
#|         code = ordinal(c)
#|         si code >= 65 et code <= 90:
#|             morceaux.ajouter(caractere(code + 32))
#|         sinon:
#|             morceaux.ajouter(c)
#|     retourner "".joindre(morceaux)
#|
#|
#| def _sans_accents(texte):
#|     morceaux = []
#|     pour c dans texte:
#|         remplacant = _ACCENTS.obtenir(c, Rien)
#|         si remplacant != Rien:
#|             morceaux.ajouter(remplacant)
#|         sinon:
#|             morceaux.ajouter(c)
#|     retourner "".joindre(morceaux)
#|
#|
#| def _majuscule_initiale(texte):
#|     si texte == "":
#|         retourner texte
#|     code = ordinal(texte[0])
#|     si code >= 97 et code <= 122:
#|         retourner caractere(code - 32) + texte[1:]
#|     retourner texte
#|
#|
#| def _deux_chiffres(valeur):
#|     si valeur < 10:
#|         retourner "0" + chaine(valeur)
#|     retourner chaine(valeur)
#|
#|
#| classe Generateur:
#|     """Générateur de données fictives françaises, reproductible par graine."""
#|
#|     def __init__(soi, graine=0):
#|         si type(graine) != type(1):
#|             lever ErreurType("la graine doit être un entier")
#|         soi.graine = graine
#|         soi.etat = (graine * 1103515245 + 12345) % 2147483648
#|         si soi.etat < 0:
#|             soi.etat = -soi.etat
#|         si soi.etat == 0:
#|             soi.etat = 1
#|
#|     def reinitialiser(soi, graine=Rien):
#|         """Remet le générateur à sa graine d'origine ou à une nouvelle graine."""
#|         si graine == Rien:
#|             graine = soi.graine
#|         si type(graine) != type(1):
#|             lever ErreurType("la graine doit être un entier")
#|         soi.graine = graine
#|         soi.etat = (graine * 1103515245 + 12345) % 2147483648
#|         si soi.etat < 0:
#|             soi.etat = -soi.etat
#|         si soi.etat == 0:
#|             soi.etat = 1
#|
#|     def _suivant(soi):
#|         soi.etat = (soi.etat * 1103515245 + 12345) % 2147483648
#|         retourner soi.etat
#|
#|     def _indice(soi, taille):
#|         si taille <= 0:
#|             lever ErreurValeur("liste vide")
#|         retourner entier(soi._suivant() / 65536) % taille
#|
#|     def _choisir(soi, liste):
#|         retourner liste[soi._indice(longueur(liste))]
#|
#|     def _entier_entre(soi, minimum, maximum):
#|         si type(minimum) != type(1) ou type(maximum) != type(1):
#|             lever ErreurType("les bornes doivent être des entiers")
#|         si maximum < minimum:
#|             lever ErreurValeur("bornes invalides : maximum inférieur au minimum")
#|         etendue = maximum - minimum + 1
#|         retourner minimum + (entier(soi._suivant() / 65536) % etendue)
#|
#|     def prenom(soi):
#|         """Prénom français fictif."""
#|         retourner soi._choisir(_PRENOMS)
#|
#|     def nom(soi):
#|         """Nom de famille français fictif."""
#|         retourner soi._choisir(_NOMS)
#|
#|     def nom_complet(soi):
#|         """Prénom suivi du nom."""
#|         retourner soi.prenom() + " " + soi.nom()
#|
#|     def ville(soi):
#|         """Ville française fictive."""
#|         retourner soi._choisir(_VILLES)
#|
#|     def code_postal(soi):
#|         """Code postal fictif à cinq chiffres."""
#|         retourner chaine(soi._entier_entre(1, 9)) + chaine(soi._entier_entre(0, 9)) + chaine(soi._entier_entre(0, 9)) + chaine(soi._entier_entre(0, 9)) + chaine(soi._entier_entre(0, 9))
#|
#|     def rue(soi):
#|         """Numéro et libellé de voie fictifs."""
#|         retourner chaine(soi._entier_entre(1, 250)) + " " + soi._choisir(_TYPES_VOIE) + " " + soi._choisir(_RUES)
#|
#|     def adresse(soi):
#|         """Adresse postale fictive complète."""
#|         retourner soi.rue() + ", " + soi.code_postal() + " " + soi.ville()
#|
#|     def _email_pour(soi, prenom, nom):
#|         local = _sans_accents(_minuscules(prenom)) + "." + _sans_accents(_minuscules(nom))
#|         retourner local + "@" + soi._choisir(_DOMAINES)
#|
#|     def email(soi):
#|         """Adresse de courriel fictive en domaine réservé .test."""
#|         retourner soi._email_pour(soi.prenom(), soi.nom())
#|
#|     def telephone(soi):
#|         """Numéro de téléphone mobile fictif au format 06 XX XX XX XX."""
#|         paires = []
#|         pour i dans intervalle(4):
#|             paires.ajouter(chaine(soi._entier_entre(0, 9)) + chaine(soi._entier_entre(0, 9)))
#|         retourner "06 " + " ".joindre(paires)
#|
#|     def societe(soi):
#|         """Nom de société fictif."""
#|         retourner soi._choisir(_PREFIXES_SOCIETE) + " " + soi._choisir(_NOMS_SOCIETE)
#|
#|     def couleur(soi):
#|         """Nom de couleur fictif."""
#|         retourner soi._choisir(_COULEURS)
#|
#|     def produit(soi):
#|         """Nom de produit fictif."""
#|         retourner soi._choisir(_PRODUITS)
#|
#|     def prix(soi, minimum=1, maximum=1000):
#|         """Prix fictif arrondi à deux décimales entre minimum et maximum."""
#|         si type(minimum) != type(1) et type(minimum) != type(1.0):
#|             lever ErreurType("minimum doit être un nombre")
#|         si type(maximum) != type(1) et type(maximum) != type(1.0):
#|             lever ErreurType("maximum doit être un nombre")
#|         si maximum < minimum:
#|             lever ErreurValeur("maximum doit être supérieur ou égal à minimum")
#|         fraction = (soi._suivant() % 10000) / 10000
#|         retourner arrondir(minimum + fraction * (maximum - minimum), 2)
#|
#|     def date_naissance(soi, age_min=18, age_max=80, annee_reference=2026):
#|         """Date de naissance fictive au format JJ/MM/AAAA."""
#|         si type(age_min) != type(1) ou type(age_max) != type(1) ou type(annee_reference) != type(1):
#|             lever ErreurType("les âges et l'année de référence doivent être des entiers")
#|         if age_max < age_min:
#|             lever ErreurValeur("age_max doit être supérieur ou égal à age_min")
#|         age = soi._entier_entre(age_min, age_max)
#|         annee = annee_reference - age
#|         jour = soi._entier_entre(1, 28)
#|         mois = soi._entier_entre(1, 12)
#|         retourner _deux_chiffres(jour) + "/" + _deux_chiffres(mois) + "/" + chaine(annee)
#|
#|     def mot(soi):
#|         """Mot français fictif."""
#|         retourner soi._choisir(_MOTS)
#|
#|     def phrase(soi, nombre_mots=8):
#|         """Phrase fictive avec majuscule initiale et point final."""
#|         si type(nombre_mots) != type(1) ou nombre_mots < 1:
#|             lever ErreurValeur("nombre_mots doit être un entier strictement positif")
#|         mots = []
#|         pour i dans intervalle(nombre_mots):
#|             mots.ajouter(soi.mot())
#|         retourner _majuscule_initiale(" ".joindre(mots)) + "."
#|
#|     def paragraphe(soi, nombre_phrases=3):
#|         """Plusieurs phrases fictives séparées par des espaces."""
#|         si type(nombre_phrases) != type(1) ou nombre_phrases < 1:
#|             lever ErreurValeur("nombre_phrases doit être un entier strictement positif")
#|         phrases = []
#|         pour i dans intervalle(nombre_phrases):
#|             phrases.ajouter(soi.phrase())
#|         retourner " ".joindre(phrases)
#|
#|     def adresse_ip(soi):
#|         """Adresse IPv4 fictive."""
#|         morceaux = []
#|         pour i dans intervalle(4):
#|             morceaux.ajouter(chaine(soi._entier_entre(1, 254)))
#|         retourner ".".joindre(morceaux)
#|
#|     def identifiant(soi, prefixe="ID"):
#|         """Identifiant fictif du type ID-482913."""
#|         si type(prefixe) != type("") or prefixe == "":
#|             lever ErreurValeur("le préfixe doit être une chaîne non vide")
#|         chiffres = chaine(soi._entier_entre(1, 9))
#|         pour i dans intervalle(5):
#|             chiffres += chaine(soi._entier_entre(0, 9))
#|         retourner prefixe + "-" + chiffres
#|
#|     def personne(soi):
#|         """Dictionnaire complet d'une personne fictive cohérente."""
#|         p = soi.prenom()
#|         n = soi.nom()
#|         retourner {
#|             "prenom": p,
#|             "nom": n,
#|             "email": soi._email_pour(p, n),
#|             "telephone": soi.telephone(),
#|             "adresse": soi.adresse(),
#|             "ville": soi.ville(),
#|             "date_naissance": soi.date_naissance()
#|         }
#|
#|     def echantillon(soi, liste, nombre):
#|         """Tire nombre éléments distincts d'une liste, sans modifier l'original."""
#|         si type(liste) != type([]):
#|             lever ErreurType("liste doit être une liste")
#|         si type(nombre) != type(1) ou nombre < 0:
#|             lever ErreurValeur("nombre doit être un entier positif ou nul")
#|         si nombre > longueur(liste):
#|             lever ErreurValeur("nombre dépasse la taille de la liste")
#|         copie = liste.copier()
#|         resultat = []
#|         pour i dans intervalle(nombre):
#|             resultat.ajouter(copie.extraire(soi._indice(longueur(copie))))
#|         retourner resultat
#|
#|
#| def creer(graine=0):
#|     """Raccourci pour créer un Generateur avec une graine."""
#|     retourner Generateur(graine)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
