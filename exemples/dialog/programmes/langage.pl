% CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
% Grammaires (DCG) : calculatrice, et analyse de phrases simples en arbre syntaxique.

expr(V) --> terme(T), expr_suite(T, V).
expr_suite(A, V) --> blancs, "+", !, terme(T), { A1 is A + T }, expr_suite(A1, V).
expr_suite(A, V) --> blancs, "-", !, terme(T), { A1 is A - T }, expr_suite(A1, V).
expr_suite(V, V) --> blancs.
terme(V) --> facteur(F), terme_suite(F, V).
terme_suite(A, V) --> blancs, "*", !, facteur(F), { A1 is A * F }, terme_suite(A1, V).
terme_suite(A, V) --> blancs, "/", !, facteur(F), { A1 is A / F }, terme_suite(A1, V).
terme_suite(V, V) --> [].
facteur(V) --> blancs, "(", !, expr(V), blancs, ")".
facteur(V) --> blancs, chiffres(Cs), { Cs \== [], number_codes(V, Cs) }.
chiffres([C|Cs]) --> [C], { code_type(C, digit) }, !, chiffres(Cs).
chiffres([]) --> [].
blancs --> [C], { code_type(C, space) }, !, blancs.
blancs --> [].

calculer(Texte, V) :- atom_codes(Texte, Cs), phrase(expr(V), Cs).

phrase_fr(ph(GN, GV)) --> groupe_nominal(GN, Nb), groupe_verbal(GV, Nb).
groupe_nominal(gn(D, N), Nb) --> determinant(D, G, Nb), nom(N, G, Nb).
groupe_verbal(gv(V), Nb) --> verbe(V, Nb).
groupe_verbal(gv(V, GN), Nb) --> verbe(V, Nb), groupe_nominal(GN, _).
determinant(d(le), m, s) --> [le].
determinant(d(la), f, s) --> [la].
determinant(d(les), _, p) --> [les].
nom(n(chat), m, s) --> [chat].
nom(n(chats), m, p) --> [chats].
nom(n(souris), f, _) --> [souris].
verbe(v(mange), s) --> [mange].
verbe(v(mangent), p) --> [mangent].
verbe(v(dort), s) --> [dort].
