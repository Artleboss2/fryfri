importer dates

affirmer(dates.est_bissextile(2024))
affirmer(dates.formater_date(2026, 12, 21) == "21 décembre 2026")
affirmer(dates.ajouter_jours(2026, 12, 31, 1) == (2027, 1, 1))
affirmer(dates.difference_jours((2026, 1, 1), (2026, 12, 21)) == 354)
afficher("dates :", dates.nom_jour(2026, 12, 21))
