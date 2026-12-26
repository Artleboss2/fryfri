#@@FRYFRI:PAQUET similarite@@
# ==========================================================================
# FRYFRI — paquet « similarite »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/similarite/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer similarite » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_similarite():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "similarite")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "similarite.fy")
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

installer_similarite()
afficher("Paquet « similarite » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER similarite.fy@@
#| """Paquet similarite : distances et similarités entre chaînes.
#|
#| Inspiré de rapidfuzz, textdistance et jellyfish. La distance de Levenshtein
#| utilise l'algorithme bit-parallèle de Myers : les opérations se font sur des
#| entiers, soit O(longueur du texte) étapes au lieu de O(m × n). Les autres
#| mesures (Damerau-Levenshtein, Jaro-Winkler, Hamming, n-grammes, Soundex)
#| sont fournies pour les recherches floues et la déduplication.
#|
#| Utilisation :
#|     importer similarite
#|     afficher(similarite.levenshtein("kitten", "sitting"))
#| """
#|
#|
#| def _verifier_texte(valeur, nom="texte"):
#|     si type(valeur) != type(""):
#|         lever ErreurType(nom + " doit être une chaîne")
#|
#|
#| def _levenshtein_dp(a, b):
#|     m = longueur(a)
#|     n = longueur(b)
#|     si m == 0:
#|         retourner n
#|     si n == 0:
#|         retourner m
#|     precedente = []
#|     pour j dans intervalle(n + 1):
#|         precedente.ajouter(j)
#|     pour i dans intervalle(1, m + 1):
#|         courante = [i]
#|         ca = a[i - 1]
#|         pour j dans intervalle(1, n + 1):
#|             cout = 0
#|             si ca != b[j - 1]:
#|                 cout = 1
#|             valeur = minimum(precedente[j] + 1, courante[j - 1] + 1)
#|             valeur = minimum(valeur, precedente[j - 1] + cout)
#|             courante.ajouter(valeur)
#|         precedente = courante
#|     retourner precedente[n]
#|
#|
#| def levenshtein(a, b):
#|     """Distance d'édition : bit-parallèle Myers jusqu'à 30 caractères, sinon O(m × n)."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     si a == b:
#|         retourner 0
#|     si longueur(a) == 0:
#|         retourner longueur(b)
#|     si longueur(b) == 0:
#|         retourner longueur(a)
#|     si longueur(a) > longueur(b):
#|         temporaire = a
#|         a = b
#|         b = temporaire
#|     m = longueur(a)
#|     si m > 30:
#|         retourner _levenshtein_dp(a, b)
#|     masques = {}
#|     pour i dans intervalle(m):
#|         c = a[i]
#|         si c dans masques:
#|             masques[c] = masques[c] | (1 << i)
#|         sinon:
#|             masques[c] = 1 << i
#|     masque = (1 << m) - 1
#|     pv = masque
#|     mv = 0
#|     score = m
#|     dernier = 1 << (m - 1)
#|     pour c dans b:
#|         eq = masques.obtenir(c, 0)
#|         xv = eq | mv
#|         xh = ((((eq & pv) + pv) ^ pv) | eq) & masque
#|         ph = (mv | (masque ^ (xh | pv))) & masque
#|         mh = pv & xh
#|         si ph & dernier:
#|             score += 1
#|         sinonsi mh & dernier:
#|             score -= 1
#|         ph = ((ph << 1) | 1) & masque
#|         mh = (mh << 1) & masque
#|         pv = (mh | (masque ^ (xv | ph))) & masque
#|         mv = ph & xv
#|     si score < 0:
#|         retourner -score
#|     retourner score
#|
#|
#| def damerau_levenshtein(a, b):
#|     """Distance d'édition avec transpositions (Damerau-Levenshtein non restreinte)."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     m = longueur(a)
#|     n = longueur(b)
#|     si m == 0:
#|         retourner n
#|     si n == 0:
#|         retourner m
#|     maxdist = m + n
#|     d = []
#|     pour i dans intervalle(m + 2):
#|         ligne = []
#|         pour j dans intervalle(n + 2):
#|             ligne.ajouter(0)
#|         d.ajouter(ligne)
#|     d[0][0] = maxdist
#|     pour i dans intervalle(m + 1):
#|         d[i + 1][0] = maxdist
#|         d[i + 1][1] = i
#|     pour j dans intervalle(n + 1):
#|         d[0][j + 1] = maxdist
#|         d[1][j + 1] = j
#|     da = {}
#|     pour i dans intervalle(1, m + 1):
#|         db = 0
#|         ca = a[i - 1]
#|         pour j dans intervalle(1, n + 1):
#|             cb = b[j - 1]
#|             i1 = da.obtenir(cb, 0)
#|             j1 = db
#|             cout = 1
#|             si ca == cb:
#|                 cout = 0
#|                 db = j
#|             v1 = d[i][j] + cout
#|             v2 = d[i + 1][j] + 1
#|             v3 = d[i][j + 1] + 1
#|             v4 = d[i1][j1] + (i - i1 - 1) + 1 + (j - j1 - 1)
#|             d[i + 1][j + 1] = minimum(v1, minimum(v2, minimum(v3, v4)))
#|         da[ca] = i
#|     retourner d[m + 1][n + 1]
#|
#|
#| def hamming(a, b):
#|     """Nombre de positions différentes ; lève ErreurValeur si les longueurs diffèrent."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     si longueur(a) != longueur(b):
#|         lever ErreurValeur("hamming attend deux chaînes de même longueur")
#|     distance = 0
#|     pour i dans intervalle(longueur(a)):
#|         si a[i] != b[i]:
#|             distance += 1
#|     retourner distance
#|
#|
#| def jaro(a, b):
#|     """Similarité de Jaro entre 0.0 et 1.0."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     si a == b:
#|         retourner 1.0
#|     m = longueur(a)
#|     n = longueur(b)
#|     si m == 0 ou n == 0:
#|         retourner 0.0
#|     fenetre = maximum(0, maximum(m, n) // 2 - 1)
#|     correspond_a = []
#|     pour i dans intervalle(m):
#|         correspond_a.ajouter(Faux)
#|     correspond_b = []
#|     pour j dans intervalle(n):
#|         correspond_b.ajouter(Faux)
#|     correspondances = 0
#|     pour i dans intervalle(m):
#|         debut = maximum(0, i - fenetre)
#|         fin = minimum(i + fenetre + 1, n)
#|         pour j dans intervalle(debut, fin):
#|             si non correspond_b[j] et a[i] == b[j]:
#|                 correspond_a[i] = Vrai
#|                 correspond_b[j] = Vrai
#|                 correspondances += 1
#|                 casser
#|     si correspondances == 0:
#|         retourner 0.0
#|     transpositions = 0
#|     k = 0
#|     pour i dans intervalle(m):
#|         si correspond_a[i]:
#|             tantque k < n et non correspond_b[k]:
#|                 k += 1
#|             si k < n:
#|                 si a[i] != b[k]:
#|                     transpositions += 1
#|                 k += 1
#|     transpositions = transpositions // 2
#|     retourner (correspondances / m + correspondances / n + (correspondances - transpositions) / correspondances) / 3.0
#|
#|
#| def jaro_winkler(a, b, prefixe_max=4, facteur=0.1):
#|     """Similarité de Jaro-Winkler, qui favorise les préfixes communs."""
#|     base = jaro(a, b)
#|     si base > 0.7:
#|         prefixe = 0
#|         limite = minimum(prefixe_max, minimum(longueur(a), longueur(b)))
#|         tantque prefixe < limite et a[prefixe] == b[prefixe]:
#|             prefixe += 1
#|         base = base + prefixe * facteur * (1.0 - base)
#|     retourner base
#|
#|
#| def _ngrammes(texte, taille):
#|     resultat = []
#|     si longueur(texte) < taille:
#|         si longueur(texte) > 0:
#|             resultat.ajouter(texte)
#|         retourner resultat
#|     pour i dans intervalle(longueur(texte) - taille + 1):
#|         resultat.ajouter(texte[i:i + taille])
#|     retourner resultat
#|
#|
#| def dice(a, b, taille=2):
#|     """Coefficient de Sørensen-Dice sur les n-grammes (2 par défaut)."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     si a == b:
#|         retourner 1.0
#|     if longueur(a) == 0 ou longueur(b) == 0:
#|         retourner 0.0
#|     graines_a = _ngrammes(a, taille)
#|     graines_b = _ngrammes(b, taille)
#|     compteur_b = {}
#|     pour g dans graines_b:
#|         si g dans compteur_b:
#|             compteur_b[g] += 1
#|         sinon:
#|             compteur_b[g] = 1
#|     communes = 0
#|     pour g dans graines_a:
#|         si g dans compteur_b et compteur_b[g] > 0:
#|             compteur_b[g] -= 1
#|             communes += 1
#|     retourner 2.0 * communes / (longueur(graines_a) + longueur(graines_b))
#|
#|
#| def jaccard(a, b, taille=2):
#|     """Similarité de Jaccard sur les ensembles de n-grammes."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     si a == b:
#|         retourner 1.0
#|     if longueur(a) == 0 ou longueur(b) == 0:
#|         retourner 0.0
#|     ensemble_a = ensemble(_ngrammes(a, taille))
#|     ensemble_b = ensemble(_ngrammes(b, taille))
#|     union_taille = longueur(ensemble_a.union(ensemble_b))
#|     si union_taille == 0:
#|         retourner 1.0
#|     retourner longueur(ensemble_a.intersection(ensemble_b)) / union_taille
#|
#|
#| def cosine(a, b, taille=2):
#|     """Similarité cosinus sur les fréquences de n-grammes."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     if longueur(a) == 0 ou longueur(b) == 0:
#|         si a == b:
#|             retourner 1.0
#|         retourner 0.0
#|     freq_a = {}
#|     freq_b = {}
#|     pour g dans _ngrammes(a, taille):
#|         si g dans freq_a:
#|             freq_a[g] += 1
#|         sinon:
#|             freq_a[g] = 1
#|     pour g dans _ngrammes(b, taille):
#|         si g dans freq_b:
#|             freq_b[g] += 1
#|         sinon:
#|             freq_b[g] = 1
#|     produit = 0.0
#|     norme_a = 0.0
#|     norme_b = 0.0
#|     pour g, fa dans freq_a.elements():
#|         norme_a += fa * fa
#|         si g dans freq_b:
#|             produit += fa * freq_b[g]
#|     pour fb dans freq_b.valeurs():
#|         norme_b += fb * fb
#|     si norme_a == 0.0 ou norme_b == 0.0:
#|         retourner 0.0
#|     retourner produit / (norme_a ** 0.5 * norme_b ** 0.5)
#|
#|
#| def ratio(a, b):
#|     """Similarité normalisée entre 0.0 et 1.0 dérivée de Levenshtein."""
#|     _verifier_texte(a, "la première chaîne")
#|     _verifier_texte(b, "la deuxième chaîne")
#|     plus_longue = maximum(longueur(a), longueur(b))
#|     si plus_longue == 0:
#|         retourner 1.0
#|     retourner 1.0 - levenshtein(a, b) / plus_longue
#|
#|
#| def soundex(texte):
#|     """Code phonétique Soundex (4 caractères) pour les noms latins."""
#|     _verifier_texte(texte)
#|     propre = []
#|     pour c dans texte.majuscule():
#|         code = ordinal(c)
#|         si (code >= 65 et code <= 90) or (code >= 192):
#|             propre.ajouter(c)
#|     si longueur(propre) == 0:
#|         retourner "0000"
#|     codes = {
#|         "B": "1", "F": "1", "P": "1", "V": "1",
#|         "C": "2", "G": "2", "J": "2", "K": "2", "Q": "2", "S": "2", "X": "2", "Z": "2",
#|         "D": "3", "T": "3", "L": "4", "M": "5", "N": "5", "R": "6",
#|     }
#|     premiere = propre[0]
#|     resultat = [premiere]
#|     dernier = codes.obtenir(premiere, "0")
#|     pour i dans intervalle(1, longueur(propre)):
#|         c = propre[i]
#|         code = codes.obtenir(c, "0")
#|         si code != "0" et code != dernier:
#|             resultat.ajouter(code)
#|             si longueur(resultat) == 4:
#|                 casser
#|         si c != "H" et c != "W":
#|             dernier = code
#|     tantque longueur(resultat) < 4:
#|         resultat.ajouter("0")
#|     retourner "".joindre(resultat)
#|
#|
#| def proches(terme, candidats, nombre=5, seuil=0.6):
#|     """Classe des candidats par similarité décroissante (Jaro-Winkler puis Levenshtein)."""
#|     _verifier_texte(terme, "le terme")
#|     resultats = []
#|     pour candidat dans candidats:
#|         _verifier_texte(candidat, "un candidat")
#|         score = jaro_winkler(terme, candidat)
#|         score_ratio = ratio(terme, candidat)
#|         si score_ratio > score:
#|             score = score_ratio
#|         si score >= seuil:
#|             resultats.ajouter({"terme": candidat, "score": score, "distance": levenshtein(terme, candidat)})
#|     resultats = trier(resultats, key=lambda r: (-r["score"], r["distance"], r["terme"]))
#|     si longueur(resultats) > nombre:
#|         retourner resultats[:nombre]
#|     retourner resultats
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
