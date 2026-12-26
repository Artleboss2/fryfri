#@@FRYFRI:PAQUET langgraph@@
# ==========================================================================
# FRYFRI — paquet « langgraph »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/langgraph/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer langgraph » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_langgraph():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "langgraph")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "langgraph.fy")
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

installer_langgraph()
afficher("Paquet « langgraph » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER langgraph.fy@@
#| """Paquet langgraph (non officiel) : graphes d'états pour agents et flots.
#|
#| Réimplémentation pédagogique en Frython pur, écrite par Arthur Godart
#| (@Artleboss2), inspirée de LangGraph. Ce paquet est un projet NON OFFICIEL :
#| il n'est ni publié, ni approuvé par le projet LangGraph officiel, et il ne
#| provient pas de son dépôt. Aucune dépendance externe n'est utilisée.
#|
#| Un graphe d'états exécute des fonctions (« nœuds ») qui reçoivent une copie
#| de l'état (un dictionnaire) et renvoient une mise à jour partielle ou Rien.
#| Les mises à jour sont fusionnées avec des réducteurs : remplacer (défaut),
#| ajouter, unique, fusionner, additionner, maximum, minimum. Les arêtes simples,
#| conditionnelles et multiples (branches parallèles) avancent par superpositions :
#| tous les nœuds actifs d'une superposition reçoivent le même état de départ,
#| puis leurs mises à jour sont fusionnées. Une Memoire de points de contrôle
#| permet de suivre plusieurs fils et de suspendre avant certains nœuds.
#|
#| Utilisation :
#|     importer langgraph
#|     g = langgraph.GrapheEtat()
#|     g.ajouter_noeud("saluer", lambda etat: {"message": "bonjour " + etat["nom"]})
#|     g.ajouter_arete(langgraph.DEBUT, "saluer")
#|     g.ajouter_arete("saluer", langgraph.FIN)
#|     afficher(g.finaliser().invoke({"nom": "Frython"}))
#| """
#|
#| DEBUT = "__debut__"
#| FIN = "__fin__"
#|
#|
#| def _copier_valeur(valeur):
#|     si type(valeur) == type([]):
#|         retourner [_copier_valeur(element) pour element dans valeur]
#|     si type(valeur) == type({}):
#|         resultat = {}
#|         pour cle dans valeur.cles():
#|             resultat[cle] = _copier_valeur(valeur[cle])
#|         retourner resultat
#|     retourner valeur
#|
#|
#| def _verifier_texte(valeur, nom):
#|     si type(valeur) != type(""):
#|         lever ErreurType(nom + " doit être une chaîne de caractères")
#|     si valeur.supprimer_espaces() == "":
#|         lever ErreurValeur(nom + " ne peut pas être vide")
#|
#|
#| def reducteur_remplacer(ancien, nouveau):
#|     """Remplace l'ancienne valeur par la nouvelle (réducteur par défaut)."""
#|     retourner nouveau
#|
#|
#| def reducteur_ajouter(ancien, nouveau):
#|     """Concatène deux listes ; une clé absente (Rien) démarre une nouvelle liste."""
#|     si nouveau == Rien:
#|         retourner ancien
#|     si type(nouveau) != type([]):
#|         lever ErreurType("reducteur_ajouter attend une liste")
#|     si ancien == Rien:
#|         retourner nouveau[:]
#|     si type(ancien) != type([]):
#|         lever ErreurType("reducteur_ajouter attend une liste comme ancienne valeur")
#|     retourner ancien + nouveau
#|
#|
#| def reducteur_unique(ancien, nouveau):
#|     """Ajoute à une liste les éléments absents, sans doublon."""
#|     si nouveau == Rien:
#|         retourner ancien
#|     si type(nouveau) != type([]):
#|         lever ErreurType("reducteur_unique attend une liste")
#|     si ancien == Rien:
#|         base = []
#|     sinon:
#|         si type(ancien) != type([]):
#|             lever ErreurType("reducteur_unique attend une liste comme ancienne valeur")
#|         base = ancien[:]
#|     pour element dans nouveau:
#|         si non (element dans base):
#|             base.ajouter(element)
#|     retourner base
#|
#|
#| def reducteur_fusionner(ancien, nouveau):
#|     """Fusionne deux dictionnaires ; les clés de nouveau écrasent les anciennes."""
#|     si nouveau == Rien:
#|         retourner ancien
#|     si type(nouveau) != type({}):
#|         lever ErreurType("reducteur_fusionner attend un dictionnaire")
#|     si ancien == Rien:
#|         base = {}
#|     sinon:
#|         si type(ancien) != type({}):
#|             lever ErreurType("reducteur_fusionner attend un dictionnaire comme ancienne valeur")
#|         base = ancien.copier()
#|     pour cle dans nouveau.cles():
#|         base[cle] = nouveau[cle]
#|     retourner base
#|
#|
#| def reducteur_additionner(ancien, nouveau):
#|     """Additionne deux nombres ; une clé absente (Rien) vaut zéro."""
#|     si nouveau == Rien:
#|         retourner ancien
#|     si type(nouveau) != type(1) et type(nouveau) != type(1.0):
#|         lever ErreurType("reducteur_additionner attend un nombre")
#|     si ancien == Rien:
#|         retourner nouveau
#|     si type(ancien) != type(1) et type(ancien) != type(1.0):
#|         lever ErreurType("reducteur_additionner attend un nombre comme ancienne valeur")
#|     retourner ancien + nouveau
#|
#|
#| def reducteur_maximum(ancien, nouveau):
#|     """Conserve la plus grande des deux valeurs."""
#|     si nouveau == Rien:
#|         retourner ancien
#|     si ancien == Rien:
#|         retourner nouveau
#|     retourner ancien si ancien >= nouveau sinon nouveau
#|
#|
#| def reducteur_minimum(ancien, nouveau):
#|     """Conserve la plus petite des deux valeurs."""
#|     si nouveau == Rien:
#|         retourner ancien
#|     si ancien == Rien:
#|         retourner nouveau
#|     retourner ancien si ancien <= nouveau sinon nouveau
#|
#|
#| class Memoire:
#|     """Points de contrôle en mémoire, rangés par fil d'exécution."""
#|
#|     def __init__(soi):
#|         soi._points = {}
#|         soi._historique = {}
#|
#|     def sauvegarder(soi, fil, instantane):
#|         """Enregistre une copie de l'instantané pour ce fil d'exécution."""
#|         _verifier_texte(fil, "le nom du fil")
#|         soi._points[fil] = _copier_valeur(instantane)
#|         si non (fil dans soi._historique):
#|             soi._historique[fil] = []
#|         soi._historique[fil].ajouter(_copier_valeur(instantane))
#|
#|     def charger(soi, fil):
#|         """Renvoie une copie du dernier instantané du fil, ou Rien."""
#|         si non (fil dans soi._points):
#|             retourner Rien
#|         retourner _copier_valeur(soi._points[fil])
#|
#|     def historique(soi, fil):
#|         """Liste des instantanés enregistrés pour ce fil, du plus ancien au plus récent."""
#|         si non (fil dans soi._historique):
#|             retourner []
#|         retourner _copier_valeur(soi._historique[fil])
#|
#|     def fils(soi):
#|         """Liste triée des fils enregistrés."""
#|         retourner trier(soi._points.cles())
#|
#|     def oublier(soi, fil):
#|         """Oublie les points de contrôle et l'historique de ce fil d'exécution."""
#|         si fil dans soi._points:
#|             soi._points.extraire(fil)
#|         si fil dans soi._historique:
#|             soi._historique.extraire(fil)
#|
#|
#| def _id_mermaid(nom):
#|     retourner nom.remplacer(" ", "_").remplacer(":", "_").remplacer("\"", "_")
#|
#|
#| def _diagramme_mermaid(noeuds, aretes, conditionnelles, entrees):
#|     lignes = ["graph TD"]
#|     lignes.ajouter("  DEBUT([\"Début\"])")
#|     pour nom dans trier(noeuds.cles()):
#|         lignes.ajouter("  " + _id_mermaid(nom) + "[\"" + nom + "\"]")
#|     lignes.ajouter("  FIN([\"Fin\"])")
#|     pour entree dans entrees:
#|         lignes.ajouter("  DEBUT --> " + _id_mermaid(entree))
#|     si DEBUT dans conditionnelles:
#|         cond = conditionnelles[DEBUT]
#|         pour cle dans trier(cond["correspondance"].cles(), key=lambda valeur: chaine(valeur)):
#|             cibles = cond["correspondance"][cle]
#|             si type(cibles) != type([]):
#|                 cibles = [cibles]
#|             pour cible dans cibles:
#|                 identifiant = "FIN" si cible == FIN sinon _id_mermaid(cible)
#|                 lignes.ajouter("  DEBUT -.->|\"" + chaine(cle) + "\"| " + identifiant)
#|     pour depart dans trier(aretes.cles()):
#|         pour cible dans aretes[depart]:
#|             identifiant = "FIN" si cible == FIN sinon _id_mermaid(cible)
#|             lignes.ajouter("  " + _id_mermaid(depart) + " --> " + identifiant)
#|     pour depart dans trier(conditionnelles.cles()):
#|         si depart == DEBUT:
#|             continuer
#|         cond = conditionnelles[depart]
#|         pour cle dans trier(cond["correspondance"].cles(), key=lambda valeur: chaine(valeur)):
#|             cibles = cond["correspondance"][cle]
#|             si type(cibles) != type([]):
#|                 cibles = [cibles]
#|             pour cible dans cibles:
#|                 identifiant = "FIN" si cible == FIN sinon _id_mermaid(cible)
#|                 lignes.ajouter("  " + _id_mermaid(depart) + " -.->|\"" + chaine(cle) + "\"| " + identifiant)
#|     retourner "\n".joindre(lignes)
#|
#|
#| class GrapheEtat:
#|     """Constructeur de graphe d'états : nœuds, arêtes et réducteurs."""
#|
#|     def __init__(soi, reducteurs=Rien, nom="graphe"):
#|         _verifier_texte(nom, "le nom du graphe")
#|         soi.nom = nom
#|         soi.reducteurs = {}
#|         si reducteurs != Rien:
#|             si type(reducteurs) != type({}):
#|                 lever ErreurType("reducteurs doit être un dictionnaire clé → fonction")
#|             pour cle dans reducteurs.cles():
#|                 si non appelable(reducteurs[cle]):
#|                     lever ErreurType("le réducteur de la clé « " + chaine(cle) + " » doit être appelable")
#|                 soi.reducteurs[cle] = reducteurs[cle]
#|         soi.noeuds = {}
#|         soi.aretes = {}
#|         soi.conditionnelles = {}
#|         soi.entrees = []
#|         soi.finalise = Faux
#|
#|     def _verifier_modifiable(soi, action):
#|         si soi.finalise:
#|             lever ErreurValeur("graphe déjà finalisé : impossible de " + action)
#|
#|     def ajouter_noeud(soi, nom, fonction):
#|         """Ajoute un nœud : une fonction qui reçoit une copie de l'état."""
#|         soi._verifier_modifiable("ajouter un nœud")
#|         _verifier_texte(nom, "le nom du nœud")
#|         si nom == DEBUT ou nom == FIN:
#|             lever ErreurValeur("les noms DEBUT et FIN sont réservés")
#|         si nom dans soi.noeuds:
#|             lever ErreurValeur("le nœud « " + nom + " » existe déjà")
#|         si non appelable(fonction):
#|             lever ErreurType("la fonction du nœud « " + nom + " » doit être appelable")
#|         soi.noeuds[nom] = fonction
#|         retourner soi
#|
#|     def _verifier_source(soi, depart):
#|         _verifier_texte(depart, "le nœud de départ")
#|         si depart == FIN:
#|             lever ErreurValeur("FIN ne peut pas être un nœud de départ")
#|         si depart != DEBUT et non (depart dans soi.noeuds):
#|             lever ErreurValeur("nœud de départ inconnu : « " + depart + " »")
#|
#|     def _verifier_cible(soi, cible):
#|         _verifier_texte(cible, "le nœud d'arrivée")
#|         si cible == DEBUT:
#|             lever ErreurValeur("DEBUT ne peut pas être une cible")
#|         si cible != FIN et non (cible dans soi.noeuds):
#|             lever ErreurValeur("nœud d'arrivée inconnu : « " + cible + " »")
#|
#|     def ajouter_arete(soi, depart, arrivee):
#|         """Ajoute une arête orientée ; plusieurs arêtes depuis un nœud créent des branches parallèles."""
#|         soi._verifier_modifiable("ajouter une arête")
#|         soi._verifier_source(depart)
#|         soi._verifier_cible(arrivee)
#|         si depart == DEBUT:
#|             si arrivee == FIN:
#|                 lever ErreurValeur("une arête DEBUT → FIN ne définit aucun nœud d'entrée")
#|             si non (arrivee dans soi.entrees):
#|                 soi.entrees.ajouter(arrivee)
#|             retourner soi
#|         si non (depart dans soi.aretes):
#|             soi.aretes[depart] = []
#|         si non (arrivee dans soi.aretes[depart]):
#|             soi.aretes[depart].ajouter(arrivee)
#|         retourner soi
#|
#|     def ajouter_arete_conditionnelle(soi, depart, routeur, correspondance):
#|         """Ajoute un routage conditionnel : routeur(état) renvoie une clé de correspondance.
#|
#|         Chaque valeur de correspondance est un nom de nœud, FIN, ou une liste de
#|         nœuds (branches parallèles).
#|         """
#|         soi._verifier_modifiable("ajouter une arête conditionnelle")
#|         soi._verifier_source(depart)
#|         si depart dans soi.conditionnelles:
#|             lever ErreurValeur("une arête conditionnelle existe déjà depuis « " + depart + " »")
#|         si non appelable(routeur):
#|             lever ErreurType("routeur doit être appelable")
#|         si type(correspondance) != type({}) ou longueur(correspondance) == 0:
#|             lever ErreurValeur("correspondance doit être un dictionnaire non vide")
#|         copie = {}
#|         pour cle dans correspondance.cles():
#|             cibles = correspondance[cle]
#|             si type(cibles) == type([]):
#|                 si longueur(cibles) == 0:
#|                     lever ErreurValeur("la correspondance de « " + chaine(cle) + " » est une liste vide")
#|                 pour cible dans cibles:
#|                     soi._verifier_cible(cible)
#|             sinon:
#|                 soi._verifier_cible(cibles)
#|             copie[cle] = cibles
#|         soi.conditionnelles[depart] = {"routeur": routeur, "correspondance": copie}
#|         retourner soi
#|
#|     def definir_entree(soi, nom):
#|         """Définit le nœud d'entrée (remplace les entrées précédentes)."""
#|         soi._verifier_modifiable("définir l'entrée")
#|         soi._verifier_cible(nom)
#|         si nom == FIN:
#|             lever ErreurValeur("FIN ne peut pas être le nœud d'entrée")
#|         soi.entrees = [nom]
#|         retourner soi
#|
#|     def diagramme_mermaid(soi):
#|         """Représentation Mermaid du graphe finalisé."""
#|         retourner _diagramme_mermaid(soi.noeuds, soi.aretes, soi.conditionnelles, soi.entrees)
#|
#|     def finaliser(soi):
#|         """Vérifie le graphe et renvoie un GrapheCompile exécutable."""
#|         si soi.finalise:
#|             lever ErreurValeur("ce graphe est déjà finalisé")
#|         si longueur(soi.noeuds) == 0:
#|             lever ErreurValeur("le graphe ne contient aucun nœud")
#|         si longueur(soi.entrees) == 0 et non (DEBUT dans soi.conditionnelles):
#|             lever ErreurValeur("aucun point d'entrée : ajoutez une arête DEBUT → nœud ou un routage depuis DEBUT")
#|         si longueur(soi.entrees) > 0 et DEBUT dans soi.conditionnelles:
#|             lever ErreurValeur("point d'entrée défini deux fois depuis DEBUT")
#|         pour depart dans soi.aretes.cles():
#|             soi._verifier_source(depart)
#|             pour cible dans soi.aretes[depart]:
#|                 soi._verifier_cible(cible)
#|         pour depart dans soi.conditionnelles.cles():
#|             soi._verifier_source(depart)
#|             cond = soi.conditionnelles[depart]
#|             si non appelable(cond["routeur"]):
#|                 lever ErreurType("routeur doit être appelable")
#|             pour cle dans cond["correspondance"].cles():
#|                 cibles = cond["correspondance"][cle]
#|                 si type(cibles) == type([]):
#|                     pour cible dans cibles:
#|                         soi._verifier_cible(cible)
#|                 sinon:
#|                     soi._verifier_cible(cibles)
#|         soi.finalise = Vrai
#|         retourner GrapheCompile(soi)
#|
#|
#| class GrapheCompile:
#|     """Graphe finalisé : invoke, flux, reprise sur point de contrôle et diagramme."""
#|
#|     def __init__(soi, graphe):
#|         soi.nom = graphe.nom
#|         soi.noeuds = graphe.noeuds
#|         soi.aretes = graphe.aretes
#|         soi.conditionnelles = graphe.conditionnelles
#|         soi.reducteurs = graphe.reducteurs
#|         soi.entrees = graphe.entrees
#|
#|     def diagramme_mermaid(soi):
#|         """Représentation Mermaid du graphe finalisé."""
#|         retourner _diagramme_mermaid(soi.noeuds, soi.aretes, soi.conditionnelles, soi.entrees)
#|
#|     def _verifier_options(soi, options):
#|         si options == Rien:
#|             retourner {}
#|         si type(options) != type({}):
#|             lever ErreurType("options doit être un dictionnaire")
#|         options = options.copier()
#|         limite = options.obtenir("limite", 25)
#|         si type(limite) != type(1) ou limite < 1:
#|             lever ErreurValeur("limite doit être un entier strictement positif")
#|         interruptions = options.obtenir("interruption_avant", [])
#|         si type(interruptions) != type([]):
#|             lever ErreurType("interruption_avant doit être une liste de noms de nœuds")
#|         callback = options.obtenir("sur_etape", Rien)
#|         si callback != Rien et non appelable(callback):
#|             lever ErreurType("sur_etape doit être une fonction ou Rien")
#|         retourner options
#|
#|     def _reducteur_pour(soi, cle):
#|         si cle dans soi.reducteurs:
#|             retourner soi.reducteurs[cle]
#|         retourner reducteur_remplacer
#|
#|     def _fusionner(soi, etat, mise_a_jour, origine):
#|         si mise_a_jour == Rien:
#|             retourner
#|         si type(mise_a_jour) != type({}):
#|             lever ErreurType("le nœud « " + origine + " » doit renvoyer un dictionnaire ou Rien")
#|         pour cle dans trier(mise_a_jour.cles(), key=lambda valeur: chaine(valeur)):
#|             valeur = mise_a_jour[cle]
#|             si cle dans etat:
#|                 etat[cle] = soi._reducteur_pour(cle)(etat[cle], _copier_valeur(valeur))
#|             sinon:
#|                 si cle dans soi.reducteurs:
#|                     etat[cle] = soi.reducteurs[cle](Rien, _copier_valeur(valeur))
#|                 sinon:
#|                     etat[cle] = _copier_valeur(valeur)
#|
#|     def _cibles_conditionnelles(soi, depart, etat):
#|         cond = soi.conditionnelles[depart]
#|         cle = cond["routeur"](_copier_valeur(etat))
#|         si non (cle dans cond["correspondance"]):
#|             lever ErreurValeur(
#|                 "routage inconnu depuis « " + depart + " » : « " + chaine(cle) + " » (attendu : "
#|                 + ", ".joindre(trier([chaine(c) pour c dans cond["correspondance"].cles()])) + ")"
#|             )
#|         cibles = cond["correspondance"][cle]
#|         si type(cibles) != type([]):
#|             retourner [cibles]
#|         retourner cibles[:]
#|
#|     def _destinations(soi, noeud, etat):
#|         cibles = []
#|         si noeud dans soi.aretes:
#|             pour cible dans soi.aretes[noeud]:
#|                 si non (cible dans cibles):
#|                     cibles.ajouter(cible)
#|         si noeud dans soi.conditionnelles:
#|             pour cible dans soi._cibles_conditionnelles(noeud, etat):
#|                 si non (cible dans cibles):
#|                     cibles.ajouter(cible)
#|         retourner cibles
#|
#|     def _actifs_initiaux(soi, etat):
#|         si DEBUT dans soi.conditionnelles:
#|             actifs = []
#|             pour cible dans soi._cibles_conditionnelles(DEBUT, etat):
#|                 si cible != FIN et non (cible dans actifs):
#|                     actifs.ajouter(cible)
#|             retourner actifs
#|         si longueur(soi.entrees) == 0:
#|             lever ErreurValeur("aucun point d'entrée dans le graphe")
#|         retourner soi.entrees[:]
#|
#|     def _executer(soi, etat, actifs, options):
#|         memoire = options.obtenir("memoire", Rien)
#|         fil = options.obtenir("fil", Rien)
#|         limite = options.obtenir("limite", 25)
#|         interruptions = options.obtenir("interruption_avant", [])
#|         callback = options.obtenir("sur_etape", Rien)
#|         si memoire != Rien et fil == Rien:
#|             lever ErreurValeur("indiquez fil avec memoire pour enregistrer les points de contrôle")
#|         si fil != Rien and type(fil) != type(""):
#|             lever ErreurType("fil doit être une chaîne")
#|         etapes = []
#|         compteur = 0
#|         tantque longueur(actifs) > 0:
#|             compteur += 1
#|             si compteur > limite:
#|                 lever ErreurValeur("limite de superpositions dépassée (" + chaine(limite) + ") : cycle probable")
#|             pour noeud dans actifs:
#|                 si noeud dans interruptions:
#|                     instantane = {"etat": _copier_valeur(etat), "actifs": actifs[:], "termine": Faux, "interrompu": noeud}
#|                     si memoire != Rien et fil != Rien:
#|                         memoire.sauvegarder(fil, instantane)
#|                     retourner {"etat": etat, "termine": Faux, "interrompu": noeud, "etapes": etapes}
#|             etat_avant = _copier_valeur(etat)
#|             mises_a_jour = {}
#|             pour noeud dans actifs:
#|                 resultat = soi.noeuds[noeud](_copier_valeur(etat))
#|                 si resultat != Rien:
#|                     si type(resultat) != type({}):
#|                         lever ErreurType("le nœud « " + noeud + " » doit renvoyer un dictionnaire ou Rien")
#|                     mises_a_jour[noeud] = resultat
#|             pour noeud dans actifs:
#|                 si noeud dans mises_a_jour:
#|                     soi._fusionner(etat, mises_a_jour[noeud], noeud)
#|             prochains = []
#|             pour noeud dans actifs:
#|                 pour cible dans soi._destinations(noeud, etat):
#|                     si cible == FIN:
#|                         continuer
#|                     si non (cible dans prochains):
#|                         prochains.ajouter(cible)
#|             pour noeud dans actifs:
#|                 etape = {
#|                     "noeud": noeud,
#|                     "etat_avant": _copier_valeur(etat_avant),
#|                     "mise_a_jour": _copier_valeur(mises_a_jour.obtenir(noeud, Rien)),
#|                     "etat_apres": _copier_valeur(etat),
#|                 }
#|                 etapes.ajouter(etape)
#|                 si callback != Rien:
#|                     callback(_copier_valeur(etape))
#|             actifs = prochains
#|             si memoire != Rien et fil != Rien:
#|                 memoire.sauvegarder(fil, {"etat": _copier_valeur(etat), "actifs": actifs[:], "termine": longueur(actifs) == 0, "interrompu": Rien})
#|         retourner {"etat": etat, "termine": Vrai, "interrompu": Rien, "etapes": etapes}
#|
#|     def _resultat_public(soi, resultat):
#|         etat = _copier_valeur(resultat["etat"])
#|         si resultat["interrompu"] != Rien:
#|             etat["__interrompu__"] = resultat["interrompu"]
#|         retourner etat
#|
#|     def invoke(soi, etat_initial=Rien, options=Rien):
#|         """Exécute le graphe et renvoie l'état final (ou l'état suspendu).
#|
#|         options : {"memoire": Memoire, "fil": "nom", "limite": 25,
#|         "interruption_avant": ["noeud"], "sur_etape": fonction}.
#|         Si etat_initial vaut Rien et qu'un point de contrôle existe pour le fil,
#|         l'exécution reprend depuis ce point.
#|         """
#|         opts = soi._verifier_options(options)
#|         memoire = opts.obtenir("memoire", Rien)
#|         fil = opts.obtenir("fil", Rien)
#|         actifs = []
#|         si etat_initial == Rien:
#|             point = Rien
#|             si memoire != Rien et fil != Rien:
#|                 point = memoire.charger(fil)
#|             si point != Rien:
#|                 etat = _copier_valeur(point["etat"])
#|                 si point.obtenir("termine", Faux) == Vrai:
#|                     retourner soi._resultat_public({"etat": etat, "interrompu": Rien})
#|                 actifs = point["actifs"][:]
#|             sinon:
#|                 etat = {}
#|                 actifs = soi._actifs_initiaux(_copier_valeur(etat))
#|         sinon:
#|             si type(etat_initial) != type({}):
#|                 lever ErreurType("l'état initial doit être un dictionnaire")
#|             etat = _copier_valeur(etat_initial)
#|             si "__interrompu__" dans etat:
#|                 etat.extraire("__interrompu__")
#|             actifs = soi._actifs_initiaux(_copier_valeur(etat))
#|         resultat = soi._executer(etat, actifs, opts)
#|         retourner soi._resultat_public(resultat)
#|
#|     def reprendre(soi, fil, mises_a_jour=Rien, options=Rien):
#|         """Reprend un fil suspendu, avec des mises à jour humaines facultatives."""
#|         _verifier_texte(fil, "le nom du fil")
#|         opts = soi._verifier_options(options)
#|         memoire = opts.obtenir("memoire", Rien)
#|         si memoire == Rien:
#|             lever ErreurValeur("reprendre attend une Memoire dans options")
#|         point = memoire.charger(fil)
#|         si point == Rien:
#|             lever ErreurValeur("aucun point de contrôle pour le fil « " + fil + " »")
#|         etat = _copier_valeur(point["etat"])
#|         si point.obtenir("termine", Faux) == Vrai:
#|             retourner etat
#|         si mises_a_jour != Rien:
#|             soi._fusionner(etat, mises_a_jour, "reprise")
#|         opts["fil"] = fil
#|         opts["memoire"] = memoire
#|         resultat = soi._executer(etat, point["actifs"][:], opts)
#|         retourner soi._resultat_public(resultat)
#|
#|     def point(soi, memoire, fil):
#|         """Renvoie une copie du dernier instantané enregistré pour le fil, ou Rien."""
#|         si memoire == Rien:
#|             lever ErreurValeur("point attend une Memoire")
#|         retourner memoire.charger(fil)
#|
#|     def flux(soi, etat_initial=Rien, options=Rien):
#|         """Exécute le graphe et renvoie les étapes détaillées.
#|
#|         Renvoie {"etapes": [...], "etat": ..., "interrompu": ..., "termine": ...}.
#|         Chaque étape contient noeud, etat_avant, mise_a_jour et etat_apres.
#|         Si etat_initial vaut Rien et qu'un point de contrôle existe pour le fil,
#|         l'exécution reprend depuis ce point, comme invoke.
#|         """
#|         opts = soi._verifier_options(options)
#|         memoire = opts.obtenir("memoire", Rien)
#|         fil = opts.obtenir("fil", Rien)
#|         actifs = []
#|         si etat_initial == Rien:
#|             point = Rien
#|             si memoire != Rien et fil != Rien:
#|                 point = memoire.charger(fil)
#|             si point != Rien:
#|                 etat = _copier_valeur(point["etat"])
#|                 si point.obtenir("termine", Faux) == Vrai:
#|                     retourner {"etapes": [], "etat": etat, "interrompu": Rien, "termine": Vrai}
#|                 actifs = point["actifs"][:]
#|             sinon:
#|                 etat = {}
#|                 actifs = soi._actifs_initiaux(_copier_valeur(etat))
#|         sinon:
#|             si type(etat_initial) != type({}):
#|                 lever ErreurType("l'état initial doit être un dictionnaire")
#|             etat = _copier_valeur(etat_initial)
#|             si "__interrompu__" dans etat:
#|                 etat.extraire("__interrompu__")
#|             actifs = soi._actifs_initiaux(_copier_valeur(etat))
#|         resultat = soi._executer(etat, actifs, opts)
#|         retourner {
#|             "etapes": resultat["etapes"],
#|             "etat": _copier_valeur(resultat["etat"]),
#|             "interrompu": resultat["interrompu"],
#|             "termine": resultat["termine"],
#|         }
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
