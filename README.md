```
   _._   
 o|- -|o This project is licensed under CC BY-NC-SA 4.0 international license.
  ( l )  http://sonaliwan.fr - SIRET 13033319800013
    =    Author: jean-marc "jihem" quere 2026          
```
> L'usage commercial n'est pas couvert par cette licence, contactez **metalab (at) sonaliwan.fr**.

![](prolog.png)

# prolog : un interpréteur Prolog pour Lexis+

Bibliothèque Lexis+ (`lib/prolog.lxb`) qui contient un interpréteur Prolog complet, conforme à
la norme ISO pour l'essentiel, et proche de SWI-Prolog pour les prédicats usuels :

- **unification** et **résolution SLD**, avec retour arrière, coupure `!`, si-alors-sinon `->`,
  coupure souple `*->`, négation `\+` et `call/N` ;
- **exceptions** `catch/throw`, avec les termes d'erreur ISO (`error(type_error(...), _)`…) ;
- **syntaxe** ISO complète : opérateurs définissables avec `op/3`, listes, `{}`, chaînes,
  `0'c`, `0x…`, commentaires ;
- **base dynamique** : `assert`, `retract`, `clause`, `abolish`, avec la vue logique des
  modifications en cours de parcours ;
- **DCG** (`-->`, `phrase/2,3`), `findall`, `bagof`, `setof` (avec `^`), `aggregate_all`,
  `format/1,2,3` ;
- une **bibliothèque de listes** : `append`, `member`, `nth0`, `nth1`, `maplist`, `foldl`,
  `msort`, `predsort`, `sum_list`…

Tout est écrit en Lexis+. Le moteur est une boucle sans récursion, avec une pile de points de
choix et une piste des liaisons. Les clauses sont compilées et indexées sur le premier argument.

```lexis
prolog = paquet("prolog")
p = prolog.nouveau()
p:charger("parent(arthur, bernard). parent(bernard, denise). grand_parent(G, E) :- parent(G, P), parent(P, E).")
? p:une("grand_parent(arthur, X)").X           && denise
pour chaque s dans p:toutes("append(X, Y, [1, 2])")
  ? s                                          && X = [], Y = [1,2] ...
suivant
p:executer("member(X, [a, b]), atom_length(X, N)")
&& X = a, N = 1 ;
&& X = b, N = 1.
```

## Installation

Copier `distribution/lib/prolog.lxb` (et `prolog.png`) dans le dossier `lib/` du projet.
La bibliothèque n'a besoin que des paquets `systeme` et `fichier`.

Pour la régénérer depuis ses sources :

```
wdlexisgen prolog --type=bibliotheque-lexis      → prolog/distribution/lib/prolog.lxb
```

## Interface Lexis+

`prolog.nouveau()` crée un moteur, avec sa propre base de clauses. Ses méthodes :

| Méthode | Rôle |
| --- | --- |
| `consulter(chemin)` | Charge un fichier `.pl`. Le recharger remplace ses clauses. Renvoie le nombre de clauses. |
| `charger(texte)` | Ajoute les clauses d'un texte et exécute ses directives (`:- dynamic …`, `:- initialization(G)`). |
| `une(requête[, liaisons])` | Première solution, ou nul. |
| `toutes(requête[, max][, liaisons])` | Liste des solutions (au plus `max`). |
| `prouver(requête[, liaisons])` | Vrai si la requête a une solution. |
| `requete(requête[, liaisons])` | Requête à parcourir : `r:suivante()` (nul à la fin), `r:encore()` (d'autres solutions possibles ?), `r:toutes([max])`, `r:fermer()`. |
| `executer(requête[, max = 20])` | Affiche les réponses comme l'interprète interactif (`X = 1 ;`, `false.`, `Erreur : …`). Renvoie le nombre de solutions. |
| `affirmer(clause)` | `assertz` d'une clause écrite en texte. |
| `sortie(@PROC)` | `PROC(texte)` reçoit tout ce qu'écrit le programme. Avec `nul`, la sortie va à la console, par lignes. |
| `entree(texte)` | Texte lu par `read/1` et `read_term/2`. |
| `limite(n)` | Nombre maximal d'inférences par requête (au-delà : `resource_error`). `nul` : aucune limite. |
| `drapeau(nom, valeur)` | Comme `set_prolog_flag/2`. |
| `lister([spec])` | Texte des clauses (`"pgcd/3"`, `"pgcd"`, ou tout le programme). |
| `texte(valeur)` | Valeur Lexis+ → texte Prolog. |
| `inferences()` | Nombre d'inférences depuis la création du moteur. |

Une **solution** est une table `nom de variable → valeur`. On la lit avec `s.X` (le nom en
majuscules, sans accents) ou `s["X"]`. Les variables dont le nom commence par `_` sont omises.
`chaine(s)` (ou `? s`) donne la réponse en texte, comme l'interprète interactif : `X = f(_A), Y = 2`.

Les valeurs Prolog deviennent des valeurs Lexis+ :

- un atome devient une chaîne, un nombre reste un nombre ;
- une liste propre devient une liste Lexis+ ;
- un autre terme devient son texte (`writeq`) ;
- une variable libre devient son nom.

Les **liaisons** font l'inverse. `p:une("sum_list(L, S)", {L = {1, 2, 3}})` donne les valeurs
Lexis+ aux variables de la requête : les chaînes deviennent des atomes, les tables des listes,
les logiques `true` ou `false`.

Une exception Prolog non interceptée devient une erreur Lexis+, avec un message lisible :
« prolog : procédure inconnue : foo/1 ».

## Prolog disponible

**Contrôle** : `true`, `fail`, `false`, `!`, `,`, `;`, `->`, `*->`, `\+`, `not/1`, `call/1..8`,
`once`, `ignore`, `forall`, `catch/3`, `throw/1`, `findall/3,4`, `bagof`, `setof`, `^`,
`aggregate_all/3` (`count`, `sum`, `max`, `min`, `bag`, `set`), `between/3`, `halt`.

**Termes** :

- unification et comparaison : `=`, `\=`, `==`, `\==`, `@<`, `@>`, `@=<`, `@>=`, `compare/3`,
  `unify_with_occurs_check/2` ;
- types : `var`, `nonvar`, `atom`, `number`, `integer`, `float`, `atomic`, `compound`,
  `callable`, `is_list`, `ground` ;
- construction : `functor/3`, `arg/3`, `=../2`, `copy_term/2`, `term_variables/2`,
  `setarg/3`, `numbervars/3`.

**Arithmétique** (`is`, `=:=`, `=\=`, `<`, `>`, `=<`, `>=`, `succ/2`, `plus/3`) :

- opérations : `+ - * / // mod rem div min max abs sign ** ^` ;
- fonctions : `sqrt`, les fonctions trigonométriques et hyperboliques, `exp`, `log/1,2`,
  `log2` ;
- conversions : `float`, `integer`, `truncate`, `round`, `ceiling`, `floor` ;
- bits : `>> << /\ \/ xor \ msb gcd` ;
- constantes : `pi`, `e`, `inf`, `nan`, `epsilon`, `random/1`, `cputime`, `realtime`.

**Atomes et textes** : `atom_codes`, `atom_chars`, `char_code`, `atom_length`,
`atom_concat/3` et `sub_atom/5` (non déterministes), `number_codes`, `number_chars`,
`atom_number`, `atom_string`, `name/2`, `upcase_atom`, `downcase_atom`, `term_to_atom`,
`atom_to_term/3`, `atomic_list_concat/2,3` (aussi pour découper), `split_string/4`,
`char_type/2`, `code_type/2`, `sub_string/5`, `string_concat/3`, `string_chars`,
`string_codes`, `string_length`, `number_string`, `term_string`.

**Entrées-sorties** : `write`, `print`, `writeln`, `writeq`, `write_canonical`,
`write_term/2,3`, `nl`, `tab`, `put_char`, les mêmes avec un flux en premier argument
(`user_output`, `user_error`), `format/1,2,3` (directives `~w ~p ~q ~a ~d ~D ~f ~e ~g ~s ~c ~r
~n ~t ~| ~+ ~i ~*`, et `format(atom(A), …)`), `read/1`, `read_term/2`, `portray_clause/1`,
`listing/0,1`, `print_message/2`.

**Base de clauses** : `assert`, `asserta`, `assertz`, `retract/1` (non déterministe),
`retractall`, `abolish`, `clause/2`, `dynamic`, `current_predicate/1`, `consult/1`, `op/3`,
`current_op/3`, `set_prolog_flag` et `current_prolog_flag` (`double_quotes`, `unknown`),
`nb_setval`, `nb_getval`, `b_setval`, `b_getval`, `statistics/2` (`runtime`, `cputime`,
`inferences`), `get_time/1`.

**Listes** (écrites en Prolog, redéfinissables par un programme) : `append/2,3`, `member`,
`memberchk`, `reverse`, `nth0/3,4`, `nth1/3,4`, `last`, `nextto`, `select/3,4`, `selectchk`,
`exclude`, `include`, `partition/4,5`, `maplist/2..6`, `foldl/4..6`, `sum_list`, `max_list`,
`min_list`, `max_member`, `min_member`, `numlist`, `list_to_set`, `delete`, `subtract`,
`intersection`, `union`, `permutation`, `flatten`, `pairs_keys_values`, `msort`, `sort/2,4`,
`predsort`, `keysort`, `length` (aussi pour créer des listes), `subsumes_term`, `phrase/2,3`.

## Fonctionnement et limites

- **Vitesse.** Environ 10 000 inférences par seconde (`nrev` de 30 éléments : 8 000 LIPS ;
  énigme du zèbre : 3 à 6 s). C'est un interpréteur écrit dans un langage lui-même interprété.
  Il convient aux énigmes, aux systèmes experts, aux grammaires et à l'enseignement, pas aux
  calculs massifs. `p:limite(n)` protège d'une boucle infinie (`boucle :- boucle.` ne s'arrête
  jamais sinon).
- **Profondeur.** Ni la récursion Prolog ni la longueur des listes ne sont limitées par la pile
  de Lexis+ : unification, copie, comparaison et écriture sont itératives. Seule la mémoire
  compte.
- **Entiers.** Sur 64 bits : un dépassement lève `evaluation_error(int_overflow)`. Il n'y a pas
  de grands entiers.
- **Chaînes.** Il n'y a pas de type chaîne. `"abc"` est une liste de codes (norme ISO, drapeau
  `double_quotes` : `codes`, `chars` ou `atom`). Les prédicats `string_*` de SWI-Prolog
  travaillent sur des atomes.
- **Non couvert** : modules (`use_module` est accepté et ignoré), flux et fichiers en
  écriture, termes cycliques, variables attribuées et contraintes (`clpfd`), lambdas (`yall`),
  tabulation. `b_setval` et `setarg` ne sont pas défaits au retour arrière.
- **`op/3`** agit sur la lecture des termes suivants. Une requête ne peut pas utiliser un
  opérateur qu'elle définit elle-même (comme dans SWI-Prolog). Il faut le définir avant, par une
  directive ou `p:charger(":- op(...).")`.
- **Fichiers** : `principal` (interface Lexis+), `termes` (représentation, unification, ordre
  standard, copie), `lecteur` (analyse lexicale et par priorités d'opérateurs), `ecrivain`
  (écriture, `format`), `moteur` (compilation, indexation, résolution, contrôle, exceptions,
  chargement), `arith` (`is/2`), `predefinis` (prédicats prédéfinis, DCG), `biblio`
  (bibliothèque écrite en Prolog).

## Tests de conformité de la bibliothèque `prolog`.

Le dossier `tests` contient 204 requêtes avec la réponse attendue, au format de
l'interprète interactif. `tests.txt` contient une requête par ligne,
une tabulation, puis la réponse attendue pour la première solution, au format de l'interprète
interactif (`false`, ou `error` pour une exception). `principal.prg` les exécute et affiche les
écarts. Résultat actuel : 204 / 204 👍

## Exemples

### Démonstration en ligne de commandes (console)

Le dossier `dialog` comporte des exemples en console de la bibliothèque `prolog` (`lib/prolog.lxb`).
Les programmes Prolog sont dans `programmes/` :

- `famille.pl` : faits, règles, récursion, `setof` ;
- `listes.pl` : accumulateurs, tri rapide, ordre supérieur ;
- `calcul.pl` : factorielle, Fibonacci mémorisé avec `assertz`, nombres premiers, PGCD, Collatz ;
- `puzzles.pl` : huit reines, tours de Hanoï, énigme du zèbre, SEND + MORE = MONEY ;
- `langage.pl` : calculatrice et analyse de phrases en DCG ;
- `expert.pl` : système expert alimenté depuis Lexis+.

`principal.prg` les charge, puis montre les exceptions ISO, la base dynamique et l'interface
Lexis+ : liaisons, parcours paresseux des solutions, capture de la sortie, `lister`. La sortie
obtenue est dans `sortie_exemple.txt`.

### Application graphique

Le dossier `prodige` contient un atelier Prolog construit sur la bibliothèque `prolog` (`lib/prolog.lxb`).

- **En haut, le programme**, dans un éditeur avec coloration Prolog (langage défini par
  `interface.definirlangage`). Sept programmes d'exemple sont proposés. "Charger" consulte le
  texte de l'éditeur dans un nouveau moteur.
- **En bas, la console.** On tape une requête, puis Entrée ou "Exécuter". "Suivante (;)"
  donne la solution suivante, comme `;` dans l'interprète interactif. Les écritures du
  programme (`write`, `format`…) et les erreurs s'y affichent.

Une requête est limitée à 400 000 inférences, pour qu'une boucle infinie ne bloque pas
l'atelier.

![](atelier.png)

### Encore une chose !
Un p'tit geste qui peut - grandement - nous aider... \[La caféïne c'est important pour une équipe de neuro-atypiques : TSA, TDAH, TAG, HPI et/ou THPI (membres de **mensa.fr** et de **triplenine.org**).\]

[![Buy Me a Coffee](buymeacoffe-fre.png)](https://buymeacoffee.com/sonaliwan.fr)
