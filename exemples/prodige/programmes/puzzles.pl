% CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
% Énigmes : n reines, tours de Hanoï, énigme du zèbre, SEND + MORE = MONEY.

reines(N, Qs) :- numlist(1, N, Ns), placer(Ns, [], Qs).
placer([], Qs, Qs).
placer(Libres, Places, Qs) :-
    select(Q, Libres, Reste),
    sure(Q, Places, 1),
    placer(Reste, [Q|Places], Qs).
sure(_, [], _).
sure(Q, [Q1|Qs], D) :- Q =\= Q1 + D, Q =\= Q1 - D, D1 is D + 1, sure(Q, Qs, D1).

hanoi(0, _, _, _) :- !.
hanoi(N, De, Vers, Par) :-
    N1 is N - 1,
    hanoi(N1, De, Par, Vers),
    format("  disque ~w : ~w -> ~w~n", [N, De, Vers]),
    hanoi(N1, Par, Vers, De).

droite(X, Y, [X, Y|_]).
droite(X, Y, [_|T]) :- droite(X, Y, T).
voisin(X, Y, L) :- droite(X, Y, L) ; droite(Y, X, L).
zebre(Zebre, Eau) :-
    Maisons = [m(_,norvegien,_,_,_), _, m(_,_,_,lait,_), _, _],
    member(m(rouge,anglais,_,_,_), Maisons),
    member(m(_,espagnol,chien,_,_), Maisons),
    member(m(verte,_,_,cafe,_), Maisons),
    member(m(_,ukrainien,_,the,_), Maisons),
    droite(m(ivoire,_,_,_,_), m(verte,_,_,_,_), Maisons),
    member(m(_,_,escargots,_,oldgold), Maisons),
    member(m(jaune,_,_,_,kools), Maisons),
    voisin(m(_,_,_,_,chesterfield), m(_,_,renard,_,_), Maisons),
    voisin(m(_,_,_,_,kools), m(_,_,cheval,_,_), Maisons),
    member(m(_,_,_,jus,luckystrike), Maisons),
    member(m(_,japonais,_,_,parliament), Maisons),
    voisin(m(_,norvegien,_,_,_), m(bleue,_,_,_,_), Maisons),
    member(m(_,Zebre,zebre,_,_), Maisons),
    member(m(_,Eau,_,eau,_), Maisons).

% SEND + MORE = MONEY, par chiffres choisis colonne par colonne (retenues)
chiffre(D, L, R) :- select(D, L, R).
send_more_money([S,E,N,D,M,O,R,Y]) :-
    M = 1, Ch0 = [0,2,3,4,5,6,7,8,9],
    chiffre(D, Ch0, Ch1), chiffre(E, Ch1, Ch2),
    Y is (D + E) mod 10, C1 is (D + E) // 10, chiffre(Y, Ch2, Ch3),
    chiffre(N, Ch3, Ch4), chiffre(R, Ch4, Ch5),
    E =:= (N + R + C1) mod 10, C2 is (N + R + C1) // 10,
    chiffre(O, Ch5, Ch6),
    N =:= (E + O + C2) mod 10, C3 is (E + O + C2) // 10,
    chiffre(S, Ch6, _), S > 0,
    O =:= (S + M + C3) mod 10, M =:= (S + M + C3) // 10.
