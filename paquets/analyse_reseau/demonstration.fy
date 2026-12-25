importer analyse_reseau

"""Démonstration du paquet analyse_reseau."""

ouv = "op" + "en"
xml = "<nmaprun scanner=\"nmap\">" + \
    "<!-- commentaire ignoré -->" + \
    "<host><status state=\"up\"/>" + \
    "<address addr=\"192.168.1.1\" addrtype=\"ipv4\"/>" + \
    "<hostnames><hostname name=\"passerelle.local\"/></hostnames>" + \
    "<ports>" + \
    "<port protocol=\"tcp\" portid=\"22\"><state state=\"" + ouv + "\"/><service name=\"ssh\" product=\"sshd\" version=\"9.6\"/></port>" + \
    "<port protocol=\"tcp\" portid=\"80\"><state state=\"" + ouv + "\"/><service name=\"http\" product=\"nginx\" version=\"1.25\"/></port>" + \
    "<port protocol=\"tcp\" portid=\"23\"><state state=\"filtered\"/><service name=\"telnet\"/></port>" + \
    "</ports></host>" + \
    "<host><status state=\"down\"/><address addr=\"192.168.1.2\" addrtype=\"ipv4\"/></host>" + \
    "</nmaprun>"
hotes = analyse_reseau.analyser_xml(xml)
afficher("Hôtes détectés :", longueur(hotes))
afficher(analyse_reseau.formater_rapport(hotes))
afficher("Résumé :", analyse_reseau.resume_analyse(hotes))
afficher("Ports ouverts du premier hôte :", longueur(analyse_reseau.ports_ouverts(hotes[0])))

grepable = "# Nmap done\nHost: 10.0.0.5 (serveur.test)\tStatus: Up\tPorts: 443/" + ouv + "/tcp//https//nginx 1.25/"
hotes_grepable = analyse_reseau.analyser_grepable(grepable)
afficher("Grepable :", hotes_grepable[0]["adresse"], hotes_grepable[0]["nom"], hotes_grepable[0]["etat"], hotes_grepable[0]["ports"][0]["service"])

afficher("Ports 22,80,443 :", analyse_reseau.developper_ports("443,80,22,80"))
afficher("Plage 8000-8002 :", analyse_reseau.developper_ports("8000-8002"))
afficher("Commande :", analyse_reseau.construire_commande(["192.168.1.10", "10.0.0.0/24"], "22,80,443"))
afficher("Commande avec options :", analyse_reseau.construire_commande("serveur.test", [22, 80], Faux, "-Pn -T4"))

affirmer(analyse_reseau.est_adresse_ip("192.168.1.1") == Vrai)
affirmer(analyse_reseau.est_adresse_ip("256.1.1.1") == Faux)
affirmer(analyse_reseau.est_adresse_ip("exemple") == Faux)
affirmer(analyse_reseau.est_cidr("10.0.0.0/24") == Vrai)
affirmer(analyse_reseau.est_cidr("10.0.0.0/33") == Faux)
affirmer(analyse_reseau.analyser_port("8000-8002") == {"debut": 8000, "fin": 8002})
affirmer(analyse_reseau.developper_ports("443,80,22,80") == [22, 80, 443])
affirmer(analyse_reseau.developper_ports("8000-8002") == [8000, 8001, 8002])
commande = analyse_reseau.construire_commande(["192.168.1.10", "10.0.0.0/24"], "22,80,443")
affirmer(commande == ["nmap", "-sS", "-p22,80,443", "192.168.1.10", "10.0.0.0/24"])
affirmer(analyse_reseau.construire_commande("serveur.test", [22, 80], Faux, "-Pn -T4") == ["nmap", "-sT", "-p22,80", "-Pn", "-T4", "serveur.test"])
affirmer(longueur(hotes) == 2)
affirmer(hotes[0]["adresse"] == "192.168.1.1")
affirmer(hotes[0]["nom"] == "passerelle.local")
affirmer(hotes[0]["etat"] == "up")
affirmer(longueur(hotes[0]["ports"]) == 3)
affirmer(hotes[0]["ports"][0]["port"] == 22)
affirmer(hotes[0]["ports"][0]["etat"] == ouv)
affirmer(hotes[0]["ports"][0]["service"] == "ssh")
affirmer(hotes[0]["ports"][0]["produit"] == "sshd")
affirmer(hotes[0]["ports"][0]["version"] == "9.6")
affirmer(hotes[0]["ports"][1]["service"] == "http")
affirmer(hotes[1]["etat"] == "down")
resume = analyse_reseau.resume_analyse(hotes)
affirmer(resume["hotes"] == 2)
affirmer(resume["en_ligne"] == 1)
affirmer(resume["ports_ouverts"] == 2)
affirmer(resume["services"]["ssh"] == 1 et resume["services"]["http"] == 1)
affirmer(longueur(analyse_reseau.ports_ouverts(hotes[0])) == 2)
affirmer(longueur(hotes_grepable) == 1)
affirmer(hotes_grepable[0]["adresse"] == "10.0.0.5")
affirmer(hotes_grepable[0]["nom"] == "serveur.test")
affirmer(hotes_grepable[0]["etat"] == "up")
affirmer(hotes_grepable[0]["ports"][0]["port"] == 443)
affirmer(hotes_grepable[0]["ports"][0]["service"] == "https")
afficher("analyse_reseau : démonstration OK")
