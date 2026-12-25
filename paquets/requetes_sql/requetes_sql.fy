#@@FRYFRI:PAQUET requetes_sql@@
# ==========================================================================
# FRYFRI — paquet « requetes_sql »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/requetes_sql/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer requetes_sql » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_requetes_sql():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "requetes_sql")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "requetes_sql.fy")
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

installer_requetes_sql()
afficher("Paquet « requetes_sql » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER requetes_sql.fy@@
#| """Paquet requetes_sql : construire et paramétrer des requêtes SQL en Frython pur.
#|
#| Inspiré de sqlite3 et SQLAlchemy, sans dépendance externe et sans base de
#| données : toutes les fonctions produisent des chaînes SQL sûres (identifiants
#| et valeurs échappés).
#|
#| Utilisation :
#|     importer requetes_sql
#|     requete = requetes_sql.construire_select("clients", ["nom"], {"ville": "Lyon"}, limite=10)
#|     afficher(requete)
#| """
#|
#|
#| def _est_chiffre(c):
#|     code = ordinal(c)
#|     retourner code >= 48 et code <= 57
#|
#|
#| def _est_identifiant(c):
#|     code = ordinal(c)
#|     si code >= 48 et code <= 57:
#|         retourner Vrai
#|     si code >= 65 et code <= 90:
#|         retourner Vrai
#|     si code >= 97 et code <= 122:
#|         retourner Vrai
#|     retourner c == "_"
#|
#|
#| def entourer_identifiant(nom):
#|     """Entoure un identifiant SQL de guillemets doubles, en gérant les points."""
#|     texte = chaine(nom).supprimer_espaces()
#|     si texte == "":
#|         lever ErreurValeur("identifiant SQL vide")
#|     si texte == "*":
#|         retourner "*"
#|     morceaux = []
#|     pour partie dans texte.diviser("."):
#|         si partie == "":
#|             lever ErreurValeur("identifiant SQL invalide : « " + texte + " »")
#|         si partie == "*":
#|             morceaux.ajouter("*")
#|             continuer
#|         pour c dans partie:
#|             si non _est_identifiant(c):
#|                 lever ErreurValeur("identifiant SQL invalide : « " + texte + " »")
#|         morceaux.ajouter('"' + partie.remplacer('"', '""') + '"')
#|     retourner ".".joindre(morceaux)
#|
#|
#| def echapper_chaine(texte):
#|     """Renvoie une chaîne SQL entre apostrophes, apostrophes doublées."""
#|     valeur = chaine(texte)
#|     pour c dans valeur:
#|         si ordinal(c) == 0:
#|             lever ErreurValeur("caractère nul interdit dans une chaîne SQL")
#|     retourner "'" + valeur.remplacer("'", "''") + "'"
#|
#|
#| def formater_valeur(valeur):
#|     """Formate une valeur Frython en littéral SQL (NULL, TRUE/FALSE, nombre, chaîne)."""
#|     si valeur == Rien:
#|         retourner "NULL"
#|     t = type(valeur)
#|     si t == type(Vrai):
#|         si valeur:
#|             retourner "TRUE"
#|         retourner "FALSE"
#|     si t == type(1) or t == type(1.0):
#|         retourner chaine(valeur)
#|     si t == type(""):
#|         retourner echapper_chaine(valeur)
#|     lever ErreurType("valeur non scalaire pour SQL : " + type(valeur))
#|
#|
#| def _verifier_entier_positif(valeur, nom):
#|     si type(valeur) != type(1) ou valeur < 0:
#|         lever ErreurValeur(nom + " doit être un entier positif ou nul")
#|
#|
#| def conditions_sql(conditions):
#|     """Transforme un dictionnaire ou une liste de conditions en clause WHERE (sans le mot WHERE)."""
#|     si conditions == Rien:
#|         retourner ""
#|     si type(conditions) == type(""):
#|         retourner conditions.supprimer_espaces()
#|     si type(conditions) == type([]):
#|         parties = []
#|         pour element dans conditions:
#|             si non (type(element) == type("")):
#|                 lever ErreurType("chaque condition doit être une chaîne")
#|             texte = element.supprimer_espaces()
#|             si texte != "":
#|                 parties.ajouter(texte)
#|         retourner " AND ".joindre(parties)
#|     si type(conditions) != type({}):
#|         lever ErreurType("les conditions doivent être un dictionnaire, une liste ou une chaîne")
#|     parties = []
#|     pour colonne dans conditions.cles():
#|         valeur = conditions[colonne]
#|         nom = entourer_identifiant(colonne)
#|         si valeur == Rien:
#|             parties.ajouter(nom + " IS NULL")
#|         sinonsi type(valeur) == type([]):
#|             si longueur(valeur) == 0:
#|                 parties.ajouter("1 = 0")
#|             sinon:
#|                 morceaux = []
#|                 pour element dans valeur:
#|                     morceaux.ajouter(formater_valeur(element))
#|                 parties.ajouter(nom + " IN (" + ", ".joindre(morceaux) + ")")
#|         sinon:
#|             parties.ajouter(nom + " = " + formater_valeur(valeur))
#|     retourner " AND ".joindre(parties)
#|
#|
#| def _colonne_tri(element):
#|     si type(element) == type(""):
#|         texte = element.supprimer_espaces()
#|         i = texte.trouver_dernier(" ")
#|         si i < 0:
#|             retourner entourer_identifiant(texte) + " ASC"
#|         colonne = texte[:i].supprimer_espaces()
#|         sens = texte[i + 1:].supprimer_espaces().majuscule()
#|         si sens != "ASC" et sens != "DESC":
#|             lever ErreurValeur("sens de tri invalide : « " + sens + " » (ASC ou DESC)")
#|         retourner entourer_identifiant(colonne) + " " + sens
#|     si type(element) == type([]) ou type(element) == type(()):
#|         si longueur(element) != 2:
#|             lever ErreurValeur("un tri doit être (colonne, sens)")
#|         sens = chaine(element[1]).majuscule()
#|         si sens != "ASC" et sens != "DESC":
#|             lever ErreurValeur("sens de tri invalide : « " + chaine(element[1]) + " » (ASC ou DESC)")
#|         retourner entourer_identifiant(element[0]) + " " + sens
#|     lever ErreurType("un tri doit être une chaîne ou un couple (colonne, sens)")
#|
#|
#| def tri_sql(tri):
#|     """Transforme un tri (chaîne, liste ou couple) en clause ORDER BY (sans le mot ORDER BY)."""
#|     si tri == Rien:
#|         retourner ""
#|     si type(tri) == type("") ou type(tri) == type(()):
#|         retourner _colonne_tri(tri)
#|     si type(tri) == type([]):
#|         morceaux = []
#|         pour element dans tri:
#|             morceaux.ajouter(_colonne_tri(element))
#|         retourner ", ".joindre(morceaux)
#|     lever ErreurType("le tri doit être une chaîne, un couple ou une liste")
#|
#|
#| def _liste_colonnes(colonnes):
#|     si colonnes == Rien:
#|         retourner []
#|     si type(colonnes) == type(""):
#|         retourner [colonnes]
#|     si type(colonnes) == type([]) ou type(colonnes) == type(()):
#|         retourner colonnes
#|     lever ErreurType("les colonnes doivent être une chaîne ou une liste")
#|
#|
#| def construire_select(table, colonnes=Rien, conditions=Rien, tri=Rien, limite=Rien, decalage=Rien, distinct=Faux):
#|     """Construit une requête SELECT avec WHERE, ORDER BY, LIMIT et OFFSET facultatifs."""
#|     liste = _liste_colonnes(colonnes)
#|     if longueur(liste) == 0:
#|         champs = "*"
#|     sinon:
#|         morceaux = []
#|         pour colonne dans liste:
#|             si colonne != "*":
#|                 morceaux.ajouter(entourer_identifiant(colonne))
#|             sinon:
#|                 morceaux.ajouter("*")
#|         champs = ", ".joindre(morceaux)
#|     debut = "SELECT "
#|     si distinct:
#|         debut += "DISTINCT "
#|     debut += champs + " FROM " + entourer_identifiant(table)
#|     clause = conditions_sql(conditions)
#|     si clause != "":
#|         debut += " WHERE " + clause
#|     ordre = tri_sql(tri)
#|     si ordre != "":
#|         debut += " ORDER BY " + ordre
#|     si limite != Rien:
#|         _verifier_entier_positif(limite, "la limite")
#|         debut += " LIMIT " + chaine(limite)
#|     si decalage != Rien:
#|         si limite == Rien:
#|             lever ErreurValeur("OFFSET nécessite une LIMIT")
#|         _verifier_entier_positif(decalage, "le décalage")
#|         debut += " OFFSET " + chaine(decalage)
#|     retourner debut + ";"
#|
#|
#| def construire_insertion(table, valeurs, colonnes=Rien):
#|     """Construit une requête INSERT INTO à partir de dictionnaires ou de listes de valeurs."""
#|     si type(valeurs) == type({}):
#|         lignes = [valeurs]
#|     sinonsi type(valeurs) == type([]):
#|         si longueur(valeurs) == 0:
#|             lever ErreurValeur("aucune ligne à insérer")
#|         lignes = valeurs
#|     sinon:
#|         lever ErreurType("les valeurs doivent être un dictionnaire, ou une liste de lignes")
#|     noms = Rien
#|     si colonnes != Rien:
#|         noms = _liste_colonnes(colonnes)
#|         si longueur(noms) == 0:
#|             lever ErreurValeur("la liste des colonnes est vide")
#|     si type(lignes[0]) == type({}):
#|         si noms == Rien:
#|             noms = lignes[0].cles()
#|             si longueur(noms) == 0:
#|                 lever ErreurValeur("la première ligne n'a aucune colonne")
#|         pour ligne dans lignes:
#|             si type(ligne) != type({}):
#|                 lever ErreurType("toutes les lignes doivent être des dictionnaires")
#|             pour nom dans noms:
#|                 si non (nom dans ligne):
#|                     lever ErreurValeur("colonne manquante dans une ligne : « " + chaine(nom) + " »")
#|         groupes = []
#|         pour ligne dans lignes:
#|             morceaux = []
#|             pour nom dans noms:
#|                 morceaux.ajouter(formater_valeur(ligne[nom]))
#|             groupes.ajouter("(" + ", ".joindre(morceaux) + ")")
#|     sinonsi type(lignes[0]) == type([]) ou type(lignes[0]) == type(()):
#|         si noms == Rien:
#|             lever ErreurValeur("colonnes requises pour insérer des listes de valeurs")
#|         groupes = []
#|         pour ligne dans lignes:
#|             si type(ligne) != type([]) et type(ligne) != type(()):
#|                 lever ErreurType("toutes les lignes doivent être des listes de valeurs")
#|             si longueur(ligne) != longueur(noms):
#|                 lever ErreurValeur("chaque ligne doit avoir " + chaine(longueur(noms)) + " valeurs")
#|             morceaux = []
#|             pour valeur dans ligne:
#|                 morceaux.ajouter(formater_valeur(valeur))
#|             groupes.ajouter("(" + ", ".joindre(morceaux) + ")")
#|     sinon:
#|         lever ErreurType("les lignes doivent être des dictionnaires ou des listes")
#|     colonnes_sql = []
#|     pour nom dans noms:
#|         colonnes_sql.ajouter(entourer_identifiant(nom))
#|     retourner "INSERT INTO " + entourer_identifiant(table) + " (" + ", ".joindre(colonnes_sql) + ") VALUES " + ", ".joindre(groupes) + ";"
#|
#|
#| def construire_mise_a_jour(table, valeurs, conditions, autoriser_tout=Faux):
#|     """Construit une requête UPDATE ; WHERE est obligatoire sauf si autoriser_tout est vrai."""
#|     si type(valeurs) != type({}) ou longueur(valeurs) == 0:
#|         lever ErreurValeur("les valeurs à modifier doivent être un dictionnaire non vide")
#|     affectations = []
#|     pour colonne dans valeurs.cles():
#|         affectations.ajouter(entourer_identifiant(colonne) + " = " + formater_valeur(valeurs[colonne]))
#|     clause = conditions_sql(conditions)
#|     si clause == "" et non autoriser_tout:
#|         lever ErreurValeur("conditions requises pour UPDATE (ou passez autoriser_tout=Vrai)")
#|     resultat = "UPDATE " + entourer_identifiant(table) + " SET " + ", ".joindre(affectations)
#|     si clause != "":
#|         resultat += " WHERE " + clause
#|     retourner resultat + ";"
#|
#|
#| def construire_suppression(table, conditions=Rien, autoriser_tout=Faux):
#|     """Construit une requête DELETE ; WHERE est obligatoire sauf si autoriser_tout est vrai."""
#|     clause = conditions_sql(conditions)
#|     si clause == "" et non autoriser_tout:
#|         lever ErreurValeur("conditions requises pour DELETE (ou passez autoriser_tout=Vrai)")
#|     resultat = "DELETE FROM " + entourer_identifiant(table)
#|     si clause != "":
#|         resultat += " WHERE " + clause
#|     retourner resultat + ";"
#|
#|
#| def _definition_colonne(nom, definition):
#|     si type(definition) != type("") ou definition.supprimer_espaces() == "":
#|         lever ErreurValeur("définition manquante pour la colonne « " + chaine(nom) + " »")
#|     pour c dans definition:
#|         si ordinal(c) == 0:
#|             lever ErreurValeur("caractère nul interdit dans une définition")
#|     retourner entourer_identifiant(nom) + " " + definition.supprimer_espaces()
#|
#|
#| def construire_creation(table, colonnes, si_absent=Faux):
#|     """Construit une requête CREATE TABLE depuis un dictionnaire nom → définition."""
#|     morceaux = []
#|     si type(colonnes) == type({}):
#|         si longueur(colonnes) == 0:
#|             lever ErreurValeur("aucune colonne déclarée")
#|         pour nom dans colonnes.cles():
#|             morceaux.ajouter(_definition_colonne(nom, colonnes[nom]))
#|     sinonsi type(colonnes) == type([]):
#|         si longueur(colonnes) == 0:
#|             lever ErreurValeur("aucune colonne déclarée")
#|         pour element dans colonnes:
#|             si type(element) != type([]) et type(element) != type(()):
#|                 lever ErreurType("chaque colonne doit être un couple (nom, définition)")
#|             si longueur(element) != 2:
#|                 lever ErreurValeur("chaque colonne doit être un couple (nom, définition)")
#|             morceaux.ajouter(_definition_colonne(element[0], element[1]))
#|     sinon:
#|         lever ErreurType("les colonnes doivent être un dictionnaire ou une liste de couples")
#|     debut = "CREATE TABLE "
#|     si si_absent:
#|         debut += "IF NOT EXISTS "
#|     retourner debut + entourer_identifiant(table) + " (" + ", ".joindre(morceaux) + ");"
#|
#|
#| def parametrer(requete, valeurs):
#|     """Remplace les marqueurs « ? » d'une requête par des valeurs formatées."""
#|     si type(valeurs) != type([]) and type(valeurs) != type(()):
#|         lever ErreurType("les valeurs doivent être une liste")
#|     source = chaine(requete)
#|     morceaux = []
#|     dans_chaine = Faux
#|     index = 0
#|     i = 0
#|     tantque i < longueur(source):
#|         c = source[i]
#|         si dans_chaine:
#|             morceaux.ajouter(c)
#|             si c == "'":
#|                 si i + 1 < longueur(source) et source[i + 1] == "'":
#|                     morceaux.ajouter("'")
#|                     i += 2
#|                     continuer
#|                 dans_chaine = Faux
#|         sinonsi c == "'":
#|             dans_chaine = Vrai
#|             morceaux.ajouter(c)
#|         sinonsi c == "?":
#|             si index >= longueur(valeurs):
#|                 lever ErreurValeur("pas assez de valeurs pour les marqueurs « ? »")
#|             morceaux.ajouter(formater_valeur(valeurs[index]))
#|             index += 1
#|         sinon:
#|             morceaux.ajouter(c)
#|         i += 1
#|     si dans_chaine:
#|         lever ErreurValeur("chaîne non fermée dans la requête")
#|     si index < longueur(valeurs):
#|         lever ErreurValeur("trop de valeurs pour les marqueurs « ? »")
#|     retourner "".joindre(morceaux)
#|
#|
#| def parametrer_nomme(requete, valeurs):
#|     """Remplace les marqueurs « :nom » d'une requête avec un dictionnaire de valeurs."""
#|     si type(valeurs) != type({}):
#|         lever ErreurType("les valeurs doivent être un dictionnaire")
#|     source = chaine(requete)
#|     morceaux = []
#|     dans_chaine = Faux
#|     i = 0
#|     tantque i < longueur(source):
#|         c = source[i]
#|         si dans_chaine:
#|             morceaux.ajouter(c)
#|             si c == "'":
#|                 si i + 1 < longueur(source) et source[i + 1] == "'":
#|                     morceaux.ajouter("'")
#|                     i += 2
#|                     continuer
#|                 dans_chaine = Faux
#|             i += 1
#|             continuer
#|         si c == "'":
#|             dans_chaine = Vrai
#|             morceaux.ajouter(c)
#|             i += 1
#|             continuer
#|         si c == ":" et i + 1 < longueur(source) and (_est_identifiant(source[i + 1]) et non _est_chiffre(source[i + 1])):
#|             j = i + 1
#|             tantque j < longueur(source) et _est_identifiant(source[j]):
#|                 j += 1
#|             nom = source[i + 1:j]
#|             si non (nom dans valeurs):
#|                 lever ErreurValeur("paramètre manquant : « :" + nom + " »")
#|             morceaux.ajouter(formater_valeur(valeurs[nom]))
#|             i = j
#|             continuer
#|         morceaux.ajouter(c)
#|         i += 1
#|     si dans_chaine:
#|         lever ErreurValeur("chaîne non fermée dans la requête")
#|     retourner "".joindre(morceaux)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
