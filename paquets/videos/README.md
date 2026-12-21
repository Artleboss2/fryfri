# videos

Outils d'analyse de vidéos et de manifestes **M3U8** en **Frython pur**, inspirés de `yt-dlp`.
Aucun téléchargement, aucun appel réseau, aucun module externe : le paquet analyse des adresses et du texte, choisit une qualité et prépare les noms de fichiers.

## Fonctions

| Fonction | Rôle |
|---|---|
| `identifiant(url)` | Extrait l'identifiant à 11 caractères d'une adresse YouTube, ou `Rien`. |
| `analyser_adresse(url)` | Détaille une adresse : identifiant, plateforme, type, adresses courte, watch et intégrée. |
| `adresse_courte(code)`, `adresse_watch(code)`, `adresse_integree(code)` | Construit les adresses sans schéma. |
| `analyser_manifeste_m3u8(texte)` | Analyse un manifeste HLS : variantes de qualité et segments. |
| `analyser_attributs(texte)` | Analyse une liste `CLE=VALEUR,CLE2=VALEUR2`. |
| `formats_manifeste(entrees)` | Variantes triées de la meilleure à la moins bonne. |
| `choisir_format(formats, hauteur_max=Rien)` | Meilleure variante, avec plafond de résolution facultatif. |
| `duree_totale(entrees)`, `nombre_segments(entrees)` | Durée cumulée et nombre de segments. |
| `resume_manifeste(entrees)` | Résumé complet d'un manifeste. |
| `formater_duree(secondes)` | `1 h 02 min 03 s`, `2 min 05 s`, `12 s`. |
| `formater_taille(octets)` | `512 o`, `1,5 Mo`, `2,3 Go`. |
| `nom_fichier_sur(titre, extension="mp4")` | Nom de fichier propre et sûr. |

## Formats d'adresses reconnus

- `youtube.com/watch?v=ID`, `www.youtube.com/watch?v=ID&t=30`
- `youtu.be/ID`
- `youtube.com/shorts/ID`, `youtube.com/embed/ID`, `youtube.com/live/ID`
- `youtube-nocookie.com/embed/ID`
- Un identifiant seul de 11 caractères

## Exemple

```frython
importer videos

infos = videos.analyser_adresse("youtube.com/watch?v=dQw4w9WgXcQ")
afficher(infos["identifiant"], infos["type"])
afficher(videos.nom_fichier_sur("Mon film : partie 1/2 ?", "mp4"))
afficher(videos.formater_taille(1572864))
```
