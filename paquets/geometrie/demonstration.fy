importer geometrie

affirmer(geometrie.aire_rectangle(3, 4) == 12)
affirmer(absolu(geometrie.aire_cercle(2) - 12.566370614) < 0.0001)
affirmer(geometrie.volume_cube(3) == 27)
affirmer(geometrie.est_angle_droit(90))
afficher("geometrie :", geometrie.aire_rectangle(3, 4), geometrie.volume_sphere(2))
