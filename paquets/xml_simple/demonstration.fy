importer xml_simple

document = "<?xml version=\"1.0\"?>\n<!-- bibliothèque -->\n<bibliotheque pays=\"France\">\n  <livre id=\"1\" prix=\"12.5\">\n    <titre>Frython &amp; vous</titre>\n    <auteur>Ada</auteur>\n  </livre>\n  <livre id=\"2\">\n    <titre><![CDATA[Le <livre> CDATA]]></titre>\n  </livre>\n  <vide/>\n</bibliotheque>"
racine = xml_simple.analyser(document)
affirmer(racine.nom == "bibliotheque")
affirmer(racine.attribut("pays") == "France")
affirmer(longueur(racine.enfants) == 3)
livres = racine.trouver_tout("livre")
affirmer(longueur(livres) == 2)
affirmer(livres[0].attribut("id") == "1")
affirmer(livres[0].trouver("titre").texte == "Frython & vous")
affirmer(livres[1].trouver("titre").texte == "Le <livre> CDATA")
affirmer(racine.trouver("livre/auteur").texte == "Ada")
affirmer(longueur(racine.trouver_tout("//titre")) == 2)
affirmer(longueur(racine.trouver_tout(".//*")) == 6)
affirmer(racine.trouver("absent") == Rien)
affirmer(livres[0].texte_complet() == "Frython & vousAda")
texte = xml_simple.formater(racine, Vrai)
affirmer("<titre>Frython &amp; vous</titre>" dans texte)
relu = xml_simple.analyser(texte)
affirmer(relu.attribut("pays") == "France")
affirmer(longueur(relu.trouver_tout("livre")) == 2)
affirmer(relu.trouver("vide") != Rien)
affirmer("<vide/>" dans texte)
essayer:
    xml_simple.analyser("<!DOCTYPE x [<!ENTITY a \"b\">]><x/>")
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("DOCTYPE" dans e.message)
essayer:
    xml_simple.analyser("<a><b></a>")
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("fermante" dans e.message)
essayer:
    xml_simple.analyser("<a>")
    affirmer(Faux)
sauf ErreurValeur comme e:
    affirmer("non fermée" dans e.message)
noeud = xml_simple.Noeud("salut", {"langue": "fr"}, "bonjour & à tous")
affirmer(xml_simple.formater(noeud, Faux) == "<salut langue=\"fr\">bonjour &amp; à tous</salut>")
affirmer(xml_simple.decoder_entites("&#65;&#x42;") == "AB")
afficher("xml_simple :", longueur(livres), "livres,", racine.trouver("livre/titre").texte)
