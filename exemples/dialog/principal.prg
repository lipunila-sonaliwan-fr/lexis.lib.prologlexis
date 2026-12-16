&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog_exemples : exemples en console de la bibliothèque prolog (lib/prolog.lxb).
&& Les programmes Prolog sont dans le dossier programmes/.
globale prolog
globale p
globale TEXTE
prolog = paquet("prolog")
? prolog.version()
p = prolog.nouveau()

TITRE("1. Famille : faits, règles, récursion")
CHARGER("famille.pl")
Q("grand_parent(arthur, P)")
Q("frere_ou_soeur(denise, X)")
Q("cousin(denise, C)")
Q("descendants(arthur, L)")
Q("generation(arthur, hugo, N)")
&& la même requête vue depuis Lexis+ : une table par solution
pour chaque s dans p:toutes("mere(M, E)")
  ? "  " + s.M + " est la mère de " + s.E
suivant

TITRE("2. Listes")
CHARGER("listes.pl")
Q("append(X, Y, [a, b])")
Q("tri_rapide([5, 3, 8, 1, 9, 2], T), msort([b, a, c, a], M), sort([b, a, c, a], S)")
Q("maplist(carre, [1, 2, 3, 4], C), include(pair, C, P), sum_list(C, S), max_list(C, Max)")
Q("compresser([a, a, b, c, c, c, a], R), rotation([1, 2, 3, 4, 5], 2, Rot)")
Q("aggregate_all(count, permutation([a, b, c, d], _), N)")
Q("length(L, 3), L = [x|_], last(L, fin), nth1(2, L, milieu)")

TITRE("3. Arithmétique")
CHARGER("calcul.pl")
Q("factorielle(20, F)")
Q("fib(80, F)")
Q("premiers(60, L)")
Q("pgcd(1071, 462, G), X is 2 ** 0.5, Y is 7 / 2, Z is 7 // 2, W is -7 mod 3")
Q("collatz(27, L), length(L, N), max_list(L, Max)")
Q('format("~a ~t~20|~d~n~a ~t~20|~2f~n", [entier, 42, flottant, 3.14159])')

TITRE("4. Énigmes")
CHARGER("puzzles.pl")
Q("reines(8, Qs)")
Q("aggregate_all(count, reines(6, _), N)")
Q("hanoi(3, gauche, droite, milieu)")
locale t0 : decimal = systeme.horloge()
Q("zebre(Zebre, Eau)")
? "  (énigme du zèbre résolue en " + rogner(chaine(systeme.horloge() - t0, 8, 2)) + " s)"
Q("send_more_money(L)")

TITRE("5. Grammaires (DCG)")
CHARGER("langage.pl")
Q("calculer('2 + 3 * (4 - 1) / 2', V)")
Q("phrase(phrase_fr(Arbre), [les, chats, mangent, la, souris])")
Q("phrase(phrase_fr(A), [le, chats, dort])")
Q("findall(P, phrase(phrase_fr(_), P), L), length(L, N)")

TITRE("6. Exceptions et erreurs ISO")
Q("catch(X is 1 / 0, error(E, _), true)")
Q("catch(atom_length(X, L), error(E, _), true)")
Q('catch(throw(mon_erreur(42)), mon_erreur(C), format("attrapée : ~w~n", [C]))')
Q("X is foo + 1")
Q("inconnu(1)")

TITRE("7. Base dynamique")
p:charger(":- dynamic stock/2.")
Q("assertz(stock(pommes, 12)), assertz(stock(poires, 5)), asserta(stock(kiwis, 30))")
Q("stock(F, N), N > 10")
Q("retract(stock(poires, N)), N1 is N + 10, assertz(stock(poires, N1)), findall(F-N2, stock(F, N2), L)")
Q("retractall(stock(_, _)), findall(F, stock(F, _), L)")

TITRE("8. Système expert, alimenté depuis Lexis+")
CHARGER("expert.pl")
pour chaque fait dans {"poils", "sabots", "long_cou", "longues_pattes", "taches_sombres"}
  p:affirmer("vu(" + fait + ")")
suivant
? "  animal identifié :", p:une("identifier(A)").A

TITRE("9. Interface Lexis+")
&& requête avec des valeurs Lexis+ : les listes deviennent des listes Prolog
locale s = p:une("msort(L, Trie), sum_list(L, Somme)", {L = {5, 2, 9, 1}})
? "  trié :", joindre(s.Trie, " "), " somme :", s.Somme
&& parcours paresseux des solutions
locale r = p:requete("between(1, inf, N), N mod 7 =:= 0")
pour i = 1 a 3
  ? "  multiple de 7 :", r:suivante().N
suivant
r:fermer()
? "  prouver(member(b, [a,b])) :", p:prouver("member(b, [a, b])")
&& sortie capturée
TEXTE = {}
p:sortie(@CAPTURE)
p:prouver("forall(member(X, [un, deux, trois]), (write(X), write(' ')))")
p:sortie(nul)
? "  sortie capturée :", joindre(TEXTE, "")
? "  clauses de pgcd/3 :"
? p:lister("pgcd/3")
? "  inférences au total :", p:inferences()

procedure CAPTURE(t)
  inserer(TEXTE, t)
retourner

procedure TITRE(t)
  ?
  ? "=== " + t + " " + repliquer("=", 60 - longueur(t))
retourner

procedure CHARGER(nom)
  p:consulter(fichier.joindre(systeme.dossierprogramme(), "programmes", nom))
retourner

procedure Q(exe)
  ? "?- " + exe + "."
  p:executer(exe, 6)
retourner
