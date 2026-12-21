importer markdown_simple

affirmer(markdown_simple.convertir("# Titre") == "<h1>Titre</h1>")
affirmer(markdown_simple.convertir("<script>") == "<p>&lt;script&gt;</p>")
affirmer(markdown_simple.compter_mots("un deux trois") == 3)
afficher("markdown_simple :", markdown_simple.convertir("Un **gras** et *italique*"))
