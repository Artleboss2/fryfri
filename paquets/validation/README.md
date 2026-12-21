# validation

Validation d'e-mails, nombres, identifiants, codes postaux, téléphones, URL et mots de passe.

## Installation

```bash
fryfri --installer validation
```

Puis, dans un programme Frython :

```python
importer validation
```

## API

Sous-module : `regles`.

- `est_email`, `est_entier`, `est_decimal`, `est_identifiant`, `est_code_postal_canadien`, `est_telephone`, `est_url_http`
- `extraire_chiffres`, `nettoyer_entier`, `evaluer_mot_de_passe`, `mot_de_passe_solide`

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
