# jetons

Jetons JWT signés en HS256 et vérifiés sans dépendance, inspiré de `PyJWT` et `jose`.

Le paquet embarque son propre SHA-256, HMAC-SHA256, base64url, UTF-8 et analyseur JSON. Seul `HS256` est accepté : les jetons `none` ou avec un autre algorithme sont refusés avant toute lecture de la charge.

## Installation

```bash
fryfri --installer jetons
```

Puis, dans un programme Frython :

```python
importer jetons
```

## API

- `signer(charge, cle, options=Rien)` : signe un dictionnaire en JWT HS256 ; `options` fusionne des revendications supplémentaires (par exemple `{"exp": 2000000000}`).
- `verifier(jeton, cle, options=Rien)` : vérifie la signature et renvoie la charge ; options : `maintenant`, `tolérance`, `verifier_expiration`, `verifier_nbf`, `iss`, `aud`, `exiger`.
- `est_valide(jeton, cle, options=Rien)` : booléen, sans exception.
- Vérifications : structure en 3 segments, en-tête `alg=HS256`, signature à comparaison constante, `exp` (expiré si `maintenant >= exp + tolérance`), `nbf` (pas encore valide si `maintenant + tolérance < nbf`), `iss` et `aud` attendus, revendications obligatoires avec `exiger`.

## Démonstration

Après l'installation, copiez [`demonstration.fy`](demonstration.fy) dans un dossier de travail (hors du dossier du paquet), puis lancez :

```bash
frython demonstration.fy
```

## Licence

MIT.
