# analyse_reseau

Lecture et préparation de scans réseau en **Frython pur**, inspiré de `python-nmap`.
Le paquet n'ouvre aucune connexion : il valide les cibles, construit la commande `nmap`
et analyse les sorties XML ou grepable.

## Fonctions

| Fonction | Rôle |
|---|---|
| `est_adresse_ip(texte)` / `est_cidr(texte)` | Validation d'adresse IPv4 et de réseau CIDR. |
| `analyser_port(texte)` | Port ou plage `debut-fin` → `{"debut", "fin"}`. |
| `developper_ports(texte)` | Développe `"22,80,8000-8002"` en liste triée unique. |
| `construire_commande(cibles, ports, syn, options)` | Liste d'arguments `nmap` (`-sS` ou `-sT`, `-p...`, options contrôlées). |
| `analyser_xml(texte)` | Analyse une sortie XML `nmap` → liste d'hôtes. |
| `analyser_grepable(texte)` | Analyse une sortie grepable `-oG` → liste d'hôtes. |
| `ports_ouverts(hote)` | Ports à l'état ouvert d'un hôte. |
| `resume_analyse(hotes)` | `{"hotes", "en_ligne", "ports_ouverts", "services"}`. |
| `formater_rapport(hotes)` | Rapport texte lisible. |

Chaque hôte est un dictionnaire `{"adresse", "nom", "etat", "ports"}` ; chaque port est
`{"port", "protocole", "etat", "service", "produit", "version"}`.

## Exemple

```frython
importer analyse_reseau

afficher(analyse_reseau.construire_commande(["192.168.1.0/24"], "22,80,443"))
hotes = analyse_reseau.analyser_xml(texte_xml)
afficher(analyse_reseau.resume_analyse(hotes))
afficher(analyse_reseau.formater_rapport(hotes))
```

## Licence

MIT.
