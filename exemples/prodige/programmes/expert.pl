% CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
% Petit système expert : identification d'un animal à partir de faits observés.
% Les observations sont ajoutées depuis Lexis+ (assert) : vu(Caractere).

:- dynamic vu/1.

animal(guepard)   :- mammifere, carnivore, vu(couleur_fauve), vu(taches_sombres).
animal(tigre)     :- mammifere, carnivore, vu(couleur_fauve), vu(rayures_noires).
animal(girafe)    :- ongule, vu(long_cou), vu(longues_pattes), vu(taches_sombres).
animal(zebre)     :- ongule, vu(rayures_noires).
animal(autruche)  :- oiseau, \+ vu(vole), vu(long_cou), vu(longues_pattes).
animal(pingouin)  :- oiseau, \+ vu(vole), vu(nage), vu(noir_et_blanc).
animal(albatros)  :- oiseau, vu(vole_bien).

mammifere :- vu(poils) ; vu(allaite).
oiseau    :- vu(plumes) ; ( vu(vole), vu(pond_des_oeufs) ).
carnivore :- vu(mange_de_la_viande) ; ( vu(dents_pointues), vu(griffes), vu(yeux_en_avant) ).
ongule    :- mammifere, ( vu(sabots) ; vu(rumine) ).

identifier(A) :- animal(A), !.
identifier(inconnu).
