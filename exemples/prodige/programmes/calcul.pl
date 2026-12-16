% CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
% Arithmétique : factorielle, Fibonacci mémorisé (assert), nombres premiers, PGCD.

factorielle(0, 1) :- !.
factorielle(N, F) :- N > 0, N1 is N - 1, factorielle(N1, F1), F is N * F1.

:- dynamic fib_memo/2.
fib(N, F) :- fib_memo(N, F), !.
fib(N, N) :- N < 2, !.
fib(N, F) :- N1 is N - 1, N2 is N - 2, fib(N1, F1), fib(N2, F2), F is F1 + F2, assertz(fib_memo(N, F)).

premier(2).
premier(N) :- N > 2, N mod 2 =\= 0, \+ diviseur_impair(N, 3).
diviseur_impair(N, D) :- D * D =< N, ( N mod D =:= 0 -> true ; D2 is D + 2, diviseur_impair(N, D2) ).
premiers(Max, L) :- findall(P, (between(2, Max, P), premier(P)), L).

pgcd(A, 0, A) :- !.
pgcd(A, B, G) :- R is A mod B, pgcd(B, R, G).

collatz(1, [1]) :- !.
collatz(N, [N|T]) :- ( N mod 2 =:= 0 -> M is N // 2 ; M is 3 * N + 1 ), collatz(M, T).
