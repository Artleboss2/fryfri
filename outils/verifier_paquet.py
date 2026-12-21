#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Analyse statique des paquets Frython.

Les sources analysées sont paquets/<nom>/source/**/*.fy et
paquets/<nom>/demonstration.fy. Le fichier généré paquets/<nom>/<nom>.fy
contient aussi le script d'installation : il est produit par
outils/generer_paquets.py et n'est pas analysé comme du code de paquet.

Usage :
    python outils/verifier_paquet.py --tous
    python outils/verifier_paquet.py paquets/mon_paquet/source/__init__.fy
"""
from __future__ import annotations

import argparse
import os
import re
import sys
from pathlib import Path

RACINE = Path(__file__).resolve().parent.parent
PAQUETS = RACINE / "paquets"
REGLES_FICHIER = RACINE / "securite" / "regles.yml"


def charger_regles(chemin: Path) -> dict:
    """Lit le sous-ensemble YAML utilisé par securite/regles.yml."""
    regles: dict = {}
    courant = None
    for brute in chemin.read_text(encoding="utf-8").splitlines():
        if not brute.strip() or brute.lstrip().startswith("#"):
            continue
        if brute[:1] in (" ", "\t"):
            element = brute.strip()
            if element.startswith("- ") and courant is not None:
                valeur = element[2:].strip()
                if len(valeur) >= 2 and valeur[0] == valeur[-1] and valeur[0] in ("'", '"'):
                    valeur = valeur[1:-1]
                regles.setdefault(courant, []).append(valeur)
            continue
        if ":" not in brute:
            raise ValueError(f"ligne YAML invalide : {brute!r}")
        cle, _, valeur = brute.partition(":")
        cle = cle.strip()
        valeur = valeur.strip()
        if not valeur:
            courant = cle
            regles[cle] = []
        else:
            courant = None
            if len(valeur) >= 2 and valeur[0] == valeur[-1] and valeur[0] in ("'", '"'):
                valeur = valeur[1:-1]
            regles[cle] = int(valeur) if valeur.isdigit() else valeur
    return regles


def retirer_commentaires(source: str) -> str:
    """Retire les commentaires # hors chaînes, en conservant les numéros de ligne."""
    lignes = []
    for ligne in source.splitlines():
        resultat = []
        i = 0
        quote = None
        while i < len(ligne):
            c = ligne[i]
            if quote:
                resultat.append(c)
                if c == "\\" and i + 1 < len(ligne):
                    resultat.append(ligne[i + 1])
                    i += 2
                    continue
                if c == quote:
                    quote = None
            else:
                if c in ("'", '"'):
                    quote = c
                    resultat.append(c)
                elif c == "#":
                    break
                else:
                    resultat.append(c)
            i += 1
        lignes.append("".join(resultat))
    return "\n".join(lignes)


def compiler_motif(motif: str) -> re.Pattern:
    return re.compile(motif, re.IGNORECASE)


def est_paquet_genere(chemin: Path) -> bool:
    """Indique si le chemin est le fichier généré paquets/<nom>/<nom>.fy."""
    try:
        chemin = chemin.resolve()
        return (
            chemin.parent.parent == PAQUETS.resolve()
            and chemin.name == f"{chemin.parent.name}.fy"
        )
    except OSError:
        return False


def verifier_fichier(chemin: Path, regles: dict) -> list[str]:
    problemes: list[str] = []
    try:
        octets = chemin.read_bytes()
        source = octets.decode("utf-8")
    except UnicodeDecodeError:
        return [f"{chemin.relative_to(RACINE)}: fichier non UTF-8"]
    except OSError as exc:
        return [f"{chemin.relative_to(RACINE)}: lecture impossible ({exc})"]
    if "\x00" in source:
        return [f"{chemin.relative_to(RACINE)}: fichier binaire détecté"]
    if len(octets) > int(regles.get("taille_max_octets", 200000)):
        problemes.append(f"{chemin.relative_to(RACINE)}: fichier trop volumineux ({len(octets)} octets)")

    texte = retirer_commentaires(source)
    for numero, ligne in enumerate(source.splitlines(), 1):
        for index, c in enumerate(ligne):
            if ord(c) < 32 and c not in ("\n", "\r", "\t"):
                problemes.append(f"{chemin.relative_to(RACINE)}:{numero}:{index + 1}: caractère de contrôle interdit")
                break
        if len(ligne) > int(regles.get("longueur_ligne_max", 600)):
            problemes.append(f"{chemin.relative_to(RACINE)}:{numero}: ligne trop longue ({len(ligne)} caractères)")

    imports = set(regles.get("imports_interdits", []))
    for numero, ligne in enumerate(texte.splitlines(), 1):
        m = re.match(r"^\s*(?:importer|import|de|depuis|from)\s+([A-Za-z_À-ÿ][\wÀ-ÿ]*(?:\.[A-Za-z_À-ÿ][\wÀ-ÿ]*)*)", ligne)
        if m:
            module = m.group(1)
            if module in imports or module.split(".")[0] in imports:
                problemes.append(f"{chemin.relative_to(RACINE)}:{numero}: import interdit « {module} »")
        for module in imports:
            if re.search(r"(?<![\wÀ-ÿ])" + re.escape(module) + r"\s*\.", ligne):
                problemes.append(f"{chemin.relative_to(RACINE)}:{numero}: accès interdit au module « {module} »")

    for mot in regles.get("mots_interdits", []):
        motif = re.compile(r"(?<![\wÀ-ÿ])" + re.escape(mot) + r"(?![\wÀ-ÿ])", re.IGNORECASE)
        for numero, ligne in enumerate(texte.splitlines(), 1):
            if motif.search(ligne):
                problemes.append(f"{chemin.relative_to(RACINE)}:{numero}: mot interdit « {mot} »")

    for appel in regles.get("appels_interdits", []):
        motif = re.compile(r"(?<![\wÀ-ÿ])" + re.escape(appel) + r"\s*\(", re.IGNORECASE)
        for numero, ligne in enumerate(texte.splitlines(), 1):
            if motif.search(ligne):
                problemes.append(f"{chemin.relative_to(RACINE)}:{numero}: appel interdit « {appel}(...) »")

    for brut in regles.get("motifs_interdits", []):
        try:
            motif = compiler_motif(brut)
        except re.error as exc:
            problemes.append(f"règle invalide {brut!r}: {exc}")
            continue
        for numero, ligne in enumerate(source.splitlines(), 1):
            if motif.search(ligne):
                problemes.append(f"{chemin.relative_to(RACINE)}:{numero}: motif interdit ({brut})")
    return problemes


def lister_fichiers_paquet(dossier: Path) -> list[Path]:
    fichiers = []
    for racine, dossiers, noms in os.walk(dossier, followlinks=False):
        dossiers[:] = [d for d in dossiers if d != "__pycache__" and not d.startswith(".")]
        for nom in noms:
            fichiers.append(Path(racine) / nom)
    return sorted(fichiers)


def fichiers_a_analyser(paquet: Path, fichiers: list[Path]) -> list[Path]:
    """Sélectionne les sources de paquet : source/**/*.fy et demonstration.fy."""
    a_analyser = []
    for fichier in fichiers:
        if est_paquet_genere(fichier):
            continue
        if fichier.suffix.lower() != ".fy":
            continue
        if fichier.name == "demonstration.fy" and fichier.parent == paquet:
            a_analyser.append(fichier)
        elif paquet.joinpath("source") in fichier.parents:
            a_analyser.append(fichier)
    return a_analyser


def verifier_tout(regles: dict) -> tuple[int, list[str]]:
    problemes: list[str] = []
    if not PAQUETS.is_dir():
        return 0, ["dossier paquets/ introuvable"]
    extensions = set(regles.get("extensions_autorisees", []))
    paquets = [p for p in sorted(PAQUETS.iterdir()) if p.is_dir() and not p.name.startswith(".")]
    total_fichiers = 0
    for paquet in paquets:
        for requis in regles.get("fichiers_obligatoires", []):
            if not (paquet / requis).is_file():
                problemes.append(f"{paquet.name}: fichier obligatoire manquant « {requis} »")
        fichiers = lister_fichiers_paquet(paquet)
        if len(fichiers) > int(regles.get("fichiers_max_par_paquet", 200)):
            problemes.append(f"{paquet.name}: trop de fichiers ({len(fichiers)})")
        a_analyser = set(fichiers_a_analyser(paquet, fichiers))
        for fichier in fichiers:
            total_fichiers += 1
            rel = fichier.relative_to(RACINE)
            if fichier.is_symlink():
                problemes.append(f"{rel}: lien symbolique interdit")
                continue
            if any(partie.startswith(".") for partie in fichier.relative_to(paquet).parts):
                problemes.append(f"{rel}: fichier caché interdit")
                continue
            if fichier.suffix.lower() not in extensions:
                problemes.append(f"{rel}: extension interdite « {fichier.suffix or '(aucune)'} »")
                continue
            if fichier in a_analyser:
                problemes.extend(verifier_fichier(fichier, regles))
    return total_fichiers, problemes


def main() -> int:
    parser = argparse.ArgumentParser(description="Vérifie les paquets Frython.")
    parser.add_argument("--tous", action="store_true", help="analyser tous les paquets")
    parser.add_argument("fichiers", nargs="*", help="fichiers .fy précis à analyser")
    args = parser.parse_args()

    try:
        regles = charger_regles(REGLES_FICHIER)
    except (OSError, ValueError) as exc:
        print(f"Erreur : règles illisibles : {exc}", file=sys.stderr)
        return 2

    if args.tous or not args.fichiers:
        total, problemes = verifier_tout(regles)
        if problemes:
            print(f"❌ {len(problemes)} problème(s) détecté(s) :", file=sys.stderr)
            for p in problemes:
                print(" -", p, file=sys.stderr)
            return 1
        print(f"✅ Analyse statique OK : {total} fichier(s) vérifié(s), aucun comportement dangereux détecté.")
        return 0

    problemes = []
    analyses = 0
    for nom in args.fichiers:
        chemin = Path(nom)
        if not chemin.is_absolute():
            chemin = RACINE / chemin
        if not chemin.is_file():
            problemes.append(f"{nom}: fichier introuvable")
        elif est_paquet_genere(chemin):
            # Fichier généré : son contenu vient uniquement des sources analysées.
            continue
        else:
            analyses += 1
            problemes.extend(verifier_fichier(chemin, regles))
    if problemes:
        print(f"❌ {len(problemes)} problème(s) détecté(s) :", file=sys.stderr)
        for p in problemes:
            print(" -", p, file=sys.stderr)
        return 1
    print(f"✅ Analyse statique OK : {analyses} fichier(s) vérifié(s).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
