% CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
% Listes : récursion, accumulateurs, ordre supérieur.

longueur([], 0).
longueur([_|T], N) :- longueur(T, N0), N is N0 + 1.

somme(L, S) :- somme(L, 0, S).
somme([], S, S).
somme([X|Xs], A, S) :- A1 is A + X, somme(Xs, A1, S).

tri_rapide([], []).
tri_rapide([P|Xs], Trie) :-
    separer(Xs, P, Petits, Grands),
    tri_rapide(Petits, P1),
    tri_rapide(Grands, G1),
    append(P1, [P|G1], Trie).
separer([], _, [], []).
separer([X|Xs], P, [X|Ps], Gs) :- X < P, !, separer(Xs, P, Ps, Gs).
separer([X|Xs], P, Ps, [X|Gs]) :- separer(Xs, P, Ps, Gs).

carre(X, Y) :- Y is X * X.
pair(X) :- X mod 2 =:= 0.

compresser([], []).
compresser([X], [X]) :- !.
compresser([X,X|T], R) :- !, compresser([X|T], R).
compresser([X|T], [X|R]) :- compresser(T, R).

rotation(L, N, R) :- length(L, Len), K is N mod Len, length(Debut, K), append(Debut, Fin, L), append(Fin, Debut, R).
