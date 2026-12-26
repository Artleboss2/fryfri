#@@FRYFRI:PAQUET transformers@@
# ==========================================================================
# FRYFRI — paquet « transformers »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/transformers/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer transformers » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_transformers():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "transformers")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "transformers.fy")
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

installer_transformers()
afficher("Paquet « transformers » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER transformers.fy@@
#| """Paquet transformers (non officiel) : tokenizer BPE, attention et encodeur.
#|
#| Réimplémentation pédagogique en Frython pur, écrite par Arthur Godart
#| (@Artleboss2), inspirée de Hugging Face Transformers. Ce paquet est un projet
#| NON OFFICIEL : il n'est ni publié, ni approuvé par Hugging Face ou par le
#| projet Transformers officiel, et il ne provient pas de son dépôt. Aucune
#| dépendance externe n'est utilisée.
#|
#| Contenu : tokenizer BPE entraînable, encodage positionnel sinusoïdal, softmax,
#| masque causal, attention à une ou plusieurs têtes, normalisation de couche,
#| bloc d'encodeur, modèle de texte avec regroupement moyen et classeur de textes
#| entraîné sur ces représentations.
#|
#| Utilisation :
#|     importer transformers
#|     tokenizer = transformers.Tokenizer(80)
#|     tokenizer.entrainer(["le chat dort", "le chien dort"])
#|     afficher(tokenizer.encoder("le chat"))
#| """
#|
#| importer mathématiques
#| de mathématiques importer exp, log, sin, cos
#|
#| _FIN_MOT = "</w>"
#| _PONCTUATION = ".,;:!?()[]{}\"«»"
#| _SPECIAUX = ("<pad>", "<unk>", "<bos>", "<eos>")
#|
#|
#| def _zeros(lignes, colonnes):
#|     retourner [[0.0 pour j dans intervalle(colonnes)] pour i dans intervalle(lignes)]
#|
#|
#| def _copier(m):
#|     retourner [ligne[:] pour ligne dans m]
#|
#|
#| def _transposee(m):
#|     lignes = longueur(m)
#|     colonnes = longueur(m[0])
#|     resultat = _zeros(colonnes, lignes)
#|     pour i dans intervalle(lignes):
#|         pour j dans intervalle(colonnes):
#|             resultat[j][i] = m[i][j]
#|     retourner resultat
#|
#|
#| def _produit(a, b):
#|     la = longueur(a)
#|     ca = longueur(a[0])
#|     lb = longueur(b)
#|     cb = longueur(b[0])
#|     si ca != lb:
#|         lever ErreurValeur("produit matriciel impossible : " + chaine(ca) + " colonnes contre " + chaine(lb) + " lignes")
#|     resultat = _zeros(la, cb)
#|     pour i dans intervalle(la):
#|         pour j dans intervalle(cb):
#|             total = 0.0
#|             pour k dans intervalle(ca):
#|                 total += a[i][k] * b[k][j]
#|             resultat[i][j] = total
#|     retourner resultat
#|
#|
#| def _ajouter_matrices(a, b):
#|     si longueur(a) != longueur(b) ou longueur(a[0]) != longueur(b[0]):
#|         lever ErreurValeur("addition impossible : formes différentes")
#|     retourner [[a[i][j] + b[i][j] pour j dans intervalle(longueur(a[0]))] pour i dans intervalle(longueur(a))]
#|
#|
#| def _ajouter_ligne(m, ligne):
#|     retourner [[m[i][j] + ligne[j] pour j dans intervalle(longueur(ligne))] for i dans intervalle(longueur(m))]
#|
#|
#| def _colonne(valeurs):
#|     retourner [[valeur] pour valeur dans valeurs]
#|
#|
#| def _graine_etat(graine):
#|     si type(graine) != type(1):
#|         lever ErreurType("graine doit être un entier")
#|     etat = (graine * 1103515245 + 12345) % 2147483648
#|     si etat < 0:
#|         etat = -etat
#|     retourner etat
#|
#|
#| def _pas_aleatoire(etat):
#|     retourner (etat * 1103515245 + 12345) % 2147483648
#|
#|
#| def _matrice_aleatoire(lignes, colonnes, graine, echelle):
#|     etat = _graine_etat(graine)
#|     resultat = _zeros(lignes, colonnes)
#|     pour i dans intervalle(lignes):
#|         pour j dans intervalle(colonnes):
#|             etat = _pas_aleatoire(etat)
#|             resultat[i][j] = ((etat / 2147483648.0) * 2.0 - 1.0) * echelle
#|     retourner resultat
#|
#|
#| def _decouper_mots(texte):
#|     mots = []
#|     courant = ""
#|     pour i dans intervalle(longueur(texte)):
#|         c = texte[i]
#|         si c == " " ou c == "\t" ou c == "\n" ou c == "\r":
#|             si courant != "":
#|                 mots.ajouter(courant)
#|                 courant = ""
#|         sinonsi c dans _PONCTUATION:
#|             si courant != "":
#|                 mots.ajouter(courant)
#|                 courant = ""
#|             mots.ajouter(c)
#|         sinon:
#|             courant = courant + c
#|     si courant != "":
#|         mots.ajouter(courant)
#|     retourner mots
#|
#|
#| class Tokenizer:
#|     """Tokenizer BPE au niveau des mots, entraînable sur un corpus français.
#|
#|     Les jetons spéciaux <pad>, <unk>, <bos> et <eos> ont les identifiants
#|     0, 1, 2 et 3. Chaque mot est découpé en caractères puis en paires fusionnées
#|     par fréquence décroissante ; la fin d'un mot est marquée par </w>.
#|     """
#|
#|     def __init__(soi, taille_vocab=200, minuscules=Vrai):
#|         si type(taille_vocab) != type(1) ou taille_vocab < 8:
#|             lever ErreurValeur("taille_vocab doit être un entier supérieur ou égal à 8")
#|         soi.taille_vocab = taille_vocab
#|         soi.minuscules = minuscules
#|         soi.vocab = {"<pad>": 0, "<unk>": 1, "<bos>": 2, "<eos>": 3}
#|         soi.inverse = {0: "<pad>", 1: "<unk>", 2: "<bos>", 3: "<eos>"}
#|         soi.fusions = []
#|         soi.entraine = Faux
#|
#|     def _ajouter_jeton(soi, jeton):
#|         si non (jeton dans soi.vocab):
#|             identifiant = longueur(soi.vocab)
#|             soi.vocab[jeton] = identifiant
#|             soi.inverse[identifiant] = jeton
#|
#|     def _normaliser(soi, texte):
#|         retourner texte.minuscule() si soi.minuscules sinon texte
#|
#|     def entrainer(soi, textes):
#|         """Apprend le vocabulaire et les fusions BPE à partir d'une liste de textes."""
#|         si type(textes) != type([]) ou longueur(textes) == 0:
#|             lever ErreurValeur("textes doit être une liste non vide de chaînes")
#|         pour texte dans textes:
#|             si type(texte) != type(""):
#|                 lever ErreurType("chaque texte doit être une chaîne")
#|         soi.vocab = {"<pad>": 0, "<unk>": 1, "<bos>": 2, "<eos>": 3}
#|         soi.inverse = {0: "<pad>", 1: "<unk>", 2: "<bos>", 3: "<eos>"}
#|         soi.fusions = []
#|         frequences = {}
#|         pour texte dans textes:
#|             pour mot dans _decouper_mots(soi._normaliser(texte)):
#|                 frequences[mot] = frequences.obtenir(mot, 0) + 1
#|         mots = {}
#|         caracteres = {}
#|         pour mot dans frequences.cles():
#|             symboles = [c pour c dans mot]
#|             symboles.ajouter(_FIN_MOT)
#|             mots[mot] = symboles
#|             pour symbole dans symboles:
#|                 caracteres[symbole] = Vrai
#|         pour caractere dans trier(caracteres.cles()):
#|             soi._ajouter_jeton(caractere)
#|         soi._ajouter_jeton(_FIN_MOT)
#|         soi.entraine = Vrai
#|         arrets = 0
#|         tantque longueur(soi.vocab) < soi.taille_vocab et arrets < soi.taille_vocab:
#|             arrets += 1
#|             comptes = {}
#|             pour mot dans mots.cles():
#|                 symboles = mots[mot]
#|                 poids = frequences[mot]
#|                 pour i dans intervalle(longueur(symboles) - 1):
#|                     cle = (symboles[i], symboles[i + 1])
#|                     comptes[cle] = comptes.obtenir(cle, 0) + poids
#|             si longueur(comptes) == 0:
#|                 casser
#|             meilleure = Rien
#|             meilleur_compte = 0
#|             cles = trier(comptes.cles(), key=lambda paire: paire[0] + "\t" + paire[1])
#|             pour cle dans cles:
#|                 compte = comptes[cle]
#|                 si compte > meilleur_compte et compte >= 2:
#|                     meilleur_compte = compte
#|                     meilleure = cle
#|             si meilleure == Rien:
#|                 casser
#|             a = meilleure[0]
#|             b = meilleure[1]
#|             fusion = a + b
#|             si fusion dans soi.vocab:
#|                 casser
#|             soi._ajouter_jeton(fusion)
#|             soi.fusions.ajouter((a, b))
#|             pour mot dans mots.cles():
#|                 symboles = mots[mot]
#|                 nouveau = []
#|                 i = 0
#|                 tantque i < longueur(symboles):
#|                     si i + 1 < longueur(symboles) et symboles[i] == a et symboles[i + 1] == b:
#|                         nouveau.ajouter(fusion)
#|                         i += 2
#|                     sinon:
#|                         nouveau.ajouter(symboles[i])
#|                         i += 1
#|                 mots[mot] = nouveau
#|         retourner soi
#|
#|     def _appliquer_fusions(soi, symboles):
#|         resultat = symboles[:]
#|         pour paire dans soi.fusions:
#|             a = paire[0]
#|             b = paire[1]
#|             fusion = a + b
#|             nouveau = []
#|             i = 0
#|             tantque i < longueur(resultat):
#|                 si i + 1 < longueur(resultat) et resultat[i] == a et resultat[i + 1] == b:
#|                     nouveau.ajouter(fusion)
#|                     i += 2
#|                 sinon:
#|                     nouveau.ajouter(resultat[i])
#|                     i += 1
#|             resultat = nouveau
#|         retourner resultat
#|
#|     def tokeniser(soi, texte):
#|         """Découpe un texte en jetons (chaînes) avec les fusions apprises."""
#|         si non soi.entraine:
#|             lever ErreurValeur("entraînez d'abord le tokenizer avec entrainer(textes)")
#|         si type(texte) != type(""):
#|             lever ErreurType("texte doit être une chaîne")
#|         jetons = []
#|         pour mot dans _decouper_mots(soi._normaliser(texte)):
#|             symboles = [c pour c dans mot]
#|             symboles.ajouter(_FIN_MOT)
#|             pour symbole dans soi._appliquer_fusions(symboles):
#|                 si symbole dans soi.vocab:
#|                     jetons.ajouter(symbole)
#|                 sinon:
#|                     jetons.ajouter("<unk>")
#|         retourner jetons
#|
#|     def encoder(soi, texte, ajouter_speciaux=Faux):
#|         """Convertit un texte en liste d'identifiants de jetons."""
#|         jetons = soi.tokeniser(texte)
#|         identifiants = []
#|         si ajouter_speciaux:
#|             identifiants.ajouter(soi.vocab["<bos>"])
#|         pour jeton dans jetons:
#|             identifiants.ajouter(soi.vocab[jeton])
#|         si ajouter_speciaux:
#|             identifiants.ajouter(soi.vocab["<eos>"])
#|         retourner identifiants
#|
#|     def decoder(soi, identifiants, retirer_speciaux=Vrai):
#|         """Reconstruit un texte à partir d'identifiants de jetons."""
#|         si type(identifiants) != type([]):
#|             lever ErreurType("identifiants doit être une liste")
#|         mots = []
#|         courant = ""
#|         pour identifiant dans identifiants:
#|             si type(identifiant) != type(1) ou non (identifiant dans soi.inverse):
#|                 lever ErreurValeur("identifiant de jeton inconnu : " + chaine(identifiant))
#|             jeton = soi.inverse[identifiant]
#|             si jeton == "<pad>" ou jeton == "<unk>" ou jeton == "<bos>" ou jeton == "<eos>":
#|                 si retirer_speciaux:
#|                     continuer
#|                 si longueur(courant) > 0:
#|                     mots.ajouter(courant)
#|                     courant = ""
#|                 mots.ajouter(jeton)
#|                 continuer
#|             si jeton.finir_par(_FIN_MOT):
#|                 courant = courant + jeton[0:longueur(jeton) - longueur(_FIN_MOT)]
#|                 si longueur(courant) > 0:
#|                     mots.ajouter(courant)
#|                 courant = ""
#|             sinon:
#|                 courant = courant + jeton
#|         si longueur(courant) > 0:
#|             mots.ajouter(courant)
#|         retourner " ".joindre(mots)
#|
#|     def taille(soi):
#|         """Nombre de jetons du vocabulaire."""
#|         retourner longueur(soi.vocab)
#|
#|     def vocabulaire(soi):
#|         """Liste des jetons triés par identifiant."""
#|         retourner [soi.inverse[i] pour i dans intervalle(longueur(soi.inverse))]
#|
#|     def fusions_apprises(soi):
#|         """Liste des couples de jetons fusionnés, dans l'ordre d'apprentissage."""
#|         retourner soi.fusions[:]
#|
#|
#| def entrainer_tokenizer(textes, taille_vocab=200, minuscules=Vrai):
#|     """Crée et entraîne un Tokenizer en un appel."""
#|     tokenizer = Tokenizer(taille_vocab, minuscules)
#|     retourner tokenizer.entrainer(textes)
#|
#|
#| def encodage_positionnel(longueur_max, dimension):
#|     """Encodage positionnel sinusoïdal de forme longueur_max × dimension."""
#|     si type(longueur_max) != type(1) ou type(dimension) != type(1) or longueur_max < 1 ou dimension < 1:
#|         lever ErreurValeur("longueur_max et dimension doivent être des entiers strictement positifs")
#|     encodage = _zeros(longueur_max, dimension)
#|     paires = dimension // 2
#|     pour position dans intervalle(longueur_max):
#|         pour i dans intervalle(paires):
#|             diviseur = 10000.0 ** ((2.0 * i) / dimension)
#|             angle = position / diviseur
#|             encodage[position][2 * i] = sin(angle)
#|             encodage[position][2 * i + 1] = cos(angle)
#|         si dimension % 2 == 1:
#|             encodage[position][dimension - 1] = sin(position * 1.0)
#|     retourner encodage
#|
#|
#| def softmax_lignes(scores):
#|     """Applique softmax à chaque ligne d'une matrice de scores."""
#|     si type(scores) != type([]) ou longueur(scores) == 0:
#|         lever ErreurValeur("scores doit être une liste non vide de lignes")
#|     colonnes = longueur(scores[0])
#|     resultat = _zeros(longueur(scores), colonnes)
#|     pour i dans intervalle(longueur(scores)):
#|         si longueur(scores[i]) != colonnes:
#|             lever ErreurValeur("toutes les lignes de scores doivent avoir la même longueur")
#|         plus_grand = scores[i][0]
#|         pour j dans intervalle(1, colonnes):
#|             si scores[i][j] > plus_grand:
#|                 plus_grand = scores[i][j]
#|         total = 0.0
#|         pour j dans intervalle(colonnes):
#|             valeur = exp(scores[i][j] - plus_grand)
#|             resultat[i][j] = valeur
#|             total += valeur
#|         si total == 0:
#|             lever ErreurValeur("softmax impossible : somme nulle")
#|         pour j dans intervalle(colonnes):
#|             resultat[i][j] = resultat[i][j] / total
#|     retourner resultat
#|
#|
#| def masque_causal(longueur_max):
#|     """Masque triangulaire supérieur : Vrai pour les positions futures."""
#|     si type(longueur_max) != type(1) ou longueur_max < 1:
#|         lever ErreurValeur("longueur_max doit être un entier strictement positif")
#|     retourner [[j > i pour j dans intervalle(longueur_max)] for i dans intervalle(longueur_max)]
#|
#|
#| def _masquer(scores, masque):
#|     pour i dans intervalle(longueur(scores)):
#|         pour j dans intervalle(longueur(scores[0])):
#|             si i < longueur(masque) et j < longueur(masque[0]) et masque[i][j]:
#|                 scores[i][j] = -1000000000.0
#|
#|
#| def poids_attention(q, k, masque=Rien):
#|     """Poids d'attention (requêtes × clés) : softmax(q·kᵀ / √d)."""
#|     si type(q) != type([]) ou type(k) != type([]):
#|         lever ErreurType("q et k doivent être des matrices")
#|     si longueur(q) == 0 ou longueur(k) == 0 ou longueur(q[0]) != longueur(k[0]):
#|         lever ErreurValeur("q et k doivent avoir la même dimension de vecteurs")
#|     dimension = longueur(q[0])
#|     scores = _produit(q, _transposee(k))
#|     facteur = 1.0 / (dimension ** 0.5)
#|     pour i dans intervalle(longueur(scores)):
#|         pour j dans intervalle(longueur(scores[0])):
#|             scores[i][j] = scores[i][j] * facteur
#|     si masque != Rien:
#|         _masquer(scores, masque)
#|     retourner softmax_lignes(scores)
#|
#|
#| def attention(q, k, v, masque=Rien):
#|     """Attention à produit scalaire : softmax(q·kᵀ / √d) × v."""
#|     poids = poids_attention(q, k, masque)
#|     si type(v) != type([]) ou longueur(v) == 0:
#|         lever ErreurType("v doit être une matrice non vide")
#|     si longueur(k) != longueur(v):
#|         lever ErreurValeur("k et v doivent avoir le même nombre de lignes")
#|     retourner _produit(poids, v)
#|
#|
#| def normalisation_couche(x, epsilon=0.00001, gamma=Rien, beta=Rien):
#|     """Normalise chaque ligne : moyenne 0, variance 1, puis gamma et beta éventuels."""
#|     si type(x) != type([]) ou longueur(x) == 0:
#|         lever ErreurValeur("x doit être une matrice non vide")
#|     si epsilon <= 0:
#|         lever ErreurValeur("epsilon doit être strictement positif")
#|     colonnes = longueur(x[0])
#|     si gamma != Rien et longueur(gamma) != colonnes:
#|         lever ErreurValeur("gamma doit avoir une valeur par colonne")
#|     si beta != Rien et longueur(beta) != colonnes:
#|         lever ErreurValeur("beta doit avoir une valeur par colonne")
#|     resultat = _zeros(longueur(x), colonnes)
#|     pour i dans intervalle(longueur(x)):
#|         si longueur(x[i]) != colonnes:
#|             lever ErreurValeur("toutes les lignes de x doivent avoir la même longueur")
#|         moyenne = somme(x[i]) / colonnes
#|         variance = 0.0
#|         pour valeur dans x[i]:
#|             ecart = valeur - moyenne
#|             variance += ecart * ecart
#|         variance = variance / colonnes
#|         racine = (variance + epsilon) ** 0.5
#|         pour j dans intervalle(colonnes):
#|             valeur = (x[i][j] - moyenne) / racine
#|             si gamma != Rien:
#|                 valeur = valeur * gamma[j]
#|             si beta != Rien:
#|                 valeur = valeur + beta[j]
#|             resultat[i][j] = valeur
#|     retourner resultat
#|
#|
#| def _extraire_colonnes(m, debut, fin):
#|     retourner [[ligne[j] pour j dans intervalle(debut, fin)] for ligne dans m]
#|
#|
#| def _concatener_colonnes(matrices):
#|     lignes = longueur(matrices[0])
#|     resultat = []
#|     pour i dans intervalle(lignes):
#|         ligne = []
#|         pour m dans matrices:
#|             pour valeur dans m[i]:
#|                 ligne.ajouter(valeur)
#|         resultat.ajouter(ligne)
#|     retourner resultat
#|
#|
#| def _relu(m):
#|     retourner [[valeur si valeur > 0.0 sinon 0.0 pour valeur dans ligne] for ligne dans m]
#|
#|
#| def poids_bloc(dimension, graine=42, facteur=4):
#|     """Crée les matrices de poids d'un bloc d'encodeur (attention + réseau avant)."""
#|     si type(dimension) != type(1) or dimension < 1:
#|         lever ErreurValeur("dimension doit être un entier strictement positif")
#|     si type(facteur) != type(1) or facteur < 1:
#|         lever ErreurValeur("facteur doit être un entier strictement positif")
#|     echelle = 0.05
#|     cache = dimension * facteur
#|     graine_courante = graine
#|     poids = {}
#|     pour nom dans ["q", "k", "v", "o"]:
#|         poids[nom] = _matrice_aleatoire(dimension, dimension, graine_courante, echelle)
#|         graine_courante += 17
#|     poids["w1"] = _matrice_aleatoire(dimension, cache, graine_courante, echelle)
#|     graine_courante += 17
#|     poids["w2"] = _matrice_aleatoire(cache, dimension, graine_courante, echelle)
#|     poids["b1"] = _zeros(1, cache)
#|     poids["b2"] = _zeros(1, dimension)
#|     retourner poids
#|
#|
#| def attention_multi_tetes(x, poids, tetes=1, masque=Rien):
#|     """Attention multi-têtes sur une matrice x (séquences × dimension)."""
#|     si type(x) != type([]) ou longueur(x) == 0:
#|         lever ErreurValeur("x doit être une matrice non vide")
#|     si type(tetes) != type(1) ou tetes < 1:
#|         lever ErreurValeur("tetes doit être un entier strictement positif")
#|     dimension = longueur(x[0])
#|     si dimension % tetes != 0:
#|         lever ErreurValeur("la dimension doit être divisible par le nombre de têtes")
#|     taille_tete = dimension // tetes
#|     q = _produit(x, poids["q"])
#|     k = _produit(x, poids["k"])
#|     v = _produit(x, poids["v"])
#|     sorties = []
#|     pour tete dans intervalle(tetes):
#|         debut = tete * taille_tete
#|         fin = debut + taille_tete
#|         q_tete = _extraire_colonnes(q, debut, fin)
#|         k_tete = _extraire_colonnes(k, debut, fin)
#|         v_tete = _extraire_colonnes(v, debut, fin)
#|         sorties.ajouter(attention(q_tete, k_tete, v_tete, masque))
#|     concatene = _concatener_colonnes(sorties)
#|     retourner _produit(concatene, poids["o"])
#|
#|
#| def bloc_encodeur(x, poids, tetes=1, masque=Rien):
#|     """Un bloc d'encodeur : attention résiduelle, normalisation, réseau avant, normalisation."""
#|     attention_sortie = attention_multi_tetes(x, poids, tetes, masque)
#|     x1 = normalisation_couche(_ajouter_matrices(x, attention_sortie))
#|     avant = _produit(_relu(_ajouter_ligne(_produit(x1, poids["w1"]), poids["b1"][0])), poids["w2"])
#|     avant = _ajouter_ligne(avant, poids["b2"][0])
#|     retourner normalisation_couche(_ajouter_matrices(x1, avant))
#|
#|
#| class ModeleTexte:
#|     """Petit encodeur de textes : plongements, positions, blocs et regroupement moyen."""
#|
#|     def __init__(soi, tokenizer, dimension=16, tetes=2, blocs=1, graine=42):
#|         si non tokenizer.entraine:
#|             lever ErreurValeur("entraînez le tokenizer avant de créer le modèle")
#|         si type(dimension) != type(1) ou dimension < 2:
#|             lever ErreurValeur("dimension doit être un entier supérieur ou égal à 2")
#|         si type(tetes) != type(1) ou tetes < 1 ou dimension % tetes != 0:
#|             lever ErreurValeur("tetes doit diviser dimension")
#|         si type(blocs) != type(1) ou blocs < 1:
#|             lever ErreurValeur("blocs doit être un entier strictement positif")
#|         soi.tokenizer = tokenizer
#|         soi.dimension = dimension
#|         soi.tetes = tetes
#|         soi.nombre_blocs = blocs
#|         soi.plongements = _matrice_aleatoire(tokenizer.taille(), dimension, graine, 0.5)
#|         soi.positions = encodage_positionnel(256, dimension)
#|         soi.poids_blocs = []
#|         pour b dans intervalle(blocs):
#|             soi.poids_blocs.ajouter(poids_bloc(dimension, graine + 101 * (b + 1)))
#|         soi.longueur_max = 256
#|
#|     def indices(soi, texte):
#|         """Identifiants de jetons du texte, avec <bos> et <eos>."""
#|         retourner soi.tokenizer.encoder(texte, Vrai)
#|
#|     def vecteurs(soi, texte):
#|         """Matrice des états cachés (jetons × dimension) pour le texte."""
#|         identifiants = soi.indices(texte)
#|         si longueur(identifiants) > soi.longueur_max:
#|             lever ErreurValeur("texte trop long : " + chaine(soi.longueur_max) + " jetons au maximum")
#|         x = []
#|         pour position dans intervalle(longueur(identifiants)):
#|             identifiant = identifiants[position]
#|             ligne = []
#|             pour j dans intervalle(soi.dimension):
#|                 ligne.ajouter(soi.plongements[identifiant][j] + soi.positions[position][j] * 0.05)
#|             x.ajouter(ligne)
#|         pour poids dans soi.poids_blocs:
#|             x = bloc_encodeur(x, poids, soi.tetes)
#|         retourner x
#|
#|     def representer(soi, texte):
#|         """Vecteur unique du texte : moyenne des états cachés."""
#|         etats = soi.vecteurs(texte)
#|         colonnes = soi.dimension
#|         resultat = _zeros(1, colonnes)[0]
#|         pour ligne dans etats:
#|             pour j dans intervalle(colonnes):
#|                 resultat[j] += ligne[j]
#|         pour j dans intervalle(colonnes):
#|             resultat[j] = resultat[j] / longueur(etats)
#|         retourner resultat
#|
#|     def similarite(soi, texte_a, texte_b):
#|         """Similarité cosinus entre deux textes, entre -1 et 1."""
#|         a = soi.representer(texte_a)
#|         b = soi.representer(texte_b)
#|         produit = 0.0
#|         norme_a = 0.0
#|         norme_b = 0.0
#|         pour j dans intervalle(soi.dimension):
#|             produit += a[j] * b[j]
#|             norme_a += a[j] * a[j]
#|             norme_b += b[j] * b[j]
#|         si norme_a == 0 ou norme_b == 0:
#|             retourner 0.0
#|         retourner produit / ((norme_a * norme_b) ** 0.5)
#|
#|     def proches(soi, texte, candidats, nombre=3):
#|         """Classe des textes candidats par similarité décroissante avec le texte."""
#|         si type(candidats) != type([]) or longueur(candidats) == 0:
#|             lever ErreurValeur("candidats doit être une liste non vide")
#|         si type(nombre) != type(1) ou nombre < 1:
#|             lever ErreurValeur("nombre doit être un entier strictement positif")
#|         scores = []
#|         pour candidat dans candidats:
#|             scores.ajouter((candidat, soi.similarite(texte, candidat)))
#|         scores = trier(scores, key=lambda paire: (-paire[1], paire[0]))
#|         limite = nombre si nombre < longueur(scores) sinon longueur(scores)
#|         retourner scores[0:limite]
#|
#|
#| class ClasseurTexte:
#|     """Classeur de textes : softmax linéaire entraîné sur les vecteurs du modèle."""
#|
#|     def __init__(soi, modele, classes, graine=7):
#|         si type(classes) != type([]) ou longueur(classes) < 2:
#|             lever ErreurValeur("classes doit contenir au moins deux étiquettes")
#|         vues = {}
#|         pour etiquette dans classes:
#|             si etiquette dans vues:
#|                 lever ErreurValeur("les classes doivent être uniques")
#|             vues[etiquette] = Vrai
#|         soi.modele = modele
#|         soi.classes = classes[:]
#|         soi.poids = _matrice_aleatoire(modele.dimension, longueur(classes), graine, 0.1)
#|         soi.biais = _zeros(1, longueur(classes))
#|         soi.entraine = Faux
#|
#|     def _indice_classe(soi, etiquette):
#|         pour i dans intervalle(longueur(soi.classes)):
#|             si soi.classes[i] == etiquette:
#|                 retourner i
#|         lever ErreurValeur("classe inconnue : « " + chaine(etiquette) + " »")
#|
#|     def _scores(soi, vecteur):
#|         resultat = []
#|         pour j dans intervalle(longueur(soi.classes)):
#|             total = soi.biais[0][j]
#|             pour i dans intervalle(soi.modele.dimension):
#|                 total += vecteur[i] * soi.poids[i][j]
#|             resultat.ajouter(total)
#|         retourner resultat
#|
#|     def probabilites(soi, texte):
#|         """Probabilités de chaque classe pour un texte."""
#|         scores = soi._scores(soi.modele.representer(texte))
#|         retourner softmax_lignes([scores])[0]
#|
#|     def entrainer(soi, textes, etiquettes, iterations=80, taux=0.2):
#|         """Entraîne la tête linéaire par descente de gradient sur l'entropie croisée."""
#|         si type(textes) != type([]) or type(etiquettes) != type([]):
#|             lever ErreurType("textes et etiquettes doivent être des listes")
#|         si longueur(textes) != longueur(etiquettes) ou longueur(textes) == 0:
#|             lever ErreurValeur("textes et etiquettes doivent avoir la même longueur non nulle")
#|         si type(iterations) != type(1) or iterations < 1:
#|             lever ErreurValeur("iterations doit être un entier strictement positif")
#|         si taux <= 0:
#|             lever ErreurValeur("taux doit être strictement positif")
#|         cibles = []
#|         pour etiquette dans etiquettes:
#|             cibles.ajouter(soi._indice_classe(etiquette))
#|         vecteurs = []
#|         pour texte dans textes:
#|             vecteurs.ajouter(soi.modele.representer(texte))
#|         n = longueur(textes)
#|         classes = longueur(soi.classes)
#|         pertes = []
#|         epoque = 0
#|         tantque epoque < iterations:
#|             grad_poids = _zeros(soi.modele.dimension, classes)
#|             grad_biais = _zeros(1, classes)
#|             perte = 0.0
#|             pour exemple dans intervalle(n):
#|                 probabilites = softmax_lignes([soi._scores(vecteurs[exemple])])[0]
#|                 cible = cibles[exemple]
#|                 perte += -log(probabilites[cible] + 0.000000000001)
#|                 pour j dans intervalle(classes):
#|                     delta = probabilites[j] - (1.0 si j == cible sinon 0.0)
#|                     grad_biais[0][j] += delta
#|                     pour i dans intervalle(soi.modele.dimension):
#|                         grad_poids[i][j] += vecteurs[exemple][i] * delta
#|             pour i dans intervalle(soi.modele.dimension):
#|                 pour j dans intervalle(classes):
#|                     soi.poids[i][j] = soi.poids[i][j] - taux * grad_poids[i][j] / n
#|             pour j dans intervalle(classes):
#|                 soi.biais[0][j] = soi.biais[0][j] - taux * grad_biais[0][j] / n
#|             pertes.ajouter(perte / n)
#|             epoque += 1
#|         soi.entraine = Vrai
#|         retourner {"pertes": pertes}
#|
#|     def predire(soi, texte):
#|         """Étiquette la plus probable pour un texte."""
#|         si non soi.entraine:
#|             lever ErreurValeur("entraînez d'abord le classeur avec entrainer(textes, etiquettes)")
#|         probabilites = soi.probabilites(texte)
#|         meilleur = 0
#|         pour j dans intervalle(1, longueur(probabilites)):
#|             si probabilites[j] > probabilites[meilleur]:
#|                 meilleur = j
#|         retourner soi.classes[meilleur]
#|
#|     def exactitude(soi, textes, etiquettes):
#|         """Proportion de textes classés correctement."""
#|         si type(textes) != type([]) or type(etiquettes) != type([]) or longueur(textes) != longueur(etiquettes) or longueur(textes) == 0:
#|             lever ErreurValeur("textes et etiquettes doivent être deux listes de même longueur non nulle")
#|         correctes = 0
#|         pour i dans intervalle(longueur(textes)):
#|             si soi.predire(textes[i]) == etiquettes[i]:
#|                 correctes += 1
#|         retourner correctes / longueur(textes)
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
