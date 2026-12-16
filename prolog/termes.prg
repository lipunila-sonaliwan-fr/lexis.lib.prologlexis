&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog : représentation des termes, liaisons, unification, ordre standard, copie.
&&
&& Termes :
&&   atome      chaîne Lexis+ ("foo", "[]", "{}")
&&   entier     nombre Lexis+ (toujours entier)
&&   flottant   table {fl = nombre}
&&   variable   table {v = vrai, id = n, b = valeur liée (absente si libre)}
&&   composé    table {f = nom, a = {arguments}}
&& Toutes les opérations sur les termes sont itératives (piles explicites) : la profondeur
&& d'appel de Lexis+ est limitée, les listes et les termes peuvent être très longs.

&& --- construction ------------------------------------------------------------------------

fonction PL_C(f, args)
retourner {f = f, a = args}

fonction PL_C1(f, x)
retourner {f = f, a = {x}}

fonction PL_C2(f, x, y)
retourner {f = f, a = {x, y}}

fonction PL_FL(x)
retourner {fl = x}

fonction PL_VAR(P)
  P.nv = P.nv + 1
retourner {v = vrai, id = P.nv}

fonction PL_LISTE(elements, queue)
  && liste Lexis+ -> liste Prolog (queue : "[]" par défaut)
  locale r = sisinon(estnul(queue), "[]", queue)
  pour i = #elements a 1 pas -1
    r = {f = ".", a = {elements[i], r}}
  suivant
retourner r

fonction PL_NUM(x)
  && nombre Lexis+ -> entier ou flottant Prolog
  si x = plancher(x) et x < 9.2e18 et x > -9.2e18
    retourner entier(x)
  finsi
retourner {fl = x}

&& --- déréférencement et genres ---------------------------------------------------------------

fonction PL_D(t)
  tantque type(t) = "table" et non estnul(t.b)
    t = t.b
  fintantque
retourner t

fonction PL_EST_VAR(t)
retourner type(t) = "table" et t.v = vrai

fonction PL_EST_COMP(t)
retourner type(t) = "table" et non estnul(t.f)

fonction PL_EST_FL(t)
retourner type(t) = "table" et non estnul(t.fl)

fonction PL_EST_NOMBRE(t)
retourner type(t) = "nombre" ou PL_EST_FL(t)

fonction PL_EST_ATOMIQUE(t)
retourner type(t) = "chaine" ou type(t) = "nombre" ou PL_EST_FL(t)

fonction PL_EST_APPELABLE(t)
retourner type(t) = "chaine" ou PL_EST_COMP(t)

fonction PL_VALNUM(t)
  && valeur Lexis+ d'un nombre Prolog (déréférencé)
  si type(t) = "nombre"
    retourner t
  finsi
retourner t.fl

fonction PL_NOM(t)
  && nom et arité d'un terme appelable : {nom, ar}
  si type(t) = "chaine"
    retourner {t, 0}
  finsi
retourner {t.f, #t.a}

fonction PL_CLE(t)
  && « nom/arité » d'un terme appelable (déréférencé)
  si type(t) = "chaine"
    retourner t + "/0"
  finsi
retourner t.f + "/" + chaine(#t.a)

&& --- liaisons et piste -------------------------------------------------------------------------

procedure PL_LIER(Q, v, t)
  v.b = t
  && piste conditionnelle : seules les variables plus anciennes que le dernier point de choix
  && doivent être déliées au retour arrière
  locale n : entier = #Q.pile
  si n > 0
    si v.id <= Q.pile[n].vm
      inserer(Q.piste, v)
    finsi
  finsi
retourner

procedure PL_DEFAIRE(Q, h)
  locale tr = Q.piste
  locale n : entier = #tr
  tantque n > h
    tr[n].b = nul
    retirer de tr position n
    n = n - 1
  fintantque
retourner

&& --- unification -------------------------------------------------------------------------------

fonction PL_UNIFIER(Q, x, y)
retourner PL_UNIF(Q, x, y, faux)

fonction PL_UNIF(Q, x, y, occ)
  && cas simples sans pile (le plus fréquent)
  tantque type(x) = "table" et non estnul(x.b)
    x = x.b
  fintantque
  tantque type(y) = "table" et non estnul(y.b)
    y = y.b
  fintantque
  locale t1 = type(x)
  locale t2 = type(y)
  si t1 <> "table" et t2 <> "table"
    retourner t1 = t2 et x = y
  finsi
  si non occ
    si t1 = "table" et x.v = vrai
      si t2 = "table" et y.v = vrai
        si x.id > y.id
          PL_LIER(Q, x, y)
        sinonsi x.id < y.id
          PL_LIER(Q, y, x)
        finsi
      sinon
        PL_LIER(Q, x, y)
      finsi
      retourner vrai
    finsi
    si t2 = "table" et y.v = vrai
      PL_LIER(Q, y, x)
      retourner vrai
    finsi
  finsi
  locale sx = {x}
  locale sy = {y}
  locale n : entier = 1
  tantque n > 0
    x = sx[n]
    y = sy[n]
    n = n - 1
    && déréférencement
    tantque type(x) = "table" et non estnul(x.b)
      x = x.b
    fintantque
    tantque type(y) = "table" et non estnul(y.b)
      y = y.b
    fintantque
    locale tx = type(x)
    locale ty = type(y)
    si tx = "table" et x.v = vrai
      si ty = "table" et y.v = vrai
        si x.id <> y.id
          && la plus récente pointe vers la plus ancienne
          si x.id > y.id
            PL_LIER(Q, x, y)
          sinon
            PL_LIER(Q, y, x)
          finsi
        finsi
      sinon
        si occ et PL_APPARAIT(x, y)
          retourner faux
        finsi
        PL_LIER(Q, x, y)
      finsi
    sinonsi ty = "table" et y.v = vrai
      si occ et PL_APPARAIT(y, x)
        retourner faux
      finsi
      PL_LIER(Q, y, x)
    sinonsi tx = "chaine"
      si ty <> "chaine" ou x <> y
        retourner faux
      finsi
    sinonsi tx = "nombre"
      si ty <> "nombre" ou x <> y
        retourner faux
      finsi
    sinonsi ty <> "table"
      retourner faux
    sinonsi non estnul(x.fl)
      si estnul(y.fl) ou x.fl <> y.fl
        retourner faux
      finsi
    sinon
      && composés
      si estnul(y.f) ou x.f <> y.f
        retourner faux
      finsi
      locale ax = x.a
      locale ay = y.a
      locale k : entier = #ax
      si k <> #ay
        retourner faux
      finsi
      si x <> y
        pour i = k a 1 pas -1
          n = n + 1
          sx[n] = ax[i]
          sy[n] = ay[i]
        suivant
      finsi
    finsi
  fintantque
retourner vrai

fonction PL_APPARAIT(v, t)
  && la variable v apparaît-elle dans t ?
  locale pile = {t}
  tantque #pile > 0
    locale u = PL_D(pile[#pile])
    retirer de pile position #pile
    si type(u) = "table"
      si u.v = vrai
        si u.id = v.id
          retourner vrai
        finsi
      sinonsi non estnul(u.f)
        pour i = 1 a #u.a
          inserer(pile, u.a[i])
        suivant
      finsi
    finsi
  fintantque
retourner faux

&& --- ordre standard des termes ------------------------------------------------------------------
&& Var < Nombre < Atome < Composé ; nombres par valeur (à égalité, flottant avant entier) ;
&& composés par arité, puis nom, puis arguments de gauche à droite.

fonction PL_RANG(t)
  locale ty = type(t)
  si ty = "nombre"
    retourner 1
  sinonsi ty = "chaine"
    retourner 3
  sinonsi t.v = vrai
    retourner 0
  sinonsi non estnul(t.fl)
    retourner 1
  finsi
retourner 4

fonction PL_COMPARER(x, y)
  locale sx = {x}
  locale sy = {y}
  locale n : entier = 1
  tantque n > 0
    x = PL_D(sx[n])
    y = PL_D(sy[n])
    n = n - 1
    locale rx = PL_RANG(x)
    locale ry = PL_RANG(y)
    si rx <> ry
      retourner sisinon(rx < ry, -1, 1)
    finsi
    faire cas
    cas rx = 0
      si x.id <> y.id
        retourner sisinon(x.id < y.id, -1, 1)
      finsi
    cas rx = 1
      locale vx = PL_VALNUM(x)
      locale vy = PL_VALNUM(y)
      si vx <> vy
        retourner sisinon(vx < vy, -1, 1)
      finsi
      locale fx = type(x) = "table"
      locale fy = type(y) = "table"
      si fx <> fy
        retourner sisinon(fx, -1, 1)
      finsi
    cas rx = 3
      si x <> y
        retourner sisinon(x < y, -1, 1)
      finsi
    autrement
      si #x.a <> #y.a
        retourner sisinon(#x.a < #y.a, -1, 1)
      finsi
      si x.f <> y.f
        retourner sisinon(x.f < y.f, -1, 1)
      finsi
      pour i = #x.a a 1 pas -1
        n = n + 1
        sx[n] = x.a[i]
        sy[n] = y.a[i]
      suivant
    fincas
  fintantque
retourner 0

fonction PL_IDENTIQUES(x, y)
retourner PL_COMPARER(x, y) = 0

&& --- copie, variables, termes clos --------------------------------------------------------------

fonction PL_COPIER(P, t, carte)
  && copie de t avec des variables nouvelles (carte : id -> nouvelle variable, partagée)
  si estnul(carte)
    carte = {}
  finsi
  t = PL_D(t)
  si type(t) <> "table" ou non estnul(t.fl)
    retourner t
  finsi
  si t.v = vrai
    si estnul(carte[t.id])
      carte[t.id] = PL_VAR(P)
    finsi
    retourner carte[t.id]
  finsi
  locale sommet = {f = t.f, a = {}}
  locale pile = {{t, sommet}}
  tantque #pile > 0
    locale e = pile[#pile]
    retirer de pile position #pile
    locale src = e[1].a
    locale dst = e[2].a
    pour i = 1 a #src
      locale u = PL_D(src[i])
      si type(u) <> "table" ou non estnul(u.fl)
        dst[i] = u
      sinonsi u.v = vrai
        si estnul(carte[u.id])
          carte[u.id] = PL_VAR(P)
        finsi
        dst[i] = carte[u.id]
      sinon
        locale nd = {f = u.f, a = {}}
        dst[i] = nd
        inserer(pile, {u, nd})
      finsi
    suivant
  fintantque
retourner sommet

fonction PL_RESOLU(t)
  && copie sans chaînes de liaisons (termes clos gardés tels quels autant que possible)
  t = PL_D(t)
  si type(t) <> "table" ou non estnul(t.fl) ou t.v = vrai
    retourner t
  finsi
  locale sommet = {f = t.f, a = {}}
  locale pile = {{t, sommet}}
  tantque #pile > 0
    locale e = pile[#pile]
    retirer de pile position #pile
    locale src = e[1].a
    locale dst = e[2].a
    pour i = 1 a #src
      locale u = PL_D(src[i])
      si PL_EST_COMP(u)
        locale nd = {f = u.f, a = {}}
        dst[i] = nd
        inserer(pile, {u, nd})
      sinon
        dst[i] = u
      finsi
    suivant
  fintantque
retourner sommet

fonction PL_VARIABLES(t)
  && variables libres de t, dans l'ordre de première apparition (gauche à droite)
  locale r = {}
  locale vu = {}
  locale pile = {t}
  tantque #pile > 0
    locale u = PL_D(pile[#pile])
    retirer de pile position #pile
    si type(u) = "table"
      si u.v = vrai
        si estnul(vu[u.id])
          vu[u.id] = vrai
          inserer(r, u)
        finsi
      sinonsi non estnul(u.f)
        pour i = #u.a a 1 pas -1
          inserer(pile, u.a[i])
        suivant
      finsi
    finsi
  fintantque
retourner r

fonction PL_CLOS(t)
  locale pile = {t}
  tantque #pile > 0
    locale u = PL_D(pile[#pile])
    retirer de pile position #pile
    si type(u) = "table"
      si u.v = vrai
        retourner faux
      finsi
      si non estnul(u.f)
        pour i = 1 a #u.a
          inserer(pile, u.a[i])
        suivant
      finsi
    finsi
  fintantque
retourner vrai

&& --- listes ----------------------------------------------------------------------------------------

fonction PL_ELEMENTS(t)
  && liste Prolog propre -> liste Lexis+ des éléments ; nul si la liste n'est pas propre
  locale r = {}
  t = PL_D(t)
  tantque PL_EST_COMP(t) et t.f = "." et #t.a = 2
    inserer(r, t.a[1])
    t = PL_D(t.a[2])
    si #r > 5000000
      retourner nul
    finsi
  fintantque
  si t = "[]" et type(t) = "chaine"
    retourner r
  finsi
retourner nul

fonction PL_QUEUE(t)
  && fin d'une liste (après tous les éléments) : "[]", une variable, ou autre chose
  t = PL_D(t)
  tantque PL_EST_COMP(t) et t.f = "." et #t.a = 2
    t = PL_D(t.a[2])
  fintantque
retourner t
