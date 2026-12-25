# processeur

Émulateur de processeur à registres en **Frython pur**, inspiré d'Unicorn.
La classe `Processeur` simule huit registres (`rax`, `rbx`, `rcx`, `rdx`, `rsi`, `rdi`, `rsp`, `rip`),
une mémoire indexée par adresse entière, une pile et deux drapeaux (`zero`, `signe`).

## Méthodes

| Méthode | Rôle |
|---|---|
| `charger(programme, adresse=0)` | Charge une liste d'instructions et remet la machine à zéro. |
| `lancer(max_pas=10000)` | Lance le programme jusqu'à `arreter` ; renvoie le nombre de pas. |
| `lire_registre(nom)` / `ecrire_registre(nom, valeur)` | Accès aux registres. |
| `lire_memoire(adresse)` / `ecrire_memoire(adresse, valeur)` | Accès à la mémoire (0 par défaut). |
| `empiler(valeur)` / `depiler()` | Pile (le pointeur `rsp` commence à 1024). |
| `lire_drapeau(nom)` | Drapeau `zero` ou `signe`. |
| `etat()` | Instantané registres, drapeaux, pas, arrêt. |
| `reinitialiser()` | Efface registres, mémoire, drapeaux et programme. |

## Instructions

Noms français, alias anglais acceptés : `copier`/`mov`, `ajouter`/`add`, `soustraire`/`sub`,
`multiplier`/`mul`, `diviser`/`div`, `reste`/`mod`, `comparer`/`cmp`, `sauter`/`jmp`,
`sauter_si_egal`/`je`, `sauter_si_different`/`jne`, `sauter_si_plus_petit`/`jl`,
`sauter_si_plus_grand`/`jg`, `sauter_si_plus_petit_ou_egal`/`jle`, `sauter_si_plus_grand_ou_egal`/`jge`,
`charger`/`load`, `enregistrer`/`store`, `empiler`/`push`, `depiler`/`pop`, `appeler`/`call`,
`retourner`/`ret`, `arreter`/`hlt`, `rien`/`nop`.

Les opérandes sont des entiers, des noms de registres, ou `[adresse]` / `[registre]` pour la mémoire.

## Exemple

```frython
importer processeur

machine = processeur.Processeur()
machine.charger([
    ("copier", "rcx", 5),
    ("copier", "rax", 0),
    ("ajouter", "rax", "rcx"),
    ("soustraire", "rcx", 1),
    ("comparer", "rcx", 0),
    ("sauter_si_different", 2),
    ("arreter",)
])
machine.lancer()
afficher(machine.lire_registre("rax"))   # 15
```

## Licence

MIT.
