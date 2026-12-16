&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog : prédicats prédéfinis (ISO et usuels de SWI-Prolog).
&& Déterministes : f(Q, args) -> vrai / faux. Non déterministes : f(Q, args, état) -> nul (plus
&& de solution) ou un nouvel état (der = vrai pour la dernière solution) ; la fonction fait
&& elle-même les unifications de la solution qu'elle donne.

procedure PL_INIT_PREDEFINIS()
  locale c = {}
  c["true/0"] = "true"
  c["otherwise/0"] = "true"
  c["fail/0"] = "fail"
  c["false/0"] = "fail"
  c[",/2"] = "et"
  c["!/0"] = "coupe"
  c[";/2"] = "ou"
  c["|/2"] = "ou"
  c["->/2"] = "si"
  c["*->/2"] = "sisouple"
  c[car(92) + "+/1"] = "non"
  c["not/1"] = "non"
  pour i = 1 a 8
    c["call/" + chaine(i)] = "call"
  suivant
  c["findall/3"] = "findall"
  c["findall/4"] = "findall"
  c["forall/2"] = "forall"
  c["catch/3"] = "catch"
  c["throw/1"] = "throw"
  c["halt/0"] = "halt"
  c["halt/1"] = "halt"
  PLG.controle = c
  locale d = {}
  && unification et comparaison
  d["=/2"] = @PLB_EGAL
  d[car(92) + "=/2"] = @PLB_DIFF
  d["==/2"] = @PLB_IDENT
  d[car(92) + "==/2"] = @PLB_NONIDENT
  d["@</2"] = @PLB_AVANT
  d["@>/2"] = @PLB_APRES
  d["@=</2"] = @PLB_AVANTEG
  d["@>=/2"] = @PLB_APRESEG
  d["compare/3"] = @PLB_COMPARE
  d["unify_with_occurs_check/2"] = @PLB_OCCURS
  d["?=/2"] = @PLB_DECIDABLE
  && types
  d["var/1"] = @PLB_VAR
  d["nonvar/1"] = @PLB_NONVAR
  d["atom/1"] = @PLB_ATOM
  d["number/1"] = @PLB_NUMBER
  d["integer/1"] = @PLB_INTEGER
  d["float/1"] = @PLB_FLOAT
  d["atomic/1"] = @PLB_ATOMIC
  d["compound/1"] = @PLB_COMPOUND
  d["callable/1"] = @PLB_CALLABLE
  d["is_list/1"] = @PLB_IS_LIST
  d["ground/1"] = @PLB_GROUND
  d["string/1"] = @PLB_FAUX
  d["is_dict/1"] = @PLB_FAUX
  d["blob/2"] = @PLB_FAUX
  && termes
  d["functor/3"] = @PLB_FUNCTOR
  d["=../2"] = @PLB_UNIV
  d["copy_term/2"] = @PLB_COPY_TERM
  d["term_variables/2"] = @PLB_TERM_VARIABLES
  d["setarg/3"] = @PLB_SETARG
  d["nb_setarg/3"] = @PLB_SETARG
  d["numbervars/3"] = @PLB_NUMBERVARS
  && arithmétique
  d["is/2"] = @PLB_IS
  d["=:=/2"] = @PLB_AR_EG
  d["=" + car(92) + "=/2"] = @PLB_AR_NE
  d["</2"] = @PLB_AR_LT
  d[">/2"] = @PLB_AR_GT
  d["=</2"] = @PLB_AR_LE
  d[">=/2"] = @PLB_AR_GE
  d["succ/2"] = @PLB_SUCC
  d["plus/3"] = @PLB_PLUS
  d["random/1"] = @PLB_RANDOM
  d["random_between/3"] = @PLB_RANDOM_BETWEEN
  && atomes et textes
  d["atom_codes/2"] = @PLB_ATOM_CODES
  d["atom_chars/2"] = @PLB_ATOM_CHARS
  d["char_code/2"] = @PLB_CHAR_CODE
  d["atom_length/2"] = @PLB_ATOM_LENGTH
  d["string_length/2"] = @PLB_ATOM_LENGTH
  d["number_codes/2"] = @PLB_NUMBER_CODES
  d["number_chars/2"] = @PLB_NUMBER_CHARS
  d["atom_number/2"] = @PLB_ATOM_NUMBER
  d["number_string/2"] = @PLB_NUMBER_STRING
  d["name/2"] = @PLB_NAME
  d["upcase_atom/2"] = @PLB_UPCASE
  d["string_upper/2"] = @PLB_UPCASE
  d["downcase_atom/2"] = @PLB_DOWNCASE
  d["string_lower/2"] = @PLB_DOWNCASE
  d["term_to_atom/2"] = @PLB_TERM_TO_ATOM
  d["term_string/2"] = @PLB_TERM_TO_ATOM
  d["atom_to_term/3"] = @PLB_ATOM_TO_TERM
  d["atomic_list_concat/2"] = @PLB_ALC2
  d["atomic_list_concat/3"] = @PLB_ALC3
  d["atom_string/2"] = @PLB_ATOM_STRING
  d["string_chars/2"] = @PLB_ATOM_CHARS
  d["string_codes/2"] = @PLB_ATOM_CODES
  d["string_to_atom/2"] = @PLB_ATOM_STRING
  d["string_code/3"] = @PLB_STRING_CODE
  d["split_string/4"] = @PLB_SPLIT_STRING
  d["char_type/2"] = @PLB_CHAR_TYPE
  d["code_type/2"] = @PLB_CODE_TYPE
  && entrées-sorties
  d["write/1"] = @PLB_WRITE
  d["print/1"] = @PLB_PRINT
  d["writeln/1"] = @PLB_WRITELN
  d["writeq/1"] = @PLB_WRITEQ
  d["write_canonical/1"] = @PLB_WRITE_CANONICAL
  d["write_term/2"] = @PLB_WRITE_TERM
  d["nl/0"] = @PLB_NL
  d["tab/1"] = @PLB_TAB
  d["put_char/1"] = @PLB_PUT_CHAR
  d["write/2"] = @PLB_WRITE2
  d["writeln/2"] = @PLB_WRITELN2
  d["writeq/2"] = @PLB_WRITEQ2
  d["print/2"] = @PLB_WRITEQ2
  d["write_term/3"] = @PLB_WRITE_TERM3
  d["nl/1"] = @PLB_NL1
  d["tab/2"] = @PLB_TAB2
  d["put_char/2"] = @PLB_PUT_CHAR2
  d["format/1"] = @PLB_FORMAT1
  d["format/2"] = @PLB_FORMAT2
  d["format/3"] = @PLB_FORMAT3
  d["print_message/2"] = @PLB_PRINT_MESSAGE
  d["portray_clause/1"] = @PLB_PORTRAY_CLAUSE
  d["listing/1"] = @PLB_LISTING
  d["listing/0"] = @PLB_LISTING0
  d["read/1"] = @PLB_READ
  d["read_term/2"] = @PLB_READ_TERM
  d["flush_output/0"] = @PLB_VRAI
  d["flush_output/1"] = @PLB_VRAI
  && base de clauses
  d["assert/1"] = @PLB_ASSERTZ
  d["assertz/1"] = @PLB_ASSERTZ
  d["asserta/1"] = @PLB_ASSERTA
  d["retractall/1"] = @PLB_RETRACTALL
  d["abolish/1"] = @PLB_ABOLISH
  d["dynamic/1"] = @PLB_DYNAMIC
  d["discontiguous/1"] = @PLB_VRAI
  d["multifile/1"] = @PLB_VRAI
  d["module/2"] = @PLB_VRAI
  d["use_module/1"] = @PLB_VRAI
  d["use_module/2"] = @PLB_VRAI
  d["ensure_loaded/1"] = @PLB_CONSULT
  d["consult/1"] = @PLB_CONSULT
  d["set_prolog_flag/2"] = @PLB_SET_FLAG
  d["op/3"] = @PLB_OP
  d["garbage_collect/0"] = @PLB_VRAI
  d["statistics/2"] = @PLB_STATISTICS
  d["get_time/1"] = @PLB_GET_TIME
  d["nb_setval/2"] = @PLB_SETVAL
  d["b_setval/2"] = @PLB_SETVAL
  d["nb_getval/2"] = @PLB_GETVAL
  d["b_getval/2"] = @PLB_GETVAL
  && listes
  d["msort/2"] = @PLB_MSORT
  d["sort/2"] = @PLB_SORT
  d["sort/4"] = @PLB_SORT4
  d["keysort/2"] = @PLB_KEYSORT
  && usage interne
  d["$dcg_corps/4"] = @PLB_DCG_CORPS
  d["$bagof_prep/4"] = @PLB_BAGOF_PREP
  d["$skip/0"] = @PLB_VRAI
  PLG.det = d
  locale nd = {}
  nd["between/3"] = @PLN_BETWEEN
  nd["length/2"] = @PLN_LENGTH
  nd["atom_concat/3"] = @PLN_ATOM_CONCAT
  nd["string_concat/3"] = @PLN_ATOM_CONCAT
  nd["sub_atom/5"] = @PLN_SUB_ATOM
  nd["sub_string/5"] = @PLN_SUB_ATOM
  nd["clause/2"] = @PLN_CLAUSE
  nd["retract/1"] = @PLN_RETRACT
  nd["current_op/3"] = @PLN_CURRENT_OP
  nd["current_predicate/1"] = @PLN_CURRENT_PREDICATE
  nd["arg/3"] = @PLN_ARG
  nd["current_prolog_flag/2"] = @PLN_CURRENT_FLAG
  nd["$bagof_groupes/3"] = @PLN_BAGOF_GROUPES
  PLG.nd = nd
  && table de répartition unique : clé -> {k = c (contrôle), d (déterministe), n (non déterministe), v}
  PLG.disp = {}
  pour chaque ck, v dans c
    PLG.disp[ck] = {k = "c", v = v}
  suivant
  pour chaque ck, v dans d
    PLG.disp[ck] = {k = "d", v = v}
  suivant
  pour chaque ck, v dans nd
    PLG.disp[ck] = {k = "n", v = v}
  suivant
  PLG.vide = {}
retourner

&& --- outils ---------------------------------------------------------------------------------------

fonction PLB_VRAI(Q, x)
retourner vrai

fonction PLB_FAUX(Q, x)
retourner faux

fonction PL_ESSAI_UNIF(Q, x, y)
  && unification d'essai, défaite ensuite (\=, retractall...)
  locale cp = {k = "tmp"}
  PL_EMPILER(Q, cp)
  locale r = PL_UNIFIER(Q, x, y)
  PL_DEFAIRE(Q, cp.tr)
  PL_RETIRER_CP(Q, cp)
retourner r

procedure PL_ND_DEFAIRE(Q)
  && entre deux essais d'un prédéfini non déterministe (son point de choix est au sommet)
  PL_DEFAIRE(Q, Q.pile[#Q.pile].tr)
retourner

fonction PL_ATOME(Q, t)
  && atome exigé
  t = PL_D(t)
  si PL_EST_VAR(t)
    PL_INSTANCIATION(Q)
  finsi
  si type(t) <> "chaine"
    PL_ERREUR_TYPE(Q, "atom", t)
  finsi
retourner t

fonction PL_ENTIER(Q, t)
  t = PL_D(t)
  si PL_EST_VAR(t)
    PL_INSTANCIATION(Q)
  finsi
  si type(t) <> "nombre"
    PL_ERREUR_TYPE(Q, "integer", t)
  finsi
retourner t

fonction PL_TEXTE_ATOMIQUE(Q, t)
  && texte d'un atome ou d'un nombre
  t = PL_D(t)
  si PL_EST_VAR(t)
    PL_INSTANCIATION(Q)
  finsi
  si type(t) = "chaine"
    retourner t
  finsi
  si PL_EST_NOMBRE(t)
    retourner PL_ECRIRE(Q.P, t, {})
  finsi
  PL_ERREUR_TYPE(Q, "atomic", t)
retourner ""

fonction PL_CODES(texte)
  locale l = {}
  pour chaque c dans caracteres(texte)
    inserer(l, code(c))
  suivant
retourner PL_LISTE(l, "[]")

fonction PL_CHARS(texte)
retourner PL_LISTE(caracteres(texte), "[]")

fonction PL_TEXTE_LISTE(Q, t, codes)
  && liste de codes (ou de caractères) -> texte ; nul si la liste est partielle
  locale el = PL_ELEMENTS(t)
  si estnul(el)
    si PL_EST_VAR(PL_QUEUE(t))
      retourner nul
    finsi
    PL_ERREUR_TYPE(Q, "list", t)
  finsi
  locale r = {}
  pour i = 1 a #el
    locale c = PL_D(el[i])
    si PL_EST_VAR(c)
      retourner nul
    finsi
    si type(c) = "nombre"
      inserer(r, car(c))
    sinonsi type(c) = "chaine"
      inserer(r, c)
    sinon
      PL_ERREUR_TYPE(Q, sisinon(codes, "integer", "character"), c)
    finsi
  suivant
retourner joindre(r, "")

fonction PL_LIRE_NOMBRE(Q, texte)
  && texte -> nombre Prolog, ou nul (pas un nombre)
  locale jt = nul
  essayer
    jt = PL_JETONS(texte)
  capturer msg
    retourner nul
  finessayer
  locale i : entier = 1
  locale signe : entier = 1
  si jt[i].k = "atome" et (jt[i].v = "-" ou jt[i].v = "+")
    signe = sisinon(jt[i].v = "-", -1, 1)
    i = i + 1
    si jt[i].sp
      retourner nul
    finsi
  finsi
  si jt[i].k <> "ent" et jt[i].k <> "flt"
    retourner nul
  finsi
  si jt[i + 1].k <> "eof"
    retourner nul
  finsi
  si jt[i].k = "ent"
    retourner signe * jt[i].v
  finsi
retourner {fl = signe * jt[i].v}

fonction PL_LISTE_EXIGEE(Q, t)
  locale el = PL_ELEMENTS(t)
  si estnul(el)
    si PL_EST_VAR(PL_QUEUE(t))
      PL_INSTANCIATION(Q)
    finsi
    PL_ERREUR_TYPE(Q, "list", t)
  finsi
retourner el

procedure PL_ECRIT(Q, texte)
  PL_SORTIR(Q.P, texte)
retourner

&& --- unification et comparaison -------------------------------------------------------------

fonction PLB_EGAL(Q, x)
retourner PL_UNIFIER(Q, x[1], x[2])

fonction PLB_DIFF(Q, x)
retourner non PL_ESSAI_UNIF(Q, x[1], x[2])

fonction PLB_IDENT(Q, x)
retourner PL_COMPARER(x[1], x[2]) = 0

fonction PLB_NONIDENT(Q, x)
retourner PL_COMPARER(x[1], x[2]) <> 0

fonction PLB_AVANT(Q, x)
retourner PL_COMPARER(x[1], x[2]) < 0

fonction PLB_APRES(Q, x)
retourner PL_COMPARER(x[1], x[2]) > 0

fonction PLB_AVANTEG(Q, x)
retourner PL_COMPARER(x[1], x[2]) <= 0

fonction PLB_APRESEG(Q, x)
retourner PL_COMPARER(x[1], x[2]) >= 0

fonction PLB_COMPARE(Q, x)
  locale o = PL_D(x[1])
  si non PL_EST_VAR(o)
    si type(o) <> "chaine"
      PL_ERREUR_TYPE(Q, "atom", o)
    finsi
    si o <> "<" et o <> "=" et o <> ">"
      PL_ERREUR_DOMAINE(Q, "order", o)
    finsi
  finsi
  locale c = PL_COMPARER(x[2], x[3])
retourner PL_UNIFIER(Q, o, sisinon(c < 0, "<", sisinon(c > 0, ">", "=")))

fonction PLB_OCCURS(Q, x)
retourner PL_UNIF(Q, x[1], x[2], vrai)

fonction PLB_DECIDABLE(Q, x)
  && ?=(A, B) : A == B, ou A et B ne s'unifient pas
  si PL_COMPARER(x[1], x[2]) = 0
    retourner vrai
  finsi
retourner non PL_ESSAI_UNIF(Q, x[1], x[2])

&& --- types ----------------------------------------------------------------------------------------

fonction PLB_VAR(Q, x)
retourner PL_EST_VAR(PL_D(x[1]))

fonction PLB_NONVAR(Q, x)
retourner non PL_EST_VAR(PL_D(x[1]))

fonction PLB_ATOM(Q, x)
retourner type(PL_D(x[1])) = "chaine"

fonction PLB_NUMBER(Q, x)
retourner PL_EST_NOMBRE(PL_D(x[1]))

fonction PLB_INTEGER(Q, x)
retourner type(PL_D(x[1])) = "nombre"

fonction PLB_FLOAT(Q, x)
retourner PL_EST_FL(PL_D(x[1]))

fonction PLB_ATOMIC(Q, x)
retourner PL_EST_ATOMIQUE(PL_D(x[1]))

fonction PLB_COMPOUND(Q, x)
retourner PL_EST_COMP(PL_D(x[1]))

fonction PLB_CALLABLE(Q, x)
retourner PL_EST_APPELABLE(PL_D(x[1]))

fonction PLB_IS_LIST(Q, x)
retourner non estnul(PL_ELEMENTS(x[1]))

fonction PLB_GROUND(Q, x)
retourner PL_CLOS(x[1])

&& --- termes ---------------------------------------------------------------------------------------

fonction PLB_FUNCTOR(Q, x)
  locale P = Q.P
  locale t = PL_D(x[1])
  si non PL_EST_VAR(t)
    si PL_EST_COMP(t)
      retourner PL_UNIFIER(Q, x[2], t.f) et PL_UNIFIER(Q, x[3], #t.a)
    finsi
    retourner PL_UNIFIER(Q, x[2], t) et PL_UNIFIER(Q, x[3], 0)
  finsi
  locale nom = PL_D(x[2])
  locale n = PL_D(x[3])
  si PL_EST_VAR(nom) ou PL_EST_VAR(n)
    PL_INSTANCIATION(Q)
  finsi
  si type(n) <> "nombre"
    PL_ERREUR_TYPE(Q, "integer", n)
  finsi
  si n < 0
    PL_ERREUR_DOMAINE(Q, "not_less_than_zero", n)
  finsi
  si n = 0
    si non PL_EST_ATOMIQUE(nom)
      PL_ERREUR_TYPE(Q, "atomic", nom)
    finsi
    retourner PL_UNIFIER(Q, t, nom)
  finsi
  si PL_EST_COMP(nom)
    PL_ERREUR_TYPE(Q, "atomic", nom)
  finsi
  si type(nom) <> "chaine"
    PL_ERREUR_TYPE(Q, "atom", nom)
  finsi
  locale args = {}
  pour i = 1 a n
    inserer(args, PL_VAR(P))
  suivant
retourner PL_UNIFIER(Q, t, {f = nom, a = args})

fonction PLB_UNIV(Q, x)
  locale t = PL_D(x[1])
  si non PL_EST_VAR(t)
    si PL_EST_COMP(t)
      locale l = {t.f}
      pour i = 1 a #t.a
        inserer(l, t.a[i])
      suivant
      retourner PL_UNIFIER(Q, x[2], PL_LISTE(l, "[]"))
    finsi
    retourner PL_UNIFIER(Q, x[2], PL_LISTE({t}, "[]"))
  finsi
  locale el = PL_LISTE_EXIGEE(Q, x[2])
  si #el = 0
    PL_ERREUR_DOMAINE(Q, "non_empty_list", "[]")
  finsi
  locale nom = PL_D(el[1])
  si PL_EST_VAR(nom)
    PL_INSTANCIATION(Q)
  finsi
  si #el = 1
    retourner PL_UNIFIER(Q, t, nom)
  finsi
  si type(nom) <> "chaine"
    PL_ERREUR_TYPE(Q, "atom", nom)
  finsi
  locale args = {}
  pour i = 2 a #el
    inserer(args, el[i])
  suivant
retourner PL_UNIFIER(Q, t, {f = nom, a = args})

fonction PLB_COPY_TERM(Q, x)
retourner PL_UNIFIER(Q, x[2], PL_COPIER(Q.P, x[1], nul))

fonction PLB_TERM_VARIABLES(Q, x)
retourner PL_UNIFIER(Q, x[2], PL_LISTE(PL_VARIABLES(x[1]), "[]"))

fonction PLB_SETARG(Q, x)
  && setarg/3 (non défait au retour arrière, comme nb_setarg)
  locale n = PL_ENTIER(Q, x[1])
  locale t = PL_D(x[2])
  si non PL_EST_COMP(t)
    PL_ERREUR_TYPE(Q, "compound", t)
  finsi
  si n < 1 ou n > #t.a
    retourner faux
  finsi
  t.a[n] = PL_COPIER(Q.P, x[3], nul)
retourner vrai

fonction PLB_NUMBERVARS(Q, x)
  locale n = PL_ENTIER(Q, x[2])
  pour chaque v dans PL_VARIABLES(x[1])
    PL_LIER(Q, v, {f = "$VAR", a = {n}})
    n = n + 1
  suivant
retourner PL_UNIFIER(Q, x[3], n)

&& --- arithmétique -----------------------------------------------------------------------------

fonction PLB_IS(Q, x)
retourner PL_UNIFIER(Q, x[1], PL_EVAL(Q, x[2]))

fonction PLB_AR_EG(Q, x)
retourner PL_CMP_NUM(Q, x[1], x[2]) = 0

fonction PLB_AR_NE(Q, x)
retourner PL_CMP_NUM(Q, x[1], x[2]) <> 0

fonction PLB_AR_LT(Q, x)
retourner PL_CMP_NUM(Q, x[1], x[2]) < 0

fonction PLB_AR_GT(Q, x)
retourner PL_CMP_NUM(Q, x[1], x[2]) > 0

fonction PLB_AR_LE(Q, x)
retourner PL_CMP_NUM(Q, x[1], x[2]) <= 0

fonction PLB_AR_GE(Q, x)
retourner PL_CMP_NUM(Q, x[1], x[2]) >= 0

fonction PLB_SUCC(Q, x)
  locale a1 = PL_D(x[1])
  locale a2 = PL_D(x[2])
  si type(a1) = "nombre"
    si a1 < 0
      PL_ERREUR_TYPE(Q, "not_less_than_zero", a1)
    finsi
    retourner PL_UNIFIER(Q, a2, a1 + 1)
  finsi
  si PL_EST_VAR(a1) et PL_EST_VAR(a2)
    PL_INSTANCIATION(Q)
  finsi
  si non PL_EST_VAR(a1)
    PL_ERREUR_TYPE(Q, "integer", a1)
  finsi
  si type(a2) <> "nombre"
    PL_ERREUR_TYPE(Q, "integer", a2)
  finsi
  si a2 < 0
    PL_ERREUR_TYPE(Q, "not_less_than_zero", a2)
  finsi
  si a2 = 0
    retourner faux
  finsi
retourner PL_UNIFIER(Q, a1, a2 - 1)

fonction PLB_PLUS(Q, x)
  locale a1 = PL_D(x[1])
  locale a2 = PL_D(x[2])
  locale a3 = PL_D(x[3])
  si type(a1) = "nombre" et type(a2) = "nombre"
    retourner PL_UNIFIER(Q, a3, a1 + a2)
  finsi
  si type(a1) = "nombre" et type(a3) = "nombre"
    retourner PL_UNIFIER(Q, a2, a3 - a1)
  finsi
  si type(a2) = "nombre" et type(a3) = "nombre"
    retourner PL_UNIFIER(Q, a1, a3 - a2)
  finsi
  PL_INSTANCIATION(Q)
retourner faux

fonction PLB_RANDOM(Q, x)
retourner PL_UNIFIER(Q, x[1], {fl = aleatoire()})

fonction PLB_RANDOM_BETWEEN(Q, x)
  locale l = PL_ENTIER(Q, x[1])
  locale h = PL_ENTIER(Q, x[2])
  si h < l
    retourner faux
  finsi
retourner PL_UNIFIER(Q, x[3], l + entier(aleatoire() * (h - l + 1)))

&& --- atomes et textes ---------------------------------------------------------------------------

fonction PLB_ATOM_CODES(Q, x)
  locale t = PL_D(x[1])
  si non PL_EST_VAR(t)
    retourner PL_UNIFIER(Q, x[2], PL_CODES(PL_TEXTE_ATOMIQUE(Q, t)))
  finsi
  locale s = PL_TEXTE_LISTE(Q, x[2], vrai)
  si estnul(s)
    PL_INSTANCIATION(Q)
  finsi
retourner PL_UNIFIER(Q, t, s)

fonction PLB_ATOM_CHARS(Q, x)
  locale t = PL_D(x[1])
  si non PL_EST_VAR(t)
    retourner PL_UNIFIER(Q, x[2], PL_CHARS(PL_TEXTE_ATOMIQUE(Q, t)))
  finsi
  locale s = PL_TEXTE_LISTE(Q, x[2], faux)
  si estnul(s)
    PL_INSTANCIATION(Q)
  finsi
retourner PL_UNIFIER(Q, t, s)

fonction PLB_CHAR_CODE(Q, x)
  locale c = PL_D(x[1])
  si type(c) = "chaine"
    si longueur(c) <> 1
      PL_ERREUR_TYPE(Q, "character", c)
    finsi
    retourner PL_UNIFIER(Q, x[2], code(c))
  finsi
  locale k = PL_D(x[2])
  si PL_EST_VAR(k)
    PL_INSTANCIATION(Q)
  finsi
  si type(k) <> "nombre"
    PL_ERREUR_TYPE(Q, "integer", k)
  finsi
retourner PL_UNIFIER(Q, c, car(k))

fonction PLB_ATOM_LENGTH(Q, x)
  locale l = PL_D(x[2])
  si non PL_EST_VAR(l) et type(l) <> "nombre"
    PL_ERREUR_TYPE(Q, "integer", l)
  finsi
retourner PL_UNIFIER(Q, l, longueur(PL_TEXTE_ATOMIQUE(Q, x[1])))

fonction PL_NOMBRE_DE_LISTE(Q, liste, codes, cible)
  locale s = PL_TEXTE_LISTE(Q, liste, codes)
  si estnul(s)
    PL_INSTANCIATION(Q)
  finsi
  locale v = PL_LIRE_NOMBRE(Q, s)
  si estnul(v)
    PL_JETER(Q, PL_ERREUR_TERME(Q, PL_C1("syntax_error", "illegal_number")))
  finsi
retourner PL_UNIFIER(Q, cible, v)

fonction PLB_NUMBER_CODES(Q, x)
  locale t = PL_D(x[1])
  si non PL_EST_VAR(t) et PL_EST_VAR(PL_QUEUE(x[2]))
    si non PL_EST_NOMBRE(t)
      PL_ERREUR_TYPE(Q, "number", t)
    finsi
    retourner PL_UNIFIER(Q, x[2], PL_CODES(PL_ECRIRE(Q.P, t, {})))
  finsi
  si estnul(PL_TEXTE_LISTE(Q, x[2], vrai)) et non PL_EST_VAR(t)
    retourner PL_UNIFIER(Q, x[2], PL_CODES(PL_ECRIRE(Q.P, t, {})))
  finsi
retourner PL_NOMBRE_DE_LISTE(Q, x[2], vrai, t)

fonction PLB_NUMBER_CHARS(Q, x)
  locale t = PL_D(x[1])
  si non PL_EST_VAR(t) et PL_EST_VAR(PL_QUEUE(x[2]))
    si non PL_EST_NOMBRE(t)
      PL_ERREUR_TYPE(Q, "number", t)
    finsi
    retourner PL_UNIFIER(Q, x[2], PL_CHARS(PL_ECRIRE(Q.P, t, {})))
  finsi
retourner PL_NOMBRE_DE_LISTE(Q, x[2], faux, t)

fonction PLB_ATOM_NUMBER(Q, x)
  locale t = PL_D(x[1])
  si PL_EST_VAR(t)
    locale n = PL_D(x[2])
    si PL_EST_VAR(n)
      PL_INSTANCIATION(Q)
    finsi
    retourner PL_UNIFIER(Q, t, PL_ECRIRE(Q.P, n, {}))
  finsi
  locale v = PL_LIRE_NOMBRE(Q, PL_ATOME(Q, t))
  si estnul(v)
    retourner faux
  finsi
retourner PL_UNIFIER(Q, x[2], v)

fonction PLB_NUMBER_STRING(Q, x)
  locale s = PL_D(x[2])
  si non PL_EST_VAR(s)
    locale v = PL_LIRE_NOMBRE(Q, rogner(PL_TEXTE_DE(Q, s)))
    si estnul(v)
      PL_JETER(Q, PL_ERREUR_TERME(Q, PL_C1("syntax_error", "illegal_number")))
    finsi
    retourner PL_UNIFIER(Q, x[1], v)
  finsi
retourner PL_UNIFIER(Q, s, PL_ECRIRE(Q.P, PL_D(x[1]), {}))

fonction PLB_NAME(Q, x)
  locale t = PL_D(x[1])
  si non PL_EST_VAR(t)
    retourner PL_UNIFIER(Q, x[2], PL_CODES(PL_TEXTE_ATOMIQUE(Q, t)))
  finsi
  locale s = PL_TEXTE_LISTE(Q, x[2], vrai)
  si estnul(s)
    PL_INSTANCIATION(Q)
  finsi
  locale v = PL_LIRE_NOMBRE(Q, s)
  si non estnul(v)
    retourner PL_UNIFIER(Q, t, v)
  finsi
retourner PL_UNIFIER(Q, t, s)

fonction PLB_UPCASE(Q, x)
retourner PL_UNIFIER(Q, x[2], majuscule(PL_TEXTE_DE(Q, x[1])))

fonction PLB_DOWNCASE(Q, x)
retourner PL_UNIFIER(Q, x[2], minuscule(PL_TEXTE_DE(Q, x[1])))

fonction PLB_TERM_TO_ATOM(Q, x)
  locale t = PL_D(x[1])
  locale a1 = PL_D(x[2])
  si PL_EST_VAR(a1)
    retourner PL_UNIFIER(Q, a1, PL_ECRIRE(Q.P, t, {q = vrai}))
  finsi
  locale lu = PL_LIRE_TEXTE(Q.P, PL_TEXTE_DE(Q, a1))
retourner PL_UNIFIER(Q, t, lu.terme)

fonction PLB_ATOM_TO_TERM(Q, x)
  locale lu = PL_LIRE_TEXTE(Q.P, PL_TEXTE_DE(Q, x[1]))
  locale liaisons = {}
  pour i = 1 a #lu.vnoms
    inserer(liaisons, PL_C2("=", lu.vnoms[i].nom, lu.vnoms[i].var))
  suivant
retourner PL_UNIFIER(Q, x[2], lu.terme) et PL_UNIFIER(Q, x[3], PL_LISTE(liaisons, "[]"))

fonction PLB_ALC2(Q, x)
  locale el = PL_LISTE_EXIGEE(Q, x[1])
  locale r = {}
  pour i = 1 a #el
    inserer(r, PL_TEXTE_ATOMIQUE(Q, el[i]))
  suivant
retourner PL_UNIFIER(Q, x[2], joindre(r, ""))

fonction PLB_ALC3(Q, x)
  locale sep = PL_TEXTE_ATOMIQUE(Q, x[2])
  locale el = PL_ELEMENTS(x[1])
  locale complet = non estnul(el)
  si complet
    pour i = 1 a #el
      si PL_EST_VAR(PL_D(el[i]))
        complet = faux
      finsi
    suivant
  finsi
  si complet
    locale r = {}
    pour i = 1 a #el
      inserer(r, PL_TEXTE_ATOMIQUE(Q, el[i]))
    suivant
    retourner PL_UNIFIER(Q, x[3], joindre(r, sep))
  finsi
  && mode découpage : atomic_list_concat(L, '-', 'a-b-c')
  locale tout_ = PL_D(x[3])
  si PL_EST_VAR(tout_) ou sep = ""
    PL_INSTANCIATION(Q)
  finsi
  locale morceaux = decouper(PL_TEXTE_ATOMIQUE(Q, tout_), sep)
retourner PL_UNIFIER(Q, x[1], PL_LISTE(morceaux, "[]"))

fonction PLB_ATOM_STRING(Q, x)
  locale t = PL_D(x[1])
  si non PL_EST_VAR(t)
    retourner PL_UNIFIER(Q, x[2], PL_TEXTE_ATOMIQUE(Q, t))
  finsi
retourner PL_UNIFIER(Q, t, PL_TEXTE_DE(Q, x[2]))

fonction PLB_STRING_CODE(Q, x)
  locale i = PL_ENTIER(Q, x[1])
  locale s = PL_TEXTE_DE(Q, x[2])
  si i < 1 ou i > longueur(s)
    retourner faux
  finsi
retourner PL_UNIFIER(Q, x[3], code(souschaine(s, i, 1)))

fonction PLB_SPLIT_STRING(Q, x)
  && split_string(Texte, Séparateurs, Bourrage, Morceaux) : morceaux en atomes
  locale s = PL_TEXTE_DE(Q, x[1])
  locale seps = caracteres(PL_TEXTE_DE(Q, x[2]))
  locale pad = PL_TEXTE_DE(Q, x[3])
  locale morceaux = {}
  locale cour = ""
  pour chaque c dans caracteres(s)
    locale est_sep = faux
    pour i = 1 a #seps
      si seps[i] = c
        est_sep = vrai
      finsi
    suivant
    si est_sep
      inserer(morceaux, cour)
      cour = ""
    sinon
      cour = cour + c
    finsi
  suivant
  inserer(morceaux, cour)
  pour i = 1 a #morceaux
    morceaux[i] = PL_ROGNER_CARS(morceaux[i], pad)
  suivant
retourner PL_UNIFIER(Q, x[4], PL_LISTE(morceaux, "[]"))

fonction PL_ROGNER_CARS(s, pad)
  locale cs = caracteres(s)
  locale i : entier = 1
  locale j : entier = #cs
  tantque i <= j et position(cs[i], pad) > 0
    i = i + 1
  fintantque
  tantque j >= i et position(cs[j], pad) > 0
    j = j - 1
  fintantque
retourner joindre(PL_TRANCHE(cs, i, j), "")

fonction PLB_CHAR_TYPE(Q, x)
  locale c = PL_D(x[1])
  si PL_EST_VAR(c)
    PL_INSTANCIATION(Q)
  finsi
retourner PL_TYPE_CAR(Q, PL_TEXTE_ATOMIQUE(Q, c), x[2], faux)

fonction PLB_CODE_TYPE(Q, x)
  locale c = PL_D(x[1])
  si PL_EST_VAR(c)
    PL_INSTANCIATION(Q)
  finsi
  si type(c) = "nombre"
    retourner PL_TYPE_CAR(Q, car(c), x[2], vrai)
  finsi
retourner PL_TYPE_CAR(Q, PL_TEXTE_ATOMIQUE(Q, c), x[2], vrai)

fonction PL_TYPE_CAR(Q, c, t, codes)
  t = PL_D(t)
  locale nom = t
  locale arg = nul
  si PL_EST_COMP(t)
    nom = t.f
    arg = t.a[1]
  finsi
  locale lettre = majuscule(c) <> minuscule(c)
  locale chiffre = PL_CHIFFRE(c)
  faire cas
  cas nom = "alpha"
    retourner lettre ou chiffre ou c = "_"
  cas nom = "alnum"
    retourner lettre ou chiffre
  cas nom = "csym"
    retourner lettre ou chiffre ou c = "_"
  cas nom = "csymf"
    retourner lettre ou c = "_"
  cas nom = "digit"
    si non chiffre
      retourner faux
    finsi
    si non estnul(arg)
      retourner PL_UNIFIER(Q, arg, nombre(c))
    finsi
    retourner vrai
  cas nom = "space" ou nom = "white"
    retourner PL_BLANC(c)
  cas nom = "end_of_line"
    retourner c = car(10) ou c = car(13)
  cas nom = "punct"
    retourner non lettre et non chiffre et non PL_BLANC(c) et code(c) > 32 et code(c) <> 127
  cas nom = "graph"
    retourner non PL_BLANC(c) et code(c) > 32 et code(c) <> 127
  cas nom = "upper"
    si estnul(arg)
      retourner lettre et c = majuscule(c)
    finsi
    si non (lettre et c = majuscule(c))
      retourner faux
    finsi
    retourner PL_UNIFIER(Q, arg, sisinon(codes, code(minuscule(c)), minuscule(c)))
  cas nom = "lower"
    si estnul(arg)
      retourner lettre et c = minuscule(c)
    finsi
    si non (lettre et c = minuscule(c))
      retourner faux
    finsi
    retourner PL_UNIFIER(Q, arg, sisinon(codes, code(majuscule(c)), majuscule(c)))
  cas nom = "to_lower"
    retourner PL_UNIFIER(Q, arg, sisinon(codes, code(minuscule(c)), minuscule(c)))
  cas nom = "to_upper"
    retourner PL_UNIFIER(Q, arg, sisinon(codes, code(majuscule(c)), majuscule(c)))
  fincas
retourner faux

&& --- entrées-sorties -----------------------------------------------------------------------------

fonction PLB_WRITE(Q, x)
  PL_ECRIT(Q, PL_ECRIRE(Q.P, x[1], {nv = vrai}))
retourner vrai

fonction PLB_PRINT(Q, x)
  PL_ECRIT(Q, PL_ECRIRE(Q.P, x[1], {q = vrai, nv = vrai}))
retourner vrai

fonction PLB_WRITELN(Q, x)
  PL_ECRIT(Q, PL_ECRIRE(Q.P, x[1], {nv = vrai}) + car(10))
retourner vrai

fonction PLB_WRITEQ(Q, x)
  PL_ECRIT(Q, PL_ECRIRE(Q.P, x[1], {q = vrai, nv = vrai}))
retourner vrai

fonction PLB_WRITE_CANONICAL(Q, x)
  PL_ECRIT(Q, PL_ECRIRE(Q.P, x[1], {q = vrai, ignops = vrai}))
retourner vrai

fonction PL_OPTIONS_ECRITURE(Q, opts)
  locale o = {}
  pour chaque t dans PL_LISTE_EXIGEE(Q, opts)
    t = PL_D(t)
    si PL_EST_COMP(t) et #t.a = 1
      locale v = PL_D(t.a[1]) = "true"
      faire cas
      cas t.f = "quoted"
        o.q = v
      cas t.f = "ignore_ops"
        o.ignops = v
      cas t.f = "numbervars"
        o.nv = v
      fincas
    finsi
  suivant
retourner o

fonction PLB_WRITE_TERM(Q, x)
  PL_ECRIT(Q, PL_ECRIRE(Q.P, x[1], PL_OPTIONS_ECRITURE(Q, x[2])))
retourner vrai

fonction PLB_WRITE_TERM3(Q, x)
  PL_ECRIT(Q, PL_ECRIRE(Q.P, x[2], PL_OPTIONS_ECRITURE(Q, x[3])))
retourner vrai

fonction PLB_NL(Q, x)
  PL_ECRIT(Q, car(10))
retourner vrai

fonction PLB_TAB(Q, x)
  locale n = PL_VALNUM(PL_EVAL(Q, x[1]))
  PL_ECRIT(Q, repliquer(" ", n))
retourner vrai

fonction PLB_PUT_CHAR(Q, x)
  PL_ECRIT(Q, PL_ATOME(Q, x[1]))
retourner vrai

fonction PLB_WRITE2(Q, x)
retourner PLB_WRITE(Q, {x[2]})

fonction PLB_WRITELN2(Q, x)
retourner PLB_WRITELN(Q, {x[2]})

fonction PLB_WRITEQ2(Q, x)
retourner PLB_WRITEQ(Q, {x[2]})

fonction PLB_NL1(Q, x)
retourner PLB_NL(Q, {})

fonction PLB_TAB2(Q, x)
retourner PLB_TAB(Q, {x[2]})

fonction PLB_PUT_CHAR2(Q, x)
retourner PLB_PUT_CHAR(Q, {x[2]})

fonction PLB_FORMAT1(Q, x)
  PL_ECRIT(Q, PL_FORMAT(Q, x[1], "[]"))
retourner vrai

fonction PLB_FORMAT2(Q, x)
  PL_ECRIT(Q, PL_FORMAT(Q, x[1], x[2]))
retourner vrai

fonction PLB_FORMAT3(Q, x)
  && format(atom(A), F, Args), format(codes(C), ...), ou un flux (user_output...)
  locale dest = PL_D(x[1])
  locale txt = PL_FORMAT(Q, x[2], x[3])
  si PL_EST_COMP(dest) et #dest.a = 1
    faire cas
    cas dest.f = "atom" ou dest.f = "string"
      retourner PL_UNIFIER(Q, dest.a[1], txt)
    cas dest.f = "codes"
      retourner PL_UNIFIER(Q, dest.a[1], PL_CODES(txt))
    cas dest.f = "chars"
      retourner PL_UNIFIER(Q, dest.a[1], PL_CHARS(txt))
    fincas
  finsi
  PL_ECRIT(Q, txt)
retourner vrai

fonction PLB_PRINT_MESSAGE(Q, x)
  locale genre = PL_D(x[1])
  si genre = "silent" ou genre = "informational"
    retourner vrai
  finsi
  PL_ECRIT(Q, PL_ECRIRE(Q.P, genre, {}) + " : " + PL_ECRIRE(Q.P, x[2], {q = vrai, nv = vrai}) + car(10))
retourner vrai

fonction PL_TEXTE_CLAUSE(P, tete, corps)
  && clause écrite comme portray_clause/1 (variables nommées A, B...)
  locale Q = PL_REQUETE(P, "true")
  locale t = PL_COPIER(P, {f = ":-", a = {tete, corps}}, nul)
  locale n : entier = 0
  pour chaque v dans PL_VARIABLES(t)
    v.b = {f = "$VAR", a = {n}}
    n = n + 1
  suivant
  locale o = {q = vrai, nv = vrai, esp = vrai}
  locale c = PL_D(t.a[2])
  locale txt = PL_ECRIRE(P, t.a[1], o)
  si type(c) = "chaine" et c = "true"
    retourner txt + "." + car(10)
  finsi
  locale buts = {}
  tantque PL_EST_COMP(c) et c.f = "," et #c.a = 2
    inserer(buts, c.a[1])
    c = PL_D(c.a[2])
  fintantque
  inserer(buts, c)
  locale lignes = {}
  locale o2 = {q = vrai, nv = vrai, prio = 999, esp = vrai}
  pour i = 1 a #buts
    inserer(lignes, "    " + PL_ECRIRE(P, buts[i], o2))
  suivant
retourner txt + " :-" + car(10) + joindre(lignes, "," + car(10)) + "." + car(10)

fonction PLB_PORTRAY_CLAUSE(Q, x)
  locale t = PL_D(x[1])
  si PL_EST_COMP(t) et t.f = ":-" et #t.a = 2
    PL_ECRIT(Q, PL_TEXTE_CLAUSE(Q.P, t.a[1], t.a[2]))
  sinon
    PL_ECRIT(Q, PL_TEXTE_CLAUSE(Q.P, t, "true"))
  finsi
retourner vrai

procedure PL_LISTER(Q, pr)
  locale P = Q.P
  si pr.dyn
    PL_ECRIT(Q, ":- dynamic " + PL_ATOME_TEXTE(pr.nom, vrai) + "/" + chaine(pr.ar) + "." + car(10) + car(10))
  finsi
  pour i = 1 a #pr.clauses
    locale cl = pr.clauses[i]
    si estnul(cl.mort)
      locale d = PL_DECOMPILER(P, cl)
      PL_ECRIT(Q, PL_TEXTE_CLAUSE(P, d.tete, d.corps))
    finsi
  suivant
  PL_ECRIT(Q, car(10))
retourner

fonction PLB_LISTING(Q, x)
  locale s = PL_D(x[1])
  locale nom = s
  locale ar = nul
  si PL_EST_COMP(s) et s.f = "/" et #s.a = 2
    nom = PL_D(s.a[1])
    ar = PL_D(s.a[2])
  finsi
  pour chaque ck, pr dans Q.P.preds
    si pr.nom = nom et (estnul(ar) ou PL_EST_VAR(ar) ou pr.ar = ar)
      PL_LISTER(Q, pr)
    finsi
  suivant
retourner vrai

fonction PLB_LISTING0(Q, x)
  pour chaque ck, pr dans Q.P.preds
    si non pr.sys
      PL_LISTER(Q, pr)
    finsi
  suivant
retourner vrai

fonction PLB_READ(Q, x)
retourner PL_LIRE_ENTREE(Q, x[1], nul)

fonction PLB_READ_TERM(Q, x)
retourner PL_LIRE_ENTREE(Q, x[1], x[2])

fonction PL_LIRE_ENTREE(Q, cible, opts)
  && terme suivant du texte d'entrée (p:entree(texte)) ; end_of_file à la fin
  locale P = Q.P
  si estnul(P.entree)
    retourner PL_UNIFIER(Q, cible, "end_of_file")
  finsi
  locale t = PL_LIRE_CLAUSE(P.entree)
  si estnul(t)
    retourner PL_UNIFIER(Q, cible, "end_of_file")
  finsi
  si non estnul(opts)
    pour chaque o dans PL_LISTE_EXIGEE(Q, opts)
      o = PL_D(o)
      si PL_EST_COMP(o) et o.f = "variable_names" et #o.a = 1
        locale l = {}
        pour i = 1 a #P.entree.vnoms
          inserer(l, PL_C2("=", P.entree.vnoms[i].nom, P.entree.vnoms[i].var))
        suivant
        si non PL_UNIFIER(Q, o.a[1], PL_LISTE(l, "[]"))
          retourner faux
        finsi
      finsi
    suivant
  finsi
retourner PL_UNIFIER(Q, cible, t)

&& --- base de clauses ---------------------------------------------------------------------------------

fonction PLB_ASSERTZ(Q, x)
  PL_AJOUTER(Q, PL_COPIER(Q.P, x[1], nul), faux, nul)
  PL_MARQUER_DYNAMIQUE(Q, x[1])
retourner vrai

fonction PLB_ASSERTA(Q, x)
  PL_AJOUTER(Q, PL_COPIER(Q.P, x[1], nul), vrai, nul)
  PL_MARQUER_DYNAMIQUE(Q, x[1])
retourner vrai

procedure PL_MARQUER_DYNAMIQUE(Q, c)
  c = PL_D(c)
  si PL_EST_COMP(c) et c.f = ":-" et #c.a = 2
    c = PL_D(c.a[1])
  finsi
  locale na = PL_NOM(c)
  PL_PREDICAT(Q.P, na[1], na[2], vrai).dyn = vrai
retourner

fonction PL_TETE_CORPS(Q, c)
  && C ou (T :- B) -> {tete, corps}
  c = PL_D(c)
  si PL_EST_VAR(c)
    PL_INSTANCIATION(Q)
  finsi
  si PL_EST_COMP(c) et c.f = ":-" et #c.a = 2
    locale t = PL_D(c.a[1])
    si PL_EST_VAR(t)
      PL_INSTANCIATION(Q)
    finsi
    si non PL_EST_APPELABLE(t)
      PL_ERREUR_TYPE(Q, "callable", t)
    finsi
    retourner {tete = t, corps = c.a[2]}
  finsi
  si non PL_EST_APPELABLE(c)
    PL_ERREUR_TYPE(Q, "callable", c)
  finsi
retourner {tete = c, corps = "true"}

fonction PL_PRED_ACCES(Q, tete, creer)
  && prédicat de la base pour une tête ; erreur de permission pour un prédéfini
  locale na = PL_NOM(tete)
  locale ck = na[1] + "/" + chaine(na[2])
  si PL_EST_PREDEFINI(ck)
    PL_ERREUR_PERMISSION(Q, "access", "private_procedure", PL_C2("/", na[1], na[2]))
  finsi
retourner PL_PREDICAT(Q.P, na[1], na[2], creer)

fonction PLB_RETRACTALL(Q, x)
  locale tete = PL_D(x[1])
  si PL_EST_VAR(tete)
    PL_INSTANCIATION(Q)
  finsi
  si non PL_EST_APPELABLE(tete)
    PL_ERREUR_TYPE(Q, "callable", tete)
  finsi
  locale pr = PL_PRED_ACCES(Q, tete, vrai)
  si pr.sys
    PL_ERREUR_PERMISSION(Q, "modify", "static_procedure", PL_C2("/", pr.nom, pr.ar))
  finsi
  pr.dyn = vrai
  locale cls = pr.clauses
  pour i = 1 a #cls
    si estnul(cls[i].mort)
      locale d = PL_DECOMPILER(Q.P, cls[i])
      si PL_ESSAI_UNIF(Q, tete, d.tete)
        PL_TUER(Q.P, pr, cls[i])
      finsi
    finsi
  suivant
retourner vrai

fonction PLB_ABOLISH(Q, x)
  locale s = PL_D(x[1])
  si non (PL_EST_COMP(s) et s.f = "/" et #s.a = 2)
    PL_ERREUR_TYPE(Q, "predicate_indicator", s)
  finsi
  locale nom = PL_ATOME(Q, s.a[1])
  locale ar = PL_ENTIER(Q, s.a[2])
  locale ck = nom + "/" + chaine(ar)
  si PL_EST_PREDEFINI(ck)
    PL_ERREUR_PERMISSION(Q, "modify", "static_procedure", s)
  finsi
  locale pr = Q.P.preds[ck]
  si non estnul(pr)
    si pr.sys
      PL_ERREUR_PERMISSION(Q, "modify", "static_procedure", s)
    finsi
    Q.P.preds[ck] = nul
  finsi
retourner vrai

fonction PLB_DYNAMIC(Q, x)
  locale pile = {x[1]}
  tantque #pile > 0
    locale s = PL_D(pile[#pile])
    retirer de pile position #pile
    si PL_EST_COMP(s) et (s.f = "," ou s.f = ".") et #s.a = 2
      inserer(pile, s.a[2])
      inserer(pile, s.a[1])
    sinonsi PL_EST_COMP(s) et s.f = "/" et #s.a = 2
      locale nom = PL_ATOME(Q, s.a[1])
      locale ar = PL_ENTIER(Q, s.a[2])
      si PL_EST_PREDEFINI(nom + "/" + chaine(ar))
        PL_ERREUR_PERMISSION(Q, "modify", "static_procedure", s)
      finsi
      locale pr = PL_PREDICAT(Q.P, nom, ar, vrai)
      si pr.sys
        pr.sys = faux
        pr.clauses = {}
      finsi
      pr.dyn = vrai
    sinonsi non (type(s) = "chaine" et s = "[]")
      PL_ERREUR_TYPE(Q, "predicate_indicator", s)
    finsi
  fintantque
retourner vrai

fonction PLB_CONSULT(Q, x)
  locale s = PL_D(x[1])
  si PL_EST_COMP(s) et s.f = "library"
    retourner vrai
  finsi
  locale liste = PL_ELEMENTS(s)
  si estnul(liste)
    liste = {s}
  finsi
  pour i = 1 a #liste
    locale nom = PL_TEXTE_ATOMIQUE(Q, liste[i])
    locale chemin = nom
    si non fichier.existe(chemin) et fichier.existe(nom + ".pl")
      chemin = nom + ".pl"
    finsi
    si non fichier.existe(chemin) et non estnul(Q.P.dossier)
      chemin = fichier.joindre(Q.P.dossier, nom)
      si non fichier.existe(chemin)
        chemin = chemin + ".pl"
      finsi
    finsi
    si non fichier.existe(chemin)
      PL_ERREUR_EXISTENCE(Q, "source_sink", liste[i])
    finsi
    PL_CHARGER(Q.P, fichier.lire(chemin), fichier.absolu(chemin), faux)
  suivant
retourner vrai

fonction PLB_SET_FLAG(Q, x)
  locale f = PL_ATOME(Q, x[1])
  locale v = PL_D(x[2])
  si PL_EST_VAR(v)
    PL_INSTANCIATION(Q)
  finsi
  si f = "double_quotes" et v = "string"
    v = "codes"
  finsi
  Q.P.drapeaux[f] = v
retourner vrai

fonction PLB_OP(Q, x)
  locale pr = PL_ENTIER(Q, x[1])
  locale t = PL_ATOME(Q, x[2])
  si pr < 0 ou pr > 1200
    PL_ERREUR_DOMAINE(Q, "operator_priority", pr)
  finsi
  locale genres = {"xfx", "xfy", "yfx", "fy", "fx", "xf", "yf"}
  locale ok = faux
  pour i = 1 a #genres
    si genres[i] = t
      ok = vrai
    finsi
  suivant
  si non ok
    PL_ERREUR_DOMAINE(Q, "operator_specifier", t)
  finsi
  locale noms = PL_ELEMENTS(x[3])
  si estnul(noms)
    noms = {x[3]}
  finsi
  pour i = 1 a #noms
    locale nom = PL_ATOME(Q, noms[i])
    si nom = ","
      PL_ERREUR_PERMISSION(Q, "modify", "operator", ",")
    finsi
    PL_DEFINIR_OP(Q.P, pr, t, nom)
  suivant
retourner vrai

procedure PL_DEFINIR_OP(P, pr, t, nom)
  locale o = P.ops[nom]
  si estnul(o)
    o = {}
    P.ops[nom] = o
  finsi
  locale def = nul
  si pr > 0
    def = {pr = pr, t = t}
  finsi
  si t = "xfx" ou t = "xfy" ou t = "yfx"
    o.inf = def
  sinonsi t = "fy" ou t = "fx"
    o.pre = def
  sinon
    o.post = def
  finsi
retourner

fonction PLB_STATISTICS(Q, x)
  locale k = PL_ATOME(Q, x[1])
  locale P = Q.P
  locale ms = entier(systeme.horloge() * 1000)
  faire cas
  cas k = "runtime" ou k = "process_cputime" ou k = "walltime" ou k = "real_time"
    locale ecart = ms - P.dernier_ms
    P.dernier_ms = ms
    retourner PL_UNIFIER(Q, x[2], PL_LISTE({ms, ecart}, "[]"))
  cas k = "cputime"
    retourner PL_UNIFIER(Q, x[2], {fl = systeme.horloge()})
  cas k = "inferences"
    retourner PL_UNIFIER(Q, x[2], P.inferences)
  fincas
  PL_ERREUR_DOMAINE(Q, "statistics_key", k)
retourner faux

fonction PLB_GET_TIME(Q, x)
retourner PL_UNIFIER(Q, x[1], {fl = systeme.temps() * 1.0})

fonction PLB_SETVAL(Q, x)
  Q.P.globales[PL_ATOME(Q, x[1])] = PL_COPIER(Q.P, x[2], nul)
retourner vrai

fonction PLB_GETVAL(Q, x)
  locale nom = PL_ATOME(Q, x[1])
  locale v = Q.P.globales[nom]
  si estnul(v)
    PL_ERREUR_EXISTENCE(Q, "variable", nom)
  finsi
retourner PL_UNIFIER(Q, x[2], v)

&& --- tris (fusion, stable) ------------------------------------------------------------------------

fonction PL_TRIER(l, cle_, ordre, garder)
  && l : liste Lexis+ de termes ; cle_ : 0 (terme) ou rang d'argument ;
  && ordre : 1 croissant, -1 décroissant ; garder : faux pour supprimer les doublons
  locale n : entier = #l
  locale src = {}
  pour i = 1 a n
    inserer(src, l[i])
  suivant
  locale larg : entier = 1
  tantque larg < n
    locale dst = {}
    locale i = 1
    tantque i <= n
      locale m : entier = sisinon(i + larg - 1 < n, i + larg - 1, n)
      locale j : entier = m + 1
      locale fin_: entier = sisinon(i + 2 * larg - 1 < n, i + 2 * larg - 1, n)
      locale pr : entier = i
      locale q : entier = j
      tantque pr <= m ou q <= fin_
        si pr > m
          inserer(dst, src[q])
          q = q + 1
        sinonsi q > fin_
          inserer(dst, src[pr])
          pr = pr + 1
        sinonsi PL_CMP_CLE(src[q], src[pr], cle_) * ordre < 0
          inserer(dst, src[q])
          q = q + 1
        sinon
          inserer(dst, src[pr])
          pr = pr + 1
        finsi
      fintantque
      i = fin_ + 1
    fintantque
    src = dst
    larg = larg * 2
  fintantque
  si garder
    retourner src
  finsi
  locale r = {}
  pour i = 1 a #src
    si #r = 0 ou PL_CMP_CLE(r[#r], src[i], cle_) <> 0
      inserer(r, src[i])
    finsi
  suivant
retourner r

fonction PL_CMP_CLE(x, y, cle_)
  si cle_ = 0
    retourner PL_COMPARER(x, y)
  finsi
retourner PL_COMPARER(PL_D(x).a[cle_], PL_D(y).a[cle_])

fonction PLB_MSORT(Q, x)
retourner PL_UNIFIER(Q, x[2], PL_LISTE(PL_TRIER(PL_LISTE_EXIGEE(Q, x[1]), 0, 1, vrai), "[]"))

fonction PLB_SORT(Q, x)
retourner PL_UNIFIER(Q, x[2], PL_LISTE(PL_TRIER(PL_LISTE_EXIGEE(Q, x[1]), 0, 1, faux), "[]"))

fonction PLB_SORT4(Q, x)
  locale k = PL_ENTIER(Q, x[1])
  locale o = PL_ATOME(Q, x[2])
  locale el = PL_LISTE_EXIGEE(Q, x[3])
  si k > 0
    pour i = 1 a #el
      locale t = PL_D(el[i])
      si non PL_EST_COMP(t) ou #t.a < k
        PL_ERREUR_TYPE(Q, "compound", t)
      finsi
    suivant
  finsi
  locale ordre : entier = 1
  locale garder = vrai
  faire cas
  cas o = "@<"
    garder = faux
  cas o = "@>"
    ordre = -1
    garder = faux
  cas o = "@>="
    ordre = -1
  cas o = "@=<"
    ordre = 1
  autrement
    PL_ERREUR_DOMAINE(Q, "order", o)
  fincas
retourner PL_UNIFIER(Q, x[4], PL_LISTE(PL_TRIER(el, k, ordre, garder), "[]"))

fonction PLB_KEYSORT(Q, x)
  locale el = PL_LISTE_EXIGEE(Q, x[1])
  pour i = 1 a #el
    locale t = PL_D(el[i])
    si PL_EST_VAR(t)
      PL_INSTANCIATION(Q)
    finsi
    si non (PL_EST_COMP(t) et t.f = "-" et #t.a = 2)
      PL_ERREUR_TYPE(Q, "pair", t)
    finsi
  suivant
retourner PL_UNIFIER(Q, x[2], PL_LISTE(PL_TRIER(el, 1, 1, vrai), "[]"))

&& --- bagof / setof -------------------------------------------------------------------------------

fonction PLB_BAGOF_PREP(Q, x)
  && '$bagof_prep'(Gabarit, But, Témoin, ButNu) : retire les V^ et calcule le témoin
  && (variables libres du but absentes du gabarit et des V^)
  locale but = PL_D(x[2])
  locale exclues = {}
  pour chaque v dans PL_VARIABLES(x[1])
    exclues[v.id] = vrai
  suivant
  tantque PL_EST_COMP(but) et but.f = "^" et #but.a = 2
    pour chaque v dans PL_VARIABLES(but.a[1])
      exclues[v.id] = vrai
    suivant
    but = PL_D(but.a[2])
  fintantque
  locale libres = {}
  pour chaque v dans PL_VARIABLES(but)
    si exclues[v.id] <> vrai
      inserer(libres, v)
    finsi
  suivant
  locale temoin = "[]"
  si #libres > 0
    temoin = {f = "w", a = libres}
  finsi
retourner PL_UNIFIER(Q, x[3], temoin) et PL_UNIFIER(Q, x[4], but)

fonction PL_VARIANTES(x, y)
  && x et y sont-ils des variantes (égaux à un renommage près) ?
  locale m1 = {}
  locale m2 = {}
  locale sx = {x}
  locale sy = {y}
  tantque #sx > 0
    locale a1 = PL_D(sx[#sx])
    locale b1 = PL_D(sy[#sy])
    retirer de sx position #sx
    retirer de sy position #sy
    si PL_EST_VAR(a1) ou PL_EST_VAR(b1)
      si non (PL_EST_VAR(a1) et PL_EST_VAR(b1))
        retourner faux
      finsi
      si estnul(m1[a1.id]) et estnul(m2[b1.id])
        m1[a1.id] = b1.id
        m2[b1.id] = a1.id
      sinonsi m1[a1.id] <> b1.id
        retourner faux
      finsi
    sinonsi PL_EST_COMP(a1)
      si non PL_EST_COMP(b1) ou a1.f <> b1.f ou #a1.a <> #b1.a
        retourner faux
      finsi
      pour i = 1 a #a1.a
        inserer(sx, a1.a[i])
        inserer(sy, b1.a[i])
      suivant
    sinonsi PL_COMPARER(a1, b1) <> 0
      retourner faux
    finsi
  fintantque
retourner vrai

fonction PLN_BAGOF_GROUPES(Q, x, etat)
  && '$bagof_groupes'(Paires, Témoin, Liste) : une solution par valeur du témoin
  si estnul(etat)
    locale paires = PL_ELEMENTS(x[1])
    locale groupes = {}
    pour i = 1 a #paires
      locale pr = PL_D(paires[i])
      locale w = pr.a[1]
      locale trouve_ = nul
      pour j = 1 a #groupes
        si PL_VARIANTES(groupes[j].w, w)
          trouve_ = groupes[j]
          sortir
        finsi
      suivant
      si estnul(trouve_)
        trouve_ = {w = w, el = {}}
        inserer(groupes, trouve_)
      finsi
      && les variables du témoin sont reliées à celles du groupe
      PL_UNIFIER(Q, trouve_.w, w)
      inserer(trouve_.el, pr.a[2])
    suivant
    && groupes dans l'ordre standard des témoins
    locale ordonnes = PL_TRIER_GROUPES(groupes)
    etat = {g = ordonnes, i = 0}
  finsi
  tantque vrai
    etat.i = etat.i + 1
    si etat.i > #etat.g
      retourner nul
    finsi
    si etat.i > 1
      PL_ND_DEFAIRE(Q)
    finsi
    locale gr = etat.g[etat.i]
    si PL_UNIFIER(Q, x[2], gr.w) et PL_UNIFIER(Q, x[3], PL_LISTE(gr.el, "[]"))
      retourner {g = etat.g, i = etat.i, der = etat.i = #etat.g}
    finsi
    PL_ND_DEFAIRE(Q)
  fintantque
retourner nul

fonction PL_TRIER_GROUPES(groupes)
  && tri par insertion (peu de groupes en général), stable
  locale r = {}
  pour i = 1 a #groupes
    locale g = groupes[i]
    locale k : entier = #r + 1
    tantque k > 1 et PL_COMPARER(r[k - 1].w, g.w) > 0
      k = k - 1
    fintantque
    inserer(r, g)
    pour j = #r a k + 1 pas -1
      r[j] = r[j - 1]
    suivant
    r[k] = g
  suivant
retourner r

&& --- DCG -----------------------------------------------------------------------------------------

fonction PL_DCG_REGLE(Q, tete, corps)
  locale P = Q.P
  locale S0 = PL_VAR(P)
  locale S = PL_VAR(P)
  tete = PL_D(tete)
  locale repousse = nul
  si PL_EST_COMP(tete) et tete.f = "," et #tete.a = 2
    repousse = tete.a[2]
    tete = PL_D(tete.a[1])
  finsi
  si non PL_EST_APPELABLE(tete)
    PL_ERREUR_TYPE(Q, "callable", tete)
  finsi
  locale nt = PL_AJOUTER_ARGS(Q, tete, {S0, S})
  si estnul(repousse)
    retourner {f = ":-", a = {nt, PL_DCG_CORPS(Q, corps, S0, S)}}
  finsi
  locale mid = PL_VAR(P)
  locale b1 = PL_DCG_CORPS(Q, corps, S0, mid)
  locale b2 = PL_DCG_CORPS(Q, repousse, S, mid)
retourner {f = ":-", a = {nt, {f = ",", a = {b1, b2}}}}

fonction PL_DCG_CORPS(Q, b, S0, S)
  locale P = Q.P
  b = PL_D(b)
  si PL_EST_VAR(b)
    retourner {f = "phrase", a = {b, S0, S}}
  finsi
  si PL_EST_COMP(b) et b.f = "," et #b.a = 2
    && suite de non-terminaux : traitée en boucle
    locale items = {}
    locale c = b
    tantque PL_EST_COMP(c) et c.f = "," et #c.a = 2
      inserer(items, c.a[1])
      c = PL_D(c.a[2])
    fintantque
    inserer(items, c)
    locale cour = S0
    locale buts = {}
    pour i = 1 a #items
      locale suiv = sisinon(i = #items, S, PL_VAR(P))
      inserer(buts, PL_DCG_CORPS(Q, items[i], cour, suiv))
      cour = suiv
    suivant
    locale r = buts[#buts]
    pour i = #buts - 1 a 1 pas -1
      r = {f = ",", a = {buts[i], r}}
    suivant
    retourner r
  finsi
  si PL_EST_COMP(b) et (b.f = ";" ou b.f = "|") et #b.a = 2
    retourner {f = ";", a = {PL_DCG_CORPS(Q, b.a[1], S0, S), PL_DCG_CORPS(Q, b.a[2], S0, S)}}
  finsi
  si PL_EST_COMP(b) et b.f = "->" et #b.a = 2
    locale mid = PL_VAR(P)
    retourner {f = "->", a = {PL_DCG_CORPS(Q, b.a[1], S0, mid), PL_DCG_CORPS(Q, b.a[2], mid, S)}}
  finsi
  si PL_EST_COMP(b) et b.f = car(92) + "+" et #b.a = 1
    retourner {f = ",", a = {{f = car(92) + "+", a = {PL_DCG_CORPS(Q, b.a[1], S0, PL_VAR(P))}}, {f = "=", a = {S0, S}}}}
  finsi
  si type(b) = "chaine" et b = "!"
    retourner {f = ",", a = {"!", {f = "=", a = {S0, S}}}}
  finsi
  si type(b) = "chaine" et b = "[]"
    retourner {f = "=", a = {S0, S}}
  finsi
  si PL_EST_COMP(b) et b.f = "{}" et #b.a = 1
    retourner {f = ",", a = {b.a[1], {f = "=", a = {S0, S}}}}
  finsi
  si PL_EST_COMP(b) et b.f = "." et #b.a = 2
    && terminaux : S0 = [a, b | S]
    locale el = PL_ELEMENTS(b)
    si estnul(el)
      PL_ERREUR_TYPE(Q, "list", b)
    finsi
    retourner {f = "=", a = {S0, PL_LISTE(el, S)}}
  finsi
  si PL_EST_COMP(b) et b.f = "call"
    locale extra = {}
    pour i = 2 a #b.a
      inserer(extra, b.a[i])
    suivant
    inserer(extra, S0)
    inserer(extra, S)
    locale l = {b.a[1]}
    pour i = 1 a #extra
      inserer(l, extra[i])
    suivant
    retourner {f = "call", a = l}
  finsi
  si non PL_EST_APPELABLE(b)
    PL_ERREUR_TYPE(Q, "callable", b)
  finsi
retourner PL_AJOUTER_ARGS(Q, b, {S0, S})

fonction PLB_DCG_CORPS(Q, x)
retourner PL_UNIFIER(Q, x[4], PL_DCG_CORPS(Q, x[1], x[2], x[3]))

&& --- non déterministes ------------------------------------------------------------------------------

fonction PLN_BETWEEN(Q, x, etat)
  si estnul(etat)
    locale l = PL_ENTIER(Q, x[1])
    locale h = PL_D(x[2])
    si type(h) = "chaine" et (h = "inf" ou h = "infinite")
      h = 1e300
    sinon
      h = PL_ENTIER(Q, h)
    finsi
    locale v = PL_D(x[3])
    si non PL_EST_VAR(v)
      si type(v) <> "nombre"
        PL_ERREUR_TYPE(Q, "integer", v)
      finsi
      si v >= l et v <= h
        retourner {der = vrai}
      finsi
      retourner nul
    finsi
    si l > h
      retourner nul
    finsi
    etat = {i = l, h = h}
  sinon
    etat = {i = etat.i + 1, h = etat.h}
  finsi
  PL_UNIFIER(Q, x[3], etat.i)
  etat.der = etat.i >= etat.h
retourner etat

fonction PLN_LENGTH(Q, x, etat)
  locale P = Q.P
  si estnul(etat)
    locale n = PL_D(x[2])
    si non PL_EST_VAR(n) et type(n) <> "nombre"
      PL_ERREUR_TYPE(Q, "integer", n)
    finsi
    si type(n) = "nombre" et n < 0
      PL_ERREUR_DOMAINE(Q, "not_less_than_zero", n)
    finsi
    && préfixe connu de la liste
    locale k : entier = 0
    locale t = PL_D(x[1])
    tantque PL_EST_COMP(t) et t.f = "." et #t.a = 2
      k = k + 1
      t = PL_D(t.a[2])
    fintantque
    si type(t) = "chaine" et t = "[]"
      si PL_UNIFIER(Q, n, k)
        retourner {der = vrai}
      finsi
      retourner nul
    finsi
    si non PL_EST_VAR(t)
      retourner nul
    finsi
    si type(n) = "nombre"
      si n < k
        retourner nul
      finsi
      locale vs = {}
      pour i = 1 a n - k
        inserer(vs, PL_VAR(P))
      suivant
      si PL_UNIFIER(Q, t, PL_LISTE(vs, "[]"))
        retourner {der = vrai}
      finsi
      retourner nul
    finsi
    etat = {k = k, queue = t, i = 0}
  sinon
    etat = {k = etat.k, queue = etat.queue, i = etat.i + 1}
  finsi
  locale vs = {}
  pour i = 1 a etat.i
    inserer(vs, PL_VAR(P))
  suivant
  PL_UNIFIER(Q, etat.queue, PL_LISTE(vs, "[]"))
  PL_UNIFIER(Q, x[2], etat.k + etat.i)
retourner etat

fonction PLN_ATOM_CONCAT(Q, x, etat)
  si estnul(etat)
    locale a1 = PL_D(x[1])
    locale a2 = PL_D(x[2])
    si non PL_EST_VAR(a1) et non PL_EST_VAR(a2)
      si PL_UNIFIER(Q, x[3], PL_TEXTE_ATOMIQUE(Q, a1) + PL_TEXTE_ATOMIQUE(Q, a2))
        retourner {der = vrai}
      finsi
      retourner nul
    finsi
    locale tout_ = PL_D(x[3])
    si PL_EST_VAR(tout_)
      PL_INSTANCIATION(Q)
    finsi
    etat = {cs = caracteres(PL_TEXTE_ATOMIQUE(Q, tout_)), i = -1}
  finsi
  tantque vrai
    etat.i = etat.i + 1
    si etat.i > #etat.cs
      retourner nul
    finsi
    PL_ND_DEFAIRE(Q)
    locale g = joindre(PL_TRANCHE(etat.cs, 1, etat.i), "")
    locale d = joindre(PL_TRANCHE(etat.cs, etat.i + 1, #etat.cs), "")
    si PL_UNIFIER(Q, x[1], g) et PL_UNIFIER(Q, x[2], d)
      retourner {cs = etat.cs, i = etat.i, der = etat.i = #etat.cs}
    finsi
  fintantque
retourner nul

fonction PLN_SUB_ATOM(Q, x, etat)
  && sub_atom(Atome, Avant, Longueur, Après, Sous)
  si estnul(etat)
    locale at = PL_D(x[1])
    si PL_EST_VAR(at)
      PL_INSTANCIATION(Q)
    finsi
    locale cs = caracteres(PL_TEXTE_ATOMIQUE(Q, at))
    etat = {cs = cs, n = #cs, b = 0, l = -1}
    && sous-atome connu : on ne parcourt que ses occurrences
    locale s = PL_D(x[5])
    si type(s) = "chaine"
      etat.fixe = longueur(s)
    finsi
    locale bb = PL_D(x[2])
    si type(bb) = "nombre"
      etat.b = bb
      etat.bfixe = vrai
    finsi
  finsi
  tantque vrai
    && position suivante (b, l)
    si non estnul(etat.fixe)
      si etat.l = -1
        etat.l = etat.fixe
      sinon
        etat.b = etat.b + 1
      finsi
    sinon
      etat.l = etat.l + 1
      si etat.b + etat.l > etat.n
        etat.b = etat.b + 1
        etat.l = 0
      finsi
    finsi
    si etat.b + etat.l > etat.n ou (etat.bfixe = vrai et etat.b <> PL_D(x[2]))
      retourner nul
    finsi
    PL_ND_DEFAIRE(Q)
    locale sous = joindre(PL_TRANCHE(etat.cs, etat.b + 1, etat.b + etat.l), "")
    si PL_UNIFIER(Q, x[2], etat.b) et PL_UNIFIER(Q, x[3], etat.l) et PL_UNIFIER(Q, x[4], etat.n - etat.b - etat.l) et PL_UNIFIER(Q, x[5], sous)
      retourner {cs = etat.cs, n = etat.n, b = etat.b, l = etat.l, fixe = etat.fixe, bfixe = etat.bfixe}
    finsi
  fintantque
retourner nul

fonction PLN_CLAUSE(Q, x, etat)
  si estnul(etat)
    locale tete = PL_D(x[1])
    si PL_EST_VAR(tete)
      PL_INSTANCIATION(Q)
    finsi
    si non PL_EST_APPELABLE(tete)
      PL_ERREUR_TYPE(Q, "callable", tete)
    finsi
    locale pr = PL_PRED_ACCES(Q, tete, faux)
    si estnul(pr)
      retourner nul
    finsi
    etat = {cls = pr.clauses, gen = Q.P.gen, i = 0}
  finsi
  tantque vrai
    etat.i = etat.i + 1
    si etat.i > #etat.cls
      retourner nul
    finsi
    locale cl = etat.cls[etat.i]
    si PL_VISIBLE(cl, etat.gen)
      PL_ND_DEFAIRE(Q)
      locale d = PL_DECOMPILER(Q.P, cl)
      si PL_UNIFIER(Q, x[1], d.tete) et PL_UNIFIER(Q, x[2], d.corps)
        retourner {cls = etat.cls, gen = etat.gen, i = etat.i}
      finsi
    finsi
  fintantque
retourner nul

fonction PLN_RETRACT(Q, x, etat)
  si estnul(etat)
    locale tc = PL_TETE_CORPS(Q, x[1])
    locale pr = PL_PRED_ACCES(Q, tc.tete, faux)
    si estnul(pr)
      retourner nul
    finsi
    si pr.sys
      PL_ERREUR_PERMISSION(Q, "modify", "static_procedure", PL_C2("/", pr.nom, pr.ar))
    finsi
    etat = {pr = pr, cls = pr.clauses, gen = Q.P.gen, i = 0, tete = tc.tete, corps = tc.corps}
  finsi
  tantque vrai
    etat.i = etat.i + 1
    si etat.i > #etat.cls
      retourner nul
    finsi
    locale cl = etat.cls[etat.i]
    si PL_VISIBLE(cl, etat.gen) et estnul(cl.mort)
      PL_ND_DEFAIRE(Q)
      locale d = PL_DECOMPILER(Q.P, cl)
      si PL_UNIFIER(Q, etat.tete, d.tete) et PL_UNIFIER(Q, etat.corps, d.corps)
        PL_TUER(Q.P, etat.pr, cl)
        retourner {pr = etat.pr, cls = etat.cls, gen = etat.gen, i = etat.i, tete = etat.tete, corps = etat.corps}
      finsi
    finsi
  fintantque
retourner nul

fonction PL_ENUMERER(Q, etat, liste, x)
  && solutions successives : unifier x[k] avec liste[i][k]
  si estnul(etat)
    etat = {l = liste, i = 0}
  finsi
  tantque vrai
    etat.i = etat.i + 1
    si etat.i > #etat.l
      retourner nul
    finsi
    PL_ND_DEFAIRE(Q)
    locale e = etat.l[etat.i]
    locale ok = vrai
    pour k = 1 a #e
      si ok et non PL_UNIFIER(Q, x[k], e[k])
        ok = faux
      finsi
    suivant
    si ok
      retourner {l = etat.l, i = etat.i, der = etat.i = #etat.l}
    finsi
  fintantque
retourner nul

fonction PLN_CURRENT_OP(Q, x, etat)
  locale l = nul
  si estnul(etat)
    l = {}
    pour chaque nom, o dans Q.P.ops
      si non estnul(o.pre)
        inserer(l, {o.pre.pr, o.pre.t, nom})
      finsi
      si non estnul(o.inf)
        inserer(l, {o.inf.pr, o.inf.t, nom})
      finsi
      si non estnul(o.post)
        inserer(l, {o.post.pr, o.post.t, nom})
      finsi
    suivant
    inserer(l, {1000, "xfy", ","})
  finsi
retourner PL_ENUMERER(Q, etat, l, x)

fonction PLN_CURRENT_PREDICATE(Q, x, etat)
  locale l = nul
  si estnul(etat)
    l = {}
    pour chaque ck, pr dans Q.P.preds
      si non pr.sys et (#pr.clauses > 0 ou pr.dyn)
        inserer(l, {PL_C2("/", pr.nom, pr.ar)})
      finsi
    suivant
  finsi
retourner PL_ENUMERER(Q, etat, l, x)

fonction PLN_CURRENT_FLAG(Q, x, etat)
  locale l = nul
  si estnul(etat)
    l = {}
    pour chaque nom, v dans Q.P.drapeaux
      inserer(l, {nom, v})
    suivant
    inserer(l, {"bounded", "true"})
    inserer(l, {"max_integer", 9223372036854775807})
    inserer(l, {"min_integer", -9223372036854775807 - 1})
  finsi
retourner PL_ENUMERER(Q, etat, l, x)

fonction PLN_ARG(Q, x, etat)
  si estnul(etat)
    locale t = PL_D(x[2])
    si PL_EST_VAR(t)
      PL_INSTANCIATION(Q)
    finsi
    si non PL_EST_COMP(t)
      PL_ERREUR_TYPE(Q, "compound", t)
    finsi
    locale n = PL_D(x[1])
    si type(n) = "nombre"
      si n < 1 ou n > #t.a
        retourner nul
      finsi
      si PL_UNIFIER(Q, x[3], t.a[n])
        retourner {der = vrai}
      finsi
      retourner nul
    finsi
    si non PL_EST_VAR(n)
      PL_ERREUR_TYPE(Q, "integer", n)
    finsi
    locale l = {}
    pour i = 1 a #t.a
      inserer(l, {i, t.a[i]})
    suivant
    retourner PL_ENUMERER(Q, nul, l, {x[1], x[3]})
  finsi
retourner PL_ENUMERER(Q, etat, nul, {x[1], x[3]})
