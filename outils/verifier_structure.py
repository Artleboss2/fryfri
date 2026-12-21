#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Vérifie la structure des paquets et les fichiers modifiés par une pull request.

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
            problemes.append(f"paquets/{paquet.name}: nom invalide (minuscules, chiffres et _ uniquement)")
        for requis in obligatoires:
            if not (paquet / requis).is_file():
                problemes.append(f"paquets/{paquet.name}: fichier obligatoire manquant « {requis} »")
        fichiers = []
        for racine, dossiers, noms in os.walk(paquet, followlinks=False):
            dossiers[:] = [d for d in dossiers if not d.startswith(".") and d != "__pycache__"]
            for nom in noms:
                fichiers.append(Path(racine) / nom)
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
            if fichier.stat().st_size == 0:
                problemes.append(f"{rel}: fichier vide")
                continue
            if fichier.stat().st_size > taille_max:
                problemes.append(f"{rel}: fichier trop volumineux ({fichier.stat().st_size} octets)")
                continue
            try:
                fichier.read_bytes().decode("utf-8")
            except UnicodeDecodeError:
                problemes.append(f"{rel}: fichier non UTF-8")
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
