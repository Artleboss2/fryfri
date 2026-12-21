#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Génère les fichiers autonomes paquets/<nom>/<nom>.fy.

Chaque fichier contient le script d'installation Frython et le code du paquet,
encodé en commentaires « #| ». Les sources se trouvent dans
paquets/<nom>/source/ et le fichier généré ne doit pas être modifié à la main.

Usage :
    python outils/generer_paquets.py
    python outils/generer_paquets.py geometrie
    python outils/generer_paquets.py --verifier
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

RACINE = Path(__file__).resolve().parent.parent
PAQUETS = RACINE / "paquets"
NOM_PAQUET = re.compile(r"^[a-z][a-z0-9_]*$")


def lister_paquets() -> list[Path]:
    """Renvoie les dossiers de paquets triés par nom."""
    if not PAQUETS.is_dir():
        return []
    return [
        p
        for p in sorted(PAQUETS.iterdir(), key=lambda p: p.name)
        if p.is_dir() and not p.name.startswith(".")
    ]


def lire_source(chemin: Path) -> str:
    """Lit un fichier source en UTF-8 et normalise ses fins de ligne."""
    texte = chemin.read_text(encoding="utf-8")
    if "\x00" in texte:
        raise ValueError(f"{chemin.relative_to(RACINE)} : contenu binaire interdit")
    return texte.replace("\r\n", "\n").replace("\r", "\n")


def encoder_lignes(texte: str) -> list[str]:
    """Encode chaque ligne du paquet en commentaire « #| »."""
    lignes = texte.split("\n")
    if lignes and lignes[-1] == "":
        lignes = lignes[:-1]
    encodees = ["#| " + ligne if ligne else "#|" for ligne in lignes]
    if not encodees:
        encodees.append("#|")
    return encodees


def script_installation(nom: str) -> str:
    """Renvoie le script d'installation Frython intégré au paquet."""
    return f'''#@@FRYFRI:INSTALLATION:DEBUT@@
importer fichiers, systeme

def installer_{nom}():
    arguments = systeme.arguments
    si longueur(arguments) < 2:
        lever ErreurFichier("chemin du paquet introuvable")
    globales = variables_globales()
    chemin = globales.obtenir("__file__", arguments[1])
    source = fichiers.lire_texte(chemin)
    lignes = source.diviser("\\n")
    dossier = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    dossier = fichiers.joindre(dossier, "paquets")
    dossier = fichiers.joindre(dossier, "{nom}")
    ancien = fichiers.joindre(fichiers.dossier_personnel(), ".frython")
    ancien = fichiers.joindre(ancien, "paquets")
    ancien = fichiers.joindre(ancien, "{nom}.fy")
    si fichiers.existe(ancien):
        fichiers.effacer(ancien)
    si fichiers.existe(dossier):
        fichiers.effacer(dossier)
    fichiers.creer_dossier(dossier)
    courant = Rien
    contenu = []
    pour ligne dans lignes:
        ligne = ligne.remplacer("\\r", "")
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
                fichiers.ecrire_texte(cible, "\\n".joindre(contenu) + "\\n")
                courant = Rien
                contenu = []
        sinonsi courant != Rien:
            si ligne.commencer_par("#| "):
                contenu.append(ligne[3:])
            sinonsi ligne == "#|":
                contenu.append("")
            sinon:
                contenu.append(ligne)

installer_{nom}()
afficher("Paquet « {nom} » installé.")
#@@FRYFRI:INSTALLATION:FIN@@'''


def generer_paquet(dossier: Path) -> str:
    """Construit le contenu complet du fichier paquets/<nom>/<nom>.fy."""
    nom = dossier.name
    if not NOM_PAQUET.match(nom):
        raise ValueError(
            f"paquets/{nom} : nom invalide (minuscules, chiffres et tirets bas uniquement)"
        )
    source = dossier / "source"
    if not (source / "__init__.fy").is_file():
        raise ValueError(f"paquets/{nom} : fichier source/__init__.fy manquant")

    fichiers: list[tuple[str, str]] = []
    for chemin in sorted(source.rglob("*"), key=lambda p: p.relative_to(source).as_posix()):
        if chemin.is_dir():
            continue
        rel = chemin.relative_to(source).as_posix()
        if not rel.endswith(".fy"):
            raise ValueError(f"paquets/{nom} : seul un fichier .fy est autorisé dans source/ ({rel})")
        if rel == "__init__.fy":
            cible = f"{nom}.fy"
        else:
            parties = rel.split("/")
            if any(p.startswith(".") for p in parties):
                raise ValueError(f"paquets/{nom} : chemin caché interdit ({rel})")
            if not all(re.match(r"^[A-Za-z0-9_.-]+$", p) and p not in (".", "..") for p in parties):
                raise ValueError(f"paquets/{nom} : chemin invalide ({rel})")
            cible = rel
        fichiers.append((cible, lire_source(chemin)))

    if not any(cible == f"{nom}.fy" for cible, _ in fichiers):
        raise ValueError(f"paquets/{nom} : fichier {nom}.fy introuvable")

    lignes: list[str] = [
        f"#@@FRYFRI:PAQUET {nom}@@",
        "# " + "=" * 74,
        f"# FRYFRI — paquet « {nom} »",
        "# Fichier généré automatiquement par outils/generer_paquets.py.",
        f"# Ne pas modifier à la main : modifiez les sources dans paquets/{nom}/source/.",
        "#",
        "# Ce fichier autonome contient :",
        f"#   • le script d'installation Frython, exécuté par « fryfri --installer {nom} » ;",
        "#   • le code du paquet, encodé en commentaires « #| ».",
        "# " + "=" * 74,
        "",
        script_installation(nom),
        "",
        "#@@FRYFRI:PAQUET:DEBUT@@",
    ]
    for cible, texte in fichiers:
        lignes.append(f"#@@FRYFRI:FICHIER {cible}@@")
        lignes.extend(encoder_lignes(texte))
        lignes.append("#@@FRYFRI:FIN_FICHIER@@")
    lignes.append("#@@FRYFRI:PAQUET:FIN@@")
    return "\n".join(lignes) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Génère les fichiers de paquets Frython autonomes."
    )
    parser.add_argument(
        "--verifier",
        action="store_true",
        help="vérifie que les fichiers générés sont à jour sans les modifier",
    )
    parser.add_argument("noms", nargs="*", help="noms de paquets (par défaut : tous)")
    args = parser.parse_args()

    dossiers = lister_paquets()
    if not dossiers:
        print("❌ Aucun paquet dans paquets/.", file=sys.stderr)
        return 1
    if args.noms:
        connus = {p.name: p for p in dossiers}
        inconnus = [n for n in args.noms if n not in connus]
        if inconnus:
            print("❌ Paquet(s) inconnu(s) : " + ", ".join(inconnus), file=sys.stderr)
            return 2
        dossiers = [connus[n] for n in args.noms]

    erreurs = 0
    modifies = 0
    for dossier in dossiers:
        try:
            contenu = generer_paquet(dossier)
        except (OSError, ValueError) as exc:
            print(f"❌ {exc}", file=sys.stderr)
            erreurs += 1
            continue
        cible = dossier / f"{dossier.name}.fy"
        actuel = cible.read_text(encoding="utf-8") if cible.is_file() else None
        if actuel == contenu:
            continue
        if args.verifier:
            print(
                f"❌ paquets/{dossier.name}/{dossier.name}.fy : absent ou obsolète "
                "(lancez python outils/generer_paquets.py)",
                file=sys.stderr,
            )
            erreurs += 1
        else:
            cible.write_text(contenu, encoding="utf-8", newline="\n")
            print(f"✅ paquets/{dossier.name}/{dossier.name}.fy généré")
            modifies += 1

    if erreurs:
        return 1
    if not args.verifier:
        print(f"{modifies} fichier(s) généré(s).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
