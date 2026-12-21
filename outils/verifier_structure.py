#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Vérifie la structure des paquets et les fichiers modifiés par une pull request.

Structure attendue d'un paquet :
    paquets/<nom>/
      <nom>.fy            fichier généré (script d'installation + paquet)
      README.md
      demonstration.fy
      source/
        __init__.fy
        ...               sous-modules .fy éventuels

Usage :
    python outils/verifier_structure.py
    python outils/verifier_structure.py --depuis origin/main
"""
from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from verifier_paquet import RACINE, PAQUETS, REGLES_FICHIER, charger_regles

NOM_PAQUET = re.compile(r"^[a-z][a-z0-9_]*$")
RACINES_AUTORISEES = {
    "README.md",
    "CONTRIBUTING.md",
    "SECURITY.md",
    "CODE_OF_CONDUCT.md",
    "LICENSE",
}


def fichiers_modifies(depuis: str) -> list[str]:
    try:
        sortie = subprocess.check_output(
            ["git", "diff", "--name-only", f"{depuis}...HEAD"],
            cwd=RACINE, text=True, stderr=subprocess.STDOUT,
        )
    except subprocess.CalledProcessError as exc:
        raise RuntimeError(f"git diff impossible depuis {depuis!r} : {exc.output.strip()}") from exc
    return [ligne.strip() for ligne in sortie.splitlines() if ligne.strip()]


def chemin_autorise(chemin: str) -> bool:
    if chemin.startswith("paquets/"):
        return ".." not in Path(chemin).parts
    return chemin in RACINES_AUTORISEES


def est_fichier_genere(chemin: str) -> bool:
    """Indique si le chemin est paquets/<nom>/<nom>.fy."""
    parties = Path(chemin).parts
    return (
        len(parties) == 3
        and parties[0] == "paquets"
        and parties[2] == f"{parties[1]}.fy"
    )


def verifier_fichier_genere(chemin: str) -> list[str]:
    """Refuse un fichier <nom>.fy modifié à la main dans une pull request."""
    cible = RACINE / chemin
    if not cible.is_file():
        return []
    from generer_paquets import generer_paquet

    try:
        attendu = generer_paquet(cible.parent)
    except (OSError, ValueError) as exc:
        return [f"{chemin}: fichier généré invalide ({exc})"]
    if cible.read_text(encoding="utf-8") != attendu:
        return [
            f"{chemin}: fichier généré modifié à la main "
            f"(modifiez paquets/{cible.parent.name}/source/ ; le workflow le régénère sur main)"
        ]
    return []


def verifier_structure(regles: dict) -> list[str]:
    problemes: list[str] = []
    if not PAQUETS.is_dir():
        return ["dossier paquets/ introuvable"]
    extensions = set(regles.get("extensions_autorisees", []))
    obligatoires = list(regles.get("fichiers_obligatoires", []))
    taille_max = int(regles.get("taille_max_octets", 200000))
    max_fichiers = int(regles.get("fichiers_max_par_paquet", 200))
    paquets = [p for p in sorted(PAQUETS.iterdir()) if not p.name.startswith(".")]
    if not paquets:
        return ["aucun paquet dans paquets/"]

    for paquet in paquets:
        if paquet.is_symlink():
            problemes.append(f"paquets/{paquet.name}: lien symbolique interdit")
            continue
        if not paquet.is_dir():
            problemes.append(f"paquets/{paquet.name}: seul un dossier de paquet est autorisé")
            continue
        if not NOM_PAQUET.match(paquet.name):
            problemes.append(
                f"paquets/{paquet.name}: nom invalide (minuscules, chiffres et _ uniquement)"
            )
        for requis in obligatoires:
            if not (paquet / requis).is_file():
                problemes.append(f"paquets/{paquet.name}: fichier obligatoire manquant « {requis} »")

        # Seuls ces éléments sont autorisés à la racine du paquet.
        autorises_racine = {"README.md", "demonstration.fy", f"{paquet.name}.fy", "source"}
        for entree in sorted(paquet.iterdir()):
            if entree.name.startswith("."):
                problemes.append(f"{entree.relative_to(RACINE).as_posix()}: fichier caché interdit")
            elif entree.name not in autorises_racine:
                problemes.append(
                    f"{entree.relative_to(RACINE).as_posix()}: élément non autorisé à la racine du paquet"
                )

        fichiers: list[Path] = []
        if (paquet / "source").is_symlink():
            problemes.append(f"paquets/{paquet.name}/source: lien symbolique interdit")
            continue
        if (paquet / "source").is_dir():
            for racine, dossiers, noms in os.walk(paquet / "source", followlinks=False):
                for dossier in list(dossiers):
                    complet = Path(racine) / dossier
                    if dossier.startswith("."):
                        problemes.append(
                            f"{complet.relative_to(RACINE).as_posix()}: dossier caché interdit"
                        )
                    if complet.is_symlink():
                        problemes.append(
                            f"{complet.relative_to(RACINE).as_posix()}: lien symbolique interdit"
                        )
                dossiers[:] = [d for d in dossiers if not d.startswith(".")]
                for nom in noms:
                    fichiers.append(Path(racine) / nom)
        for racine_fixe in ("README.md", "demonstration.fy", f"{paquet.name}.fy"):
            chemin = paquet / racine_fixe
            if chemin.is_file() and not chemin.is_symlink():
                fichiers.append(chemin)

        if len(fichiers) > max_fichiers:
            problemes.append(f"paquets/{paquet.name}: trop de fichiers ({len(fichiers)} > {max_fichiers})")
        for fichier in sorted(fichiers):
            rel = fichier.relative_to(RACINE).as_posix()
            if fichier.is_symlink():
                problemes.append(f"{rel}: lien symbolique interdit")
                continue
            if any(partie.startswith(".") for partie in fichier.relative_to(paquet).parts):
                problemes.append(f"{rel}: fichier caché interdit")
                continue
            if fichier.suffix.lower() not in extensions:
                problemes.append(f"{rel}: extension interdite « {fichier.suffix or '(aucune)'} »")
                continue
            if paquet.joinpath("source") in fichier.parents and fichier.suffix.lower() != ".fy":
                problemes.append(f"{rel}: seul un fichier .fy est autorisé dans source/")
                continue
            try:
                taille = fichier.stat().st_size
                if taille == 0:
                    problemes.append(f"{rel}: fichier vide")
                    continue
                if taille > taille_max:
                    problemes.append(f"{rel}: fichier trop volumineux ({taille} octets)")
                    continue
                fichier.read_bytes().decode("utf-8")
            except UnicodeDecodeError:
                problemes.append(f"{rel}: fichier non UTF-8")
            except OSError as exc:
                problemes.append(f"{rel}: lecture impossible ({exc})")
    return problemes


def main() -> int:
    parser = argparse.ArgumentParser(description="Valide la structure des paquets Frython.")
    parser.add_argument("--depuis", help="référence Git de base pour limiter les fichiers modifiés (pull request)")
    args = parser.parse_args()

    try:
        regles = charger_regles(REGLES_FICHIER)
    except (OSError, ValueError) as exc:
        print(f"Erreur : règles illisibles : {exc}", file=sys.stderr)
        return 2

    problemes: list[str] = []
    if args.depuis:
        try:
            modifies = fichiers_modifies(args.depuis)
        except RuntimeError as exc:
            print(f"Erreur : {exc}", file=sys.stderr)
            return 2
        for chemin in modifies:
            if not chemin_autorise(chemin):
                problemes.append(f"{chemin}: modification interdite en pull request (seul paquets/ est accepté)")
            elif est_fichier_genere(chemin):
                problemes.extend(verifier_fichier_genere(chemin))
    problemes.extend(verifier_structure(regles))
    if problemes:
        print(f"❌ {len(problemes)} problème(s) de structure :", file=sys.stderr)
        for p in problemes:
            print(" -", p, file=sys.stderr)
        return 1
    print("✅ Structure des paquets valide.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
