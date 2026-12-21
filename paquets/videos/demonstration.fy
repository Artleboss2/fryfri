importer videos

"""Démonstration du paquet videos."""

adresses = [
    "youtube.com/watch?v=dQw4w9WgXcQ",
    "www.youtube.com/watch?v=dQw4w9WgXcQ&t=42",
    "youtu.be/dQw4w9WgXcQ",
    "youtube.com/shorts/abcDEF12345?feature=share",
    "youtube.com/embed/dQw4w9WgXcQ",
    "youtube.com/live/dQw4w9WgXcQ",
    "dQw4w9WgXcQ",
    "exemple.com/video"
]

pour adresse dans adresses:
    infos = videos.analyser_adresse(adresse)
    afficher(adresse, "->", infos["identifiant"], "|", infos["plateforme"], "|", infos["type"])

afficher("Adresse watch :", videos.adresse_watch("dQw4w9WgXcQ"))
afficher("Adresse courte :", videos.adresse_courte("dQw4w9WgXcQ"))
afficher("Adresse intégrée :", videos.adresse_integree("dQw4w9WgXcQ"))

manifeste = """#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=2500000,RESOLUTION=1280x720,CODECS="avc1.64001f,mp4a.40.2",FRAME-RATE=30
video_720p.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=5000000,RESOLUTION=1920x1080,CODECS="avc1.640028,mp4a.40.2",FRAME-RATE=60
video_1080p.m3u8
#EXTINF:6.0,Introduction
segment_1.ts
#EXTINF:6.5,Suite
segment_2.ts
"""

entrees = videos.analyser_manifeste_m3u8(manifeste)
formats = videos.formats_manifeste(entrees)
afficher("Segments :", videos.nombre_segments(entrees))
afficher("Durée totale :", videos.formater_duree(videos.duree_totale(entrees)))
afficher("Variantes :", longueur(formats))
pour format dans formats:
    afficher(" ", format["resolution"], "| débit", format["debit"], "| images/s", format["images_par_seconde"], "|", format["source"])

meilleur = videos.choisir_format(formats)
afficher("Meilleur format :", meilleur["resolution"], "|", meilleur["codecs"])
limite = videos.choisir_format(formats, 720)
afficher("Limité à 720p :", limite["resolution"], "|", limite["source"])
afficher("Résumé :", videos.resume_manifeste(entrees)["segments"], "segments,", videos.resume_manifeste(entrees)["variantes"], "variantes")

afficher("Durée 3725 s :", videos.formater_duree(3725))
afficher("Taille 512 o :", videos.formater_taille(512))
afficher("Taille 1,5 Mo :", videos.formater_taille(1572864))
afficher("Taille 2,5 Go :", videos.formater_taille(2684354560))
afficher("Nom de fichier :", videos.nom_fichier_sur("Mon film : partie 1/2 ?", "mp4"))
afficher("Nom vide :", videos.nom_fichier_sur("   ", "webm"))
afficher("Nom déjà étendu :", videos.nom_fichier_sur("Vacances.mp4", "mp4"))
