importer planificateur

a = planificateur.analyser("*/15 9-17 * * 1-5")
affirmer(longueur(a["minutes"]) == 4)
affirmer(a["heures"] == [9, 10, 11, 12, 13, 14, 15, 16, 17])
affirmer(planificateur.analyser("0 9 * * 7")["semaines"] == [0])

affirmer(planificateur.correspond("30 8 * * 1-5", "2026-12-28 08:30"))
affirmer(non planificateur.correspond("30 8 * * 1-5", "2026-12-27 08:30"))
affirmer(planificateur.prochaine("30 8 * * 1-5", "2026-12-25 09:00") == "2026-12-28 08:30")
affirmer(planificateur.prochaines("@horaire", "2026-12-25 09:15", 3) == ["2026-12-25 10:00", "2026-12-25 11:00", "2026-12-25 12:00"])
affirmer(planificateur.prochaine("@mensuel", "2026-12-25 09:00") == "2027-01-01 00:00")
affirmer(planificateur.prochaine("@annuel", "2026-12-25 09:00") == "2027-01-01 00:00")
affirmer(planificateur.prochaine("*/15 * * * *", "2026-12-25 09:07") == "2026-12-25 09:15")
affirmer(planificateur.prochaine("0 0 29 2 *", "2026-03-01 00:00") == "2028-02-29 00:00")
affirmer(planificateur.decrire("30 8 * * 1-5") == "du lundi au vendredi à 08:30")
affirmer(planificateur.decrire("0 9 * * 1,3,5") == "les lundis, mercredis et vendredis à 09:00")
affirmer(planificateur.decrire("@quotidien") == "tous les jours à 00:00")
afficher("planificateur :", planificateur.decrire("*/15 9-17 * * 1-5"))
