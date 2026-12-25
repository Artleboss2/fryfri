#@@FRYFRI:PAQUET processeur@@
# ==========================================================================
# FRYFRI — paquet « processeur »
# Fichier généré automatiquement par outils/generer_paquets.py.
# Ne pas modifier à la main : modifiez les sources dans paquets/processeur/source/.
#
# Ce fichier autonome contient :
#   • le script d'installation Frython, exécuté par « fryfri --installer processeur » ;
#   • le code du paquet, encodé en commentaires « #| ».
# ==========================================================================

#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_processeur():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "processeur")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "processeur.fy")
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

installer_processeur()
afficher("Paquet « processeur » installé.")
#@@FRYFRI:INSTALLATION:FIN@@

#@@FRYFRI:PAQUET:DEBUT@@
#@@FRYFRI:FICHIER processeur.fy@@
#| """Paquet processeur : émulateur de processeur à registres.
#|
#| Inspiré d'Unicorn, écrit en Frython pur. La classe Processeur simule une petite
#| machine à huit registres (rax, rbx, rcx, rdx, rsi, rdi, rsp, rip), une mémoire
#| indexée par adresse entière, une pile et des drapeaux.
#|
#| Jeu d'instructions (noms français, alias anglais acceptés) :
#|     copier / mov        destination ← source
#|     ajouter / add       destination ← destination + source
#|     soustraire / sub    destination ← destination − source
#|     multiplier / mul    destination ← destination × source
#|     diviser / div       division entière
#|     reste / mod         reste de la division
#|     comparer / cmp      met à jour les drapeaux zero et signe
#|     sauter / jmp        rip ← cible
#|     sauter_si_egal / je, sauter_si_different / jne
#|     sauter_si_plus_petit / jl, sauter_si_plus_grand / jg
#|     sauter_si_plus_petit_ou_egal / jle, sauter_si_plus_grand_ou_egal / jge
#|     charger / load      destination ← mémoire[adresse]
#|     enregistrer / store mémoire[adresse] ← source
#|     empiler / push      pile ← source
#|     depiler / pop       destination ← pile
#|     appeler / call      empile l'adresse de retour puis saute
#|     retourner / ret     dépile l'adresse de retour
#|     arreter / hlt       arrête la machine
#|     rien / nop          ne fait rien
#|
#| Les opérandes sont des entiers, des noms de registres, ou « [adresse] » /
#| « [registre] » pour un accès mémoire.
#|
#| Utilisation :
#|     importer processeur
#|     machine = processeur.Processeur()
#|     machine.charger([("copier", "rax", 21), ("ajouter", "rax", "rax"), ("arreter",)])
#|     machine.lancer()
#|     afficher(machine.lire_registre("rax"))
#| """
#|
#| _REGISTRES_INITIAUX = {
#|     "rax": 0,
#|     "rbx": 0,
#|     "rcx": 0,
#|     "rdx": 0,
#|     "rsi": 0,
#|     "rdi": 0,
#|     "rsp": 1024,
#|     "rip": 0
#| }
#|
#| _ALIAS_INSTRUCTIONS = {
#|     "mov": "copier",
#|     "add": "ajouter",
#|     "sub": "soustraire",
#|     "mul": "multiplier",
#|     "div": "diviser",
#|     "mod": "reste",
#|     "cmp": "comparer",
#|     "jmp": "sauter",
#|     "je": "sauter_si_egal",
#|     "jne": "sauter_si_different",
#|     "jl": "sauter_si_plus_petit",
#|     "jg": "sauter_si_plus_grand",
#|     "jle": "sauter_si_plus_petit_ou_egal",
#|     "jge": "sauter_si_plus_grand_ou_egal",
#|     "load": "charger",
#|     "store": "enregistrer",
#|     "push": "empiler",
#|     "pop": "depiler",
#|     "call": "appeler",
#|     "ret": "retourner",
#|     "hlt": "arreter",
#|     "nop": "rien"
#| }
#|
#|
#| def _est_nombre(valeur):
#|     retourner type(valeur) == type(1) ou type(valeur) == type(1.0)
#|
#|
#| def _est_entier_texte(texte):
#|     si texte == "":
#|         retourner Faux
#|     debut = 0
#|     si texte[0] == "-" ou texte[0] == "+":
#|         debut = 1
#|     si debut >= longueur(texte):
#|         retourner Faux
#|     pour i dans intervalle(debut, longueur(texte)):
#|         code = ordinal(texte[i])
#|         si code < 48 ou code > 57:
#|             retourner Faux
#|     retourner Vrai
#|
#|
#| def _est_adresse(operande):
#|     retourner type(operande) == type(1) et operande >= 0
#|
#|
#| classe Processeur:
#|     """Petit processeur à registres simulé en Frython pur."""
#|
#|     def __init__(soi):
#|         soi._remettre_a_zero()
#|
#|     def _remettre_a_zero(soi):
#|         soi.registres = {}
#|         pour nom dans _REGISTRES_INITIAUX.cles():
#|             soi.registres[nom] = _REGISTRES_INITIAUX[nom]
#|         soi.memoire = {}
#|         soi.drapeaux = {"zero": Faux, "signe": Faux}
#|         soi.instructions = {}
#|         soi.pas = 0
#|         soi.arrete = Faux
#|
#|     def reinitialiser(soi):
#|         """Efface registres, mémoire, drapeaux et programme."""
#|         soi._remettre_a_zero()
#|
#|     def charger(soi, programme, adresse=0):
#|         """Charge une liste d'instructions à partir de l'adresse donnée."""
#|         si type(programme) != type([]):
#|             lever ErreurType("le programme doit être une liste d'instructions")
#|         si non _est_adresse(adresse):
#|             lever ErreurValeur("l'adresse de chargement doit être un entier positif ou nul")
#|         soi._remettre_a_zero()
#|         pour i dans intervalle(longueur(programme)):
#|             instruction = programme[i]
#|             si type(instruction) != type([]) et type(instruction) != type(()):
#|                 lever ErreurType("chaque instruction doit être une liste ou un couple")
#|             soi.instructions[adresse + i] = instruction
#|         soi.registres["rip"] = adresse
#|
#|     def ecrire_registre(soi, nom, valeur):
#|         """Écrit une valeur dans un registre nommé."""
#|         si non (nom dans soi.registres):
#|             lever ErreurValeur("registre inconnu : « " + chaine(nom) + " »")
#|         si non _est_nombre(valeur):
#|             lever ErreurType("la valeur d'un registre doit être un nombre")
#|         soi.registres[nom] = valeur
#|
#|     def lire_registre(soi, nom):
#|         """Lit la valeur d'un registre nommé."""
#|         si non (nom dans soi.registres):
#|             lever ErreurValeur("registre inconnu : « " + chaine(nom) + " »")
#|         retourner soi.registres[nom]
#|
#|     def lire_drapeau(soi, nom):
#|         """Lit un drapeau : « zero » ou « signe »."""
#|         si non (nom dans soi.drapeaux):
#|             lever ErreurValeur("drapeau inconnu : « " + chaine(nom) + " »")
#|         retourner soi.drapeaux[nom]
#|
#|     def ecrire_memoire(soi, adresse, valeur):
#|         """Écrit une valeur à une adresse mémoire entière."""
#|         si non _est_adresse(adresse):
#|             lever ErreurValeur("l'adresse mémoire doit être un entier positif ou nul")
#|         si non _est_nombre(valeur):
#|             lever ErreurType("la valeur écrite en mémoire doit être un nombre")
#|         soi.memoire[adresse] = valeur
#|
#|     def lire_memoire(soi, adresse):
#|         """Lit la mémoire à une adresse (0 par défaut)."""
#|         si non _est_adresse(adresse):
#|             lever ErreurValeur("l'adresse mémoire doit être un entier positif ou nul")
#|         retourner soi.memoire.obtenir(adresse, 0)
#|
#|     def empiler(soi, valeur):
#|         """Empile une valeur sur la pile (le pointeur rsp décroît)."""
#|         si non _est_nombre(valeur):
#|             lever ErreurType("la valeur empilée doit être un nombre")
#|         soi.registres["rsp"] -= 1
#|         soi.memoire[soi.registres["rsp"]] = valeur
#|
#|     def depiler(soi):
#|         """Dépile une valeur de la pile (le pointeur rsp croît)."""
#|         adresse = soi.registres["rsp"]
#|         valeur = soi.memoire.obtenir(adresse, 0)
#|         soi.memoire[adresse] = 0
#|         soi.registres["rsp"] = adresse + 1
#|         retourner valeur
#|
#|     def etat(soi):
#|         """Instantané de la machine : registres, drapeaux, pas, arrêt."""
#|         retourner {
#|             "registres": soi.registres.copier(),
#|             "drapeaux": soi.drapeaux.copier(),
#|             "pas": soi.pas,
#|             "arrete": soi.arrete
#|         }
#|
#|     def _adresse_indirecte(soi, operande):
#|         interieur = operande[1:longueur(operande) - 1].supprimer_espaces()
#|         si interieur dans soi.registres:
#|             valeur = soi.registres[interieur]
#|             si valeur < 0:
#|                 lever ErreurValeur("adresse mémoire négative")
#|             retourner entier(valeur)
#|         si _est_entier_texte(interieur):
#|             valeur = entier(interieur)
#|             si valeur < 0:
#|                 lever ErreurValeur("adresse mémoire négative")
#|             retourner valeur
#|         lever ErreurValeur("adresse mémoire invalide : « " + operande + " »")
#|
#|     def _lire_operande(soi, operande):
#|         si type(operande) == type(1):
#|             retourner operande
#|         si type(operande) == type(""):
#|             si operande dans soi.registres:
#|                 retourner soi.registres[operande]
#|             si longueur(operande) >= 2 et operande.commencer_par("[") et operande.finir_par("]"):
#|                 retourner soi.lire_memoire(soi._adresse_indirecte(operande))
#|             lever ErreurValeur("opérande inconnu : « " + operande + " »")
#|         lever ErreurType("opérande invalide : " + chaine(operande))
#|
#|     def _ecrire_operande(soi, operande, valeur):
#|         si type(operande) == type(""):
#|             si operande dans soi.registres:
#|                 soi.ecrire_registre(operande, valeur)
#|                 retourner
#|             si longueur(operande) >= 2 et operande.commencer_par("[") et operande.finir_par("]"):
#|                 soi.ecrire_memoire(soi._adresse_indirecte(operande), valeur)
#|                 retourner
#|             lever ErreurValeur("destination invalide : « " + operande + " »")
#|         lever ErreurValeur("destination invalide : " + chaine(operande))
#|
#|     def _adresse_cible(soi, operande):
#|         si type(operande) == type(1):
#|             si operande < 0:
#|                 lever ErreurValeur("adresse négative")
#|             retourner operande
#|         si type(operande) == type(""):
#|             si operande dans soi.registres:
#|                 valeur = soi.registres[operande]
#|                 si valeur < 0:
#|                     lever ErreurValeur("adresse négative")
#|                 retourner entier(valeur)
#|             si _est_entier_texte(operande):
#|                 valeur = entier(operande)
#|                 si valeur < 0:
#|                     lever ErreurValeur("adresse négative")
#|                 retourner valeur
#|             si longueur(operande) >= 2 et operande.commencer_par("[") et operande.finir_par("]"):
#|                 retourner entier(soi._lire_operande(operande))
#|             lever ErreurValeur("adresse invalide : « " + operande + " »")
#|         lever ErreurType("adresse invalide : " + chaine(operande))
#|
#|     def _attendre(soi, instruction, nombre, nom):
#|         si longueur(instruction) != nombre + 1:
#|             lever ErreurValeur("l'instruction « " + nom + " » attend " + chaine(nombre) + " opérande(s)")
#|
#|     def _poser_drapeaux(soi, valeur):
#|         soi.drapeaux["zero"] = valeur == 0
#|         soi.drapeaux["signe"] = valeur < 0
#|
#|     def lancer(soi, max_pas=10000):
#|         """Lance le programme jusqu'à l'instruction d'arrêt et renvoie le nombre de pas."""
#|         si type(max_pas) != type(1) ou max_pas <= 0:
#|             lever ErreurValeur("max_pas doit être un entier strictement positif")
#|         compteur = 0
#|         tantque non soi.arrete:
#|             si compteur >= max_pas:
#|                 lever ErreurValeur("limite de pas atteinte (" + chaine(max_pas) + ") sans instruction d'arrêt")
#|             courant = soi.registres["rip"]
#|             si non (courant dans soi.instructions):
#|                 lever ErreurValeur("pointeur d'instruction hors programme : " + chaine(courant))
#|             soi.registres["rip"] = courant + 1
#|             soi._appliquer(soi.instructions[courant])
#|             soi.pas += 1
#|             compteur += 1
#|         retourner compteur
#|
#|     def _appliquer(soi, instruction):
#|         si type(instruction) != type([]) et type(instruction) != type(()):
#|             lever ErreurType("instruction invalide")
#|         si longueur(instruction) == 0:
#|             lever ErreurValeur("instruction vide")
#|         operateur = chaine(instruction[0])
#|         si operateur dans _ALIAS_INSTRUCTIONS:
#|             operateur = _ALIAS_INSTRUCTIONS[operateur]
#|         si operateur == "arreter":
#|             soi._attendre(instruction, 0, operateur)
#|             soi.arrete = Vrai
#|         sinonsi operateur == "rien":
#|             soi._attendre(instruction, 0, operateur)
#|         sinonsi operateur == "copier":
#|             soi._attendre(instruction, 2, operateur)
#|             soi._ecrire_operande(instruction[1], soi._lire_operande(instruction[2]))
#|         sinonsi operateur == "ajouter" ou operateur == "soustraire" ou operateur == "multiplier" ou operateur == "diviser" ou operateur == "reste":
#|             soi._attendre(instruction, 2, operateur)
#|             gauche = soi._lire_operande(instruction[1])
#|             droite = soi._lire_operande(instruction[2])
#|             resultat = 0
#|             si operateur == "ajouter":
#|                 resultat = gauche + droite
#|             sinonsi operateur == "soustraire":
#|                 resultat = gauche - droite
#|             sinonsi operateur == "multiplier":
#|                 resultat = gauche * droite
#|             sinonsi operateur == "diviser":
#|                 si droite == 0:
#|                     lever ErreurValeur("division par zéro")
#|                 resultat = entier(gauche / droite)
#|             sinon:
#|                 si droite == 0:
#|                     lever ErreurValeur("reste par zéro")
#|                 resultat = gauche % droite
#|             soi._ecrire_operande(instruction[1], resultat)
#|             soi._poser_drapeaux(resultat)
#|         sinonsi operateur == "comparer":
#|             soi._attendre(instruction, 2, operateur)
#|             gauche = soi._lire_operande(instruction[1])
#|             droite = soi._lire_operande(instruction[2])
#|             soi.drapeaux["zero"] = gauche == droite
#|             soi.drapeaux["signe"] = gauche < droite
#|         sinonsi operateur == "sauter":
#|             soi._attendre(instruction, 1, operateur)
#|             soi.registres["rip"] = soi._adresse_cible(instruction[1])
#|         sinonsi operateur == "sauter_si_egal" ou operateur == "sauter_si_different" ou operateur == "sauter_si_plus_petit" ou operateur == "sauter_si_plus_grand" ou operateur == "sauter_si_plus_petit_ou_egal" ou operateur == "sauter_si_plus_grand_ou_egal":
#|             soi._attendre(instruction, 1, operateur)
#|             zero = soi.drapeaux["zero"]
#|             signe = soi.drapeaux["signe"]
#|             condition = Faux
#|             si operateur == "sauter_si_egal":
#|                 condition = zero
#|             sinonsi operateur == "sauter_si_different":
#|                 condition = non zero
#|             sinonsi operateur == "sauter_si_plus_petit":
#|                 condition = signe
#|             sinonsi operateur == "sauter_si_plus_grand":
#|                 condition = non signe et non zero
#|             sinonsi operateur == "sauter_si_plus_petit_ou_egal":
#|                 condition = signe ou zero
#|             sinon:
#|                 condition = non signe
#|             si condition:
#|                 soi.registres["rip"] = soi._adresse_cible(instruction[1])
#|         sinonsi operateur == "charger":
#|             soi._attendre(instruction, 2, operateur)
#|             adresse = soi._adresse_cible(instruction[2])
#|             soi._ecrire_operande(instruction[1], soi.lire_memoire(adresse))
#|         sinonsi operateur == "enregistrer":
#|             soi._attendre(instruction, 2, operateur)
#|             adresse = soi._adresse_cible(instruction[1])
#|             soi.ecrire_memoire(adresse, soi._lire_operande(instruction[2]))
#|         sinonsi operateur == "empiler":
#|             soi._attendre(instruction, 1, operateur)
#|             soi.empiler(soi._lire_operande(instruction[1]))
#|         sinonsi operateur == "depiler":
#|             soi._attendre(instruction, 1, operateur)
#|             soi._ecrire_operande(instruction[1], soi.depiler())
#|         sinonsi operateur == "appeler":
#|             soi._attendre(instruction, 1, operateur)
#|             cible = soi._adresse_cible(instruction[1])
#|             soi.empiler(soi.registres["rip"])
#|             soi.registres["rip"] = cible
#|         sinonsi operateur == "retourner":
#|             soi._attendre(instruction, 0, operateur)
#|             soi.registres["rip"] = entier(soi.depiler())
#|         sinon:
#|             lever ErreurValeur("instruction inconnue : « " + chaine(instruction[0]) + " »")
#@@FRYFRI:FIN_FICHIER@@
#@@FRYFRI:PAQUET:FIN@@
