% CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
% Généalogie (personnages fictifs) : faits, règles, récursion.

parent(arthur, bernard).
parent(arthur, claire).
parent(berthe, bernard).
parent(berthe, claire).
parent(bernard, denise).
parent(bernard, emile).
parent(claire, fanny).
parent(denise, gaston).
parent(fanny, hugo).

homme(arthur). homme(bernard). homme(emile). homme(gaston). homme(hugo).
femme(berthe). femme(claire). femme(denise). femme(fanny).

pere(P, E) :- parent(P, E), homme(P).
mere(M, E) :- parent(M, E), femme(M).
grand_parent(G, E) :- parent(G, P), parent(P, E).
frere_ou_soeur(X, Y) :- parent(P, X), parent(P, Y), X \== Y.
cousin(X, Y) :- parent(PX, X), parent(PY, Y), frere_ou_soeur(PX, PY).
ancetre(A, D) :- parent(A, D).
ancetre(A, D) :- parent(A, X), ancetre(X, D).
descendants(A, L) :- setof(D, ancetre(A, D), L).
generation(A, D, 1) :- parent(A, D).
generation(A, D, N) :- parent(A, X), generation(X, D, N0), N is N0 + 1.
