#@@FRYFRI:PAQUET diff_texte@@
# ==========================================================================
# FRYFRI — paquet « diff_texte »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/diff_texte/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer diff_texte » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_diff_texte():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "diff_texte")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "diff_texte.fy")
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

installer_diff_texte()
afficher("Paquet « diff_texte » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER diff_texte.fy@@
#| """Paquet diff_texte : différences, similarité et diff unifié sur du texte.
#|
#| Utilisation :
#|     importer diff_texte
#|     afficher(diff_texte.format_unifie("a\nb", "a\nc"))
#| """
#|
#| _LIMITE_CASES = 1000000
#|
#|
#| def _verifier_texte(valeur, nom):
#|     si type(valeur) != type(""):
#|         lever ErreurType(nom + " doit être une chaîne de caractères")
#|
#|
#| def _decouper_mots(texte):
#|     morceaux = []
#|     courant = ""
#|     precedent_espace = Rien
#|     pour c dans texte:
#|         espace = c == " " ou c == "\t" ou c == "\n" ou c == "\r"
#|         si precedent_espace == Rien:
#|             precedent_espace = espace
#|         si espace != precedent_espace:
#|             morceaux.ajouter(courant)
#|             courant = ""
#|             precedent_espace = espace
#|         courant += c
#|     si courant != "":
#|         morceaux.ajouter(courant)
#|     retourner morceaux
#|
#|
#| def _unites(texte, mode):
#|     si mode == "lignes":
#|         retourner texte.remplacer("\r\n", "\n").remplacer("\r", "\n").diviser("\n")
#|     si mode == "mots":
#|         retourner _decouper_mots(texte)
#|     si mode == "caracteres":
#|         unites = []
#|         pour c dans texte:
#|             unites.ajouter(c)
#|         retourner unites
#|     lever ErreurValeur("mode inconnu : « " + chaine(mode) + " » (attendu : lignes, mots ou caracteres)")
#|
#|
#| def _verifier_mode(mode):
#|     si type(mode) != type(""):
#|         lever ErreurType("le mode doit être une chaîne : lignes, mots ou caracteres")
#|     si mode != "lignes" et mode != "mots" et mode != "caracteres":
#|         lever ErreurValeur("mode inconnu : « " + mode + " » (attendu : lignes, mots ou caracteres)")
#|
#|
#| def _verifier_type_sequence(valeur, nom):
#|     si type(valeur) != type("") et type(valeur) != type([]) et type(valeur) != type((0,)):
#|         lever ErreurType(nom + " doit être une chaîne, une liste ou un tuple")
#|
#|
#| def _construire_matrice(a, b):
#|     m = longueur(a)
#|     n = longueur(b)
#|     si m * n > _LIMITE_CASES:
#|         lever ErreurValeur(
#|             "textes trop longs pour le calcul de la plus longue sous-séquence ("
#|             + chaine(m * n) + " cases, limite " + chaine(_LIMITE_CASES) + ")"
#|         )
#|     matrice = []
#|     pour i dans intervalle(m + 1):
#|         ligne = []
#|         pour j dans intervalle(n + 1):
#|             ligne.ajouter(0)
#|         matrice.ajouter(ligne)
#|     i = m - 1
#|     tantque i >= 0:
#|         j = n - 1
#|         tantque j >= 0:
#|             si a[i] == b[j]:
#|                 matrice[i][j] = matrice[i + 1][j + 1] + 1
#|             sinonsi matrice[i + 1][j] >= matrice[i][j + 1]:
#|                 matrice[i][j] = matrice[i + 1][j]
#|             sinon:
#|                 matrice[i][j] = matrice[i][j + 1]
#|             j -= 1
#|         i -= 1
#|     retourner matrice
#|
#|
#| def plus_longue_sous_sequence(a, b):
#|     """Renvoie la plus longue sous-séquence commune, sous forme de liste.
#|
#|     Les deux séquences doivent être des chaînes, listes ou tuples.
#|     Limite : 1 000 000 de cases (longueur(a) * longueur(b)).
#|     """
#|     _verifier_type_sequence(a, "la première séquence")
#|     _verifier_type_sequence(b, "la deuxième séquence")
#|     matrice = _construire_matrice(a, b)
#|     resultat = []
#|     i = 0
#|     j = 0
#|     m = longueur(a)
#|     n = longueur(b)
#|     tantque i < m et j < n:
#|         si a[i] == b[j]:
#|             resultat.ajouter(a[i])
#|             i += 1
#|             j += 1
#|         sinonsi matrice[i + 1][j] >= matrice[i][j + 1]:
#|             i += 1
#|         sinon:
#|             j += 1
#|     retourner resultat
#|
#|
#| def _operations_unites(a, b):
#|     matrice = _construire_matrice(a, b)
#|     operations = []
#|     i = 0
#|     j = 0
#|     m = longueur(a)
#|     n = longueur(b)
#|     tantque i < m et j < n:
#|         si a[i] == b[j]:
#|             operations.ajouter({"type": "egal", "valeur": a[i]})
#|             i += 1
#|             j += 1
#|         sinonsi matrice[i + 1][j] >= matrice[i][j + 1]:
#|             operations.ajouter({"type": "supprimer", "valeur": a[i]})
#|             i += 1
#|         sinon:
#|             operations.ajouter({"type": "ajouter", "valeur": b[j]})
#|             j += 1
#|     tantque i < m:
#|         operations.ajouter({"type": "supprimer", "valeur": a[i]})
#|         i += 1
#|     tantque j < n:
#|         operations.ajouter({"type": "ajouter", "valeur": b[j]})
#|         j += 1
#|     retourner operations
#|
#|
#| def difference(a, b, mode="lignes"):
#|     """Liste des opérations pour passer de a à b.
#|
#|     Chaque opération est un dictionnaire {"type": ..., "valeur": ...} avec
#|     type parmi « egal », « supprimer » ou « ajouter ».
#|     """
#|     _verifier_texte(a, "le premier texte")
#|     _verifier_texte(b, "le deuxième texte")
#|     _verifier_mode(mode)
#|     unites_a = _unites(a, mode)
#|     unites_b = _unites(b, mode)
#|     operations = []
#|     pour op dans _operations_unites(unites_a, unites_b):
#|         operations.ajouter({"type": op["type"], "valeur": op["valeur"]})
#|     retourner operations
#|
#|
#| def similarite(a, b, mode="lignes"):
#|     """Similarité entre 0.0 et 1.0 selon les unités comparées."""
#|     _verifier_texte(a, "le premier texte")
#|     _verifier_texte(b, "le deuxième texte")
#|     _verifier_mode(mode)
#|     unites_a = _unites(a, mode)
#|     unites_b = _unites(b, mode)
#|     total = longueur(unites_a) + longueur(unites_b)
#|     si total == 0:
#|         retourner 1.0
#|     matrice = _construire_matrice(unites_a, unites_b)
#|     retourner 2.0 * matrice[0][0] / total
#|
#|
#| def resume(a, b, mode="lignes"):
#|     """Dictionnaire : ajouts, suppressions, identiques, similarite, modifie."""
#|     _verifier_texte(a, "le premier texte")
#|     _verifier_texte(b, "le deuxième texte")
#|     _verifier_mode(mode)
#|     unites_a = _unites(a, mode)
#|     unites_b = _unites(b, mode)
#|     operations = _operations_unites(unites_a, unites_b)
#|     ajouts = 0
#|     suppressions = 0
#|     identiques = 0
#|     pour op dans operations:
#|         si op["type"] == "ajouter":
#|             ajouts += 1
#|         sinonsi op["type"] == "supprimer":
#|             suppressions += 1
#|         sinon:
#|             identiques += 1
#|     total = longueur(unites_a) + longueur(unites_b)
#|     ratio = 1.0
#|     si total > 0:
#|         ratio = 2.0 * identiques / total
#|     retourner {
#|         "ajouts": ajouts,
#|         "suppressions": suppressions,
#|         "identiques": identiques,
#|         "similarite": ratio,
#|         "modifie": ajouts > 0 ou suppressions > 0,
#|     }
#|
#|
#| def _enregistrements(lignes_a, lignes_b):
#|     operations = _operations_unites(lignes_a, lignes_b)
#|     enregistrements = []
#|     pour op dans operations:
#|         si op["type"] == "egal":
#|             enregistrements.ajouter({"genre": " ", "texte": op["valeur"]})
#|         sinonsi op["type"] == "supprimer":
#|             enregistrements.ajouter({"genre": "-", "texte": op["valeur"]})
#|         sinon:
#|             enregistrements.ajouter({"genre": "+", "texte": op["valeur"]})
#|     retourner enregistrements
#|
#|
#| def _bornes_hunk(enregistrements, debut, fin):
#|     vieux = 0
#|     nouveaux = 0
#|     avant_vieux = 0
#|     avant_nouveaux = 0
#|     pour i dans intervalle(debut):
#|         si enregistrements[i]["genre"] != "+":
#|             avant_vieux += 1
#|         si enregistrements[i]["genre"] != "-":
#|             avant_nouveaux += 1
#|     pour i dans intervalle(debut, fin + 1):
#|         si enregistrements[i]["genre"] != "+":
#|             vieux += 1
#|         si enregistrements[i]["genre"] != "-":
#|             nouveaux += 1
#|     debut_vieux = avant_vieux + 1
#|     si vieux == 0:
#|         debut_vieux = avant_vieux
#|     debut_nouveaux = avant_nouveaux + 1
#|     si nouveaux == 0:
#|         debut_nouveaux = avant_nouveaux
#|     retourner [debut_vieux, vieux, debut_nouveaux, nouveaux]
#|
#|
#| def format_unifie(a, b, contexte=3, nom_a="avant", nom_b="apres"):
#|     """Diff unifié au format texte classique avec hunks « @@ -l,c +l,c @@ ».
#|
#|     Renvoie une chaîne vide si les deux textes sont identiques.
#|     """
#|     _verifier_texte(a, "le premier texte")
#|     _verifier_texte(b, "le deuxième texte")
#|     _verifier_texte(nom_a, "le nom du premier texte")
#|     _verifier_texte(nom_b, "le nom du deuxième texte")
#|     si type(contexte) != type(0):
#|         lever ErreurType("le contexte doit être un entier positif ou nul")
#|     si contexte < 0:
#|         lever ErreurValeur("le contexte doit être positif ou nul (reçu " + chaine(contexte) + ")")
#|     lignes_a = _unites(a, "lignes")
#|     lignes_b = _unites(b, "lignes")
#|     enregistrements = _enregistrements(lignes_a, lignes_b)
#|     changements = []
#|     pour i dans intervalle(longueur(enregistrements)):
#|         si enregistrements[i]["genre"] != " ":
#|             changements.ajouter(i)
#|     si longueur(changements) == 0:
#|         retourner ""
#|     groupes = []
#|     debut = maximum(0, changements[0] - contexte)
#|     fin = minimum(longueur(enregistrements) - 1, changements[0] + contexte)
#|     pour k dans intervalle(1, longueur(changements)):
#|         idx = changements[k]
#|         nouveau_debut = maximum(0, idx - contexte)
#|         nouveau_fin = minimum(longueur(enregistrements) - 1, idx + contexte)
#|         si nouveau_debut <= fin + 1:
#|             si nouveau_fin > fin:
#|                 fin = nouveau_fin
#|         sinon:
#|             groupes.ajouter([debut, fin])
#|             debut = nouveau_debut
#|             fin = nouveau_fin
#|     groupes.ajouter([debut, fin])
#|     lignes = ["--- " + nom_a, "+++ " + nom_b]
#|     pour groupe dans groupes:
#|         d = groupe[0]
#|         f = groupe[1]
#|         bornes = _bornes_hunk(enregistrements, d, f)
#|         lignes.ajouter(
#|             "@@ -" + chaine(bornes[0]) + "," + chaine(bornes[1])
#|             + " +" + chaine(bornes[2]) + "," + chaine(bornes[3]) + " @@"
#|         )
#|         pour i dans intervalle(d, f + 1):
#|             lignes.ajouter(enregistrements[i]["genre"] + enregistrements[i]["texte"])
#|     retourner "\n".joindre(lignes)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
