&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog : évaluation arithmétique (is/2, comparaisons). Entiers sur 64 bits (dépassement :
&& erreur d'évaluation int_overflow), flottants IEEE. Évaluation itérative (pile explicite).

fonction PL_EVAL(Q, t)
retourner PL_EVAL_R(Q, t, 0)

fonction PL_EVAL_R(Q, t, prof)
  && évaluation récursive (rapide) ; au-delà d'une certaine profondeur : pile explicite
  tantque type(t) = "table" et non estnul(t.b)
    t = t.b
  fintantque
  locale ty = type(t)
  si ty = "nombre"
    retourner t
  finsi
  si ty = "table" et non estnul(t.f) et prof < 40
    locale args = t.a
    locale n : entier = #args
    si n = 2
      locale x = PL_EVAL_R(Q, args[1], prof + 1)
      locale y = PL_EVAL_R(Q, args[2], prof + 1)
      si type(x) = "nombre" et type(y) = "nombre"
        locale op = t.f
        si op = "+"
          locale r = x + y
          si r > 4.6e18 ou r < -4.6e18
            PL_ENTIER_RES(Q, (x * 1.0) + y)
          finsi
          retourner r
        finsi
        si op = "-"
          locale r = x - y
          si r > 4.6e18 ou r < -4.6e18
            PL_ENTIER_RES(Q, (x * 1.0) - y)
          finsi
          retourner r
        finsi
        si op = "*"
          retourner PL_MUL_ENT(Q, x, y)
        finsi
      finsi
      retourner PL_ARITH(Q, t.f, {x, y})
    finsi
    si n = 1 et t.f <> "."
      retourner PL_ARITH(Q, t.f, {PL_EVAL_R(Q, args[1], prof + 1)})
    finsi
  finsi
retourner PL_EVAL_P(Q, t)

fonction PL_EVAL_P(Q, t)
  locale travail = {{t = t}}
  locale vals = {}
  tantque #travail > 0
    locale it = travail[#travail]
    retirer de travail position #travail
    si non estnul(it.op)
      locale n = it.n
      locale args = {}
      pour i = #vals - n + 1 a #vals
        inserer(args, vals[i])
      suivant
      pour i = 1 a n
        retirer de vals position #vals
      suivant
      inserer(vals, PL_ARITH(Q, it.op, args))
      boucler
    finsi
    locale u = PL_D(it.t)
    locale ty = type(u)
    si ty = "nombre"
      inserer(vals, u)
    sinonsi ty = "chaine"
      inserer(vals, PL_CONSTANTE(Q, u))
    sinonsi u.v = vrai
      PL_INSTANCIATION(Q)
    sinonsi non estnul(u.fl)
      inserer(vals, u)
    sinonsi u.f = "." et #u.a = 2 et PL_D(u.a[2]) = "[]"
      && "a" : [X] s'évalue comme X
      inserer(travail, {t = u.a[1]})
    sinon
      inserer(travail, {op = u.f, n = #u.a})
      pour i = #u.a a 1 pas -1
        inserer(travail, {t = u.a[i]})
      suivant
    finsi
  fintantque
retourner vals[1]

fonction PL_CONSTANTE(Q, a)
  faire cas
  cas a = "pi"
    retourner {fl = pi()}
  cas a = "e"
    retourner {fl = exp(1)}
  cas a = "inf" ou a = "infinite"
    retourner {fl = 1e308 * 10}
  cas a = "nan"
    retourner {fl = (1e308 * 10) - (1e308 * 10)}
  cas a = "epsilon"
    retourner {fl = 2.220446049250313e-16}
  cas a = "max_tagged_integer"
    retourner 1152921504606846975
  cas a = "max_integer"
    retourner 9223372036854775807
  cas a = "min_integer"
    retourner -9223372036854775807 - 1
  cas a = "random"
    retourner entier(aleatoire() * 2147483647)
  cas a = "random_float"
    retourner {fl = aleatoire()}
  cas a = "cputime"
    retourner {fl = systeme.horloge()}
  cas a = "realtime"
    retourner systeme.temps()
  cas a = "[]"
    PL_ERREUR_TYPE(Q, "evaluable", a)
  fincas
  PL_ERREUR_TYPE(Q, "evaluable", PL_C2("/", a, 0))
retourner 0

fonction PL_ENTIER_RES(Q, x)
  && résultat entier d'un calcul sur des nombres Lexis+ : contrôle du dépassement
  si x > 9.2233720368547e18 ou x < -9.2233720368547e18
    PL_ERREUR_EVAL(Q, "int_overflow")
  finsi
retourner x

fonction PL_FLOT_RES(Q, x)
  si x <> x
    PL_ERREUR_EVAL(Q, "undefined")
  finsi
  si x > 1.7976931348623157e308 ou x < -1.7976931348623157e308
    PL_ERREUR_EVAL(Q, "float_overflow")
  finsi
retourner {fl = x}

fonction PL_VERS_ENTIER(Q, x)
  && nombre Lexis+ à valeur entière -> entier Prolog (64 bits)
  si x <> x ou x > 9.2233720368547e18 ou x < -9.2233720368547e18
    PL_ERREUR_EVAL(Q, "int_overflow")
  finsi
retourner entier(x)

fonction PL_MUL_ENT(Q, x, y)
  si (x > 3037000499 ou x < -3037000499 ou y > 3037000499 ou y < -3037000499) et x <> 0 et y <> 0
    locale f = (x * 1.0) * y
    si f > 9.2233720368547e18 ou f < -9.2233720368547e18
      PL_ERREUR_EVAL(Q, "int_overflow")
    finsi
  finsi
retourner x * y

fonction PL_PUISSANCE_ENT(Q, x, y)
  locale r = 1
  locale b = x
  tantque y > 0
    si mod(y, 2) = 1
      r = PL_MUL_ENT(Q, r, b)
    finsi
    y = entier(y / 2)
    si y > 0
      b = PL_MUL_ENT(Q, b, b)
    finsi
  fintantque
retourner r

fonction PL_DIV_ENT(x, y)
  && division entière tronquée vers zéro (exacte sur 64 bits)
  locale r = x % y
  && % suit le signe du diviseur : on corrige pour un reste du signe de x
  si r <> 0 et ((r < 0) <> (x < 0))
    r = r - y
  finsi
retourner (x - r) / y

procedure PL_EXIGER_ENT(Q, v)
  si type(v) <> "nombre"
    PL_ERREUR_TYPE(Q, "integer", v)
  finsi
retourner

fonction PL_BITS(x)
  && entier -> 64 bits (complément à deux), du poids faible au poids fort
  locale b = {}
  pour i = 1 a 64
    locale r = x % 2
    inserer(b, r)
    x = (x - r) / 2
  suivant
retourner b

fonction PL_DE_BITS(b)
  locale r : entier = 0
  locale pr : entier = 1
  pour i = 1 a 63
    si b[i] = 1
      r = r + pr
    finsi
    si i < 63
      pr = pr * 2
    finsi
  suivant
  si b[64] = 1
    r = r - 9223372036854775807 - 1
  finsi
retourner r

fonction PL_BITOP(op, x, y)
  locale bx = PL_BITS(x)
  locale by = PL_BITS(y)
  locale r = {}
  pour i = 1 a 64
    faire cas
    cas op = "et"
      inserer(r, sisinon(bx[i] = 1 et by[i] = 1, 1, 0))
    cas op = "ou"
      inserer(r, sisinon(bx[i] = 1 ou by[i] = 1, 1, 0))
    autrement
      inserer(r, sisinon(bx[i] <> by[i], 1, 0))
    fincas
  suivant
retourner PL_DE_BITS(r)

fonction PL_ARITH(Q, op, v)
  locale n : entier = #v
  locale x = v[1]
  locale y = v[2]
  locale xi = type(x) = "nombre"
  locale yi = type(y) = "nombre"
  locale a = PL_VALNUM(x)
  locale b = nul
  si n = 2
    b = PL_VALNUM(y)
  finsi
  si n = 2
    faire cas
    cas op = "+"
      si xi et yi
        PL_ENTIER_RES(Q, (a * 1.0) + b)
        retourner a + b
      finsi
      retourner PL_FLOT_RES(Q, a + b)
    cas op = "-"
      si xi et yi
        PL_ENTIER_RES(Q, (a * 1.0) - b)
        retourner a - b
      finsi
      retourner PL_FLOT_RES(Q, a - b)
    cas op = "*"
      si xi et yi
        retourner PL_MUL_ENT(Q, a, b)
      finsi
      retourner PL_FLOT_RES(Q, a * b)
    cas op = "/"
      si b = 0 et yi
        PL_ERREUR_EVAL(Q, "zero_divisor")
      finsi
      si b = 0
        PL_ERREUR_EVAL(Q, "zero_divisor")
      finsi
      si xi et yi
        si a % b = 0
          retourner PL_DIV_ENT(a, b)
        finsi
        retourner {fl = a / b}
      finsi
      retourner PL_FLOT_RES(Q, a / b)
    cas op = "//"
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      si b = 0
        PL_ERREUR_EVAL(Q, "zero_divisor")
      finsi
      retourner PL_DIV_ENT(a, b)
    cas op = "mod"
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      si b = 0
        PL_ERREUR_EVAL(Q, "zero_divisor")
      finsi
      retourner a % b
    cas op = "rem"
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      si b = 0
        PL_ERREUR_EVAL(Q, "zero_divisor")
      finsi
      retourner a - b * PL_DIV_ENT(a, b)
    cas op = "div"
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      si b = 0
        PL_ERREUR_EVAL(Q, "zero_divisor")
      finsi
      retourner (a - (a % b)) / b
    cas op = "min"
      si a < b ou (a = b et non xi)
        retourner x
      finsi
      retourner y
    cas op = "max"
      si a > b ou (a = b et non xi)
        retourner x
      finsi
      retourner y
    cas op = "**"
      si xi et yi et b >= 0
        retourner PL_PUISSANCE_ENT(Q, a, b)
      finsi
      retourner PL_FLOT_RES(Q, a ^ b)
    cas op = "^"
      si xi et yi
        si b < 0
          si a = 1
            retourner 1
          finsi
          si a = -1
            retourner sisinon(b % 2 = 0, 1, -1)
          finsi
          si a = 0
            PL_ERREUR_EVAL(Q, "zero_divisor")
          finsi
          PL_ERREUR_TYPE(Q, "float", x)
        finsi
        retourner PL_PUISSANCE_ENT(Q, a, b)
      finsi
      retourner PL_FLOT_RES(Q, a ^ b)
    cas op = "atan2" ou op = "atan"
      retourner PL_FLOT_RES(Q, PL_ATAN2(a, b))
    cas op = "copysign"
      retourner {fl = sisinon((b < 0) <> (a < 0), -a, a)}
    cas op = "log"
      si a <= 0 ou b <= 0
        PL_ERREUR_EVAL(Q, "undefined")
      finsi
      retourner PL_FLOT_RES(Q, log(b) / log(a))
    cas op = ">>"
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      locale r = a
      pour i = 1 a b
        r = (r - (r % 2)) / 2
      suivant
      retourner r
    cas op = "<<"
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      retourner PL_MUL_ENT(Q, a, PL_PUISSANCE_ENT(Q, 2, b))
    cas op = "/" + car(92)
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      retourner PL_BITOP("et", a, b)
    cas op = car(92) + "/"
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      retourner PL_BITOP("ou", a, b)
    cas op = "xor"
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      retourner PL_BITOP("xor", a, b)
    cas op = "gcd"
      PL_EXIGER_ENT(Q, x)
      PL_EXIGER_ENT(Q, y)
      a = sisinon(a < 0, -a, a)
      b = sisinon(b < 0, -b, b)
      tantque b <> 0
        locale t = a % b
        a = b
        b = t
      fintantque
      retourner a
    cas op = "truncate"
      retourner PL_VERS_ENTIER(Q, entier(a))
    cas op = "cmpflags"
      retourner 0
    fincas
    PL_ERREUR_TYPE(Q, "evaluable", PL_C2("/", op, 2))
  finsi
  si n = 1
    faire cas
    cas op = "-"
      si xi
        retourner -a
      finsi
      retourner {fl = -a}
    cas op = "+"
      retourner x
    cas op = "abs"
      si xi
        retourner sisinon(a < 0, -a, a)
      finsi
      retourner {fl = sisinon(a < 0, -a, a)}
    cas op = "sign"
      locale s : entier = sisinon(a > 0, 1, sisinon(a < 0, -1, 0))
      si xi
        retourner s
      finsi
      retourner {fl = s * 1.0}
    cas op = "sqrt"
      si a < 0
        PL_ERREUR_EVAL(Q, "undefined")
      finsi
      retourner {fl = racine(a)}
    cas op = "sin"
      retourner {fl = sin(a)}
    cas op = "cos"
      retourner {fl = cos(a)}
    cas op = "tan"
      retourner PL_FLOT_RES(Q, tan(a))
    cas op = "asin"
      si a < -1 ou a > 1
        PL_ERREUR_EVAL(Q, "undefined")
      finsi
      retourner {fl = asin(a)}
    cas op = "acos"
      si a < -1 ou a > 1
        PL_ERREUR_EVAL(Q, "undefined")
      finsi
      retourner {fl = acos(a)}
    cas op = "atan"
      retourner {fl = atan(a)}
    cas op = "exp"
      retourner PL_FLOT_RES(Q, exp(a))
    cas op = "log"
      si a <= 0
        si a = 0
          PL_ERREUR_EVAL(Q, "undefined")
        finsi
        PL_ERREUR_EVAL(Q, "undefined")
      finsi
      retourner {fl = log(a)}
    cas op = "log2"
      si a <= 0
        PL_ERREUR_EVAL(Q, "undefined")
      finsi
      retourner {fl = log(a) / log(2)}
    cas op = "sinh"
      retourner PL_FLOT_RES(Q, (exp(a) - exp(-a)) / 2)
    cas op = "cosh"
      retourner PL_FLOT_RES(Q, (exp(a) + exp(-a)) / 2)
    cas op = "tanh"
      retourner {fl = (exp(2 * a) - 1) / (exp(2 * a) + 1)}
    cas op = "float"
      retourner {fl = a * 1.0}
    cas op = "integer"
      si xi
        retourner a
      finsi
      retourner PL_VERS_ENTIER(Q, PL_ARRONDI(a))
    cas op = "float_integer_part"
      retourner {fl = entier(a) * 1.0}
    cas op = "float_fractional_part"
      retourner {fl = a - entier(a)}
    cas op = "truncate"
      si xi
        retourner a
      finsi
      retourner PL_VERS_ENTIER(Q, entier(a))
    cas op = "round"
      si xi
        retourner a
      finsi
      retourner PL_VERS_ENTIER(Q, PL_ARRONDI(a))
    cas op = "ceiling"
      si xi
        retourner a
      finsi
      retourner PL_VERS_ENTIER(Q, plafond(a))
    cas op = "floor"
      si xi
        retourner a
      finsi
      retourner PL_VERS_ENTIER(Q, plancher(a))
    cas op = car(92)
      PL_EXIGER_ENT(Q, x)
      retourner -a - 1
    cas op = "msb"
      PL_EXIGER_ENT(Q, x)
      locale k : entier = -1
      tantque a > 0
        a = entier(a / 2)
        k = k + 1
      fintantque
      retourner k
    cas op = "succ"
      PL_EXIGER_ENT(Q, x)
      retourner a + 1
    cas op = "random"
      PL_EXIGER_ENT(Q, x)
      retourner entier(aleatoire() * a)
    cas op = "random_float"
      retourner {fl = aleatoire()}
    cas op = "cot"
      retourner PL_FLOT_RES(Q, 1 / tan(a))
    fincas
    PL_ERREUR_TYPE(Q, "evaluable", PL_C2("/", op, 1))
  finsi
  PL_ERREUR_TYPE(Q, "evaluable", PL_C2("/", op, n))
retourner 0

fonction PL_ARRONDI(a)
  && arrondi au plus proche, moitiés loin de zéro
  si a >= 0
    retourner plancher(a + 0.5)
  finsi
retourner -plancher(-a + 0.5)

fonction PL_ATAN2(y, x)
  si x > 0
    retourner atan(y / x)
  finsi
  si x < 0 et y >= 0
    retourner atan(y / x) + pi()
  finsi
  si x < 0
    retourner atan(y / x) - pi()
  finsi
  si y > 0
    retourner pi() / 2
  finsi
  si y < 0
    retourner -pi() / 2
  finsi
retourner 0.0

fonction PL_CMP_NUM(Q, x, y)
  && compare deux expressions évaluées : -1, 0, 1
  locale a = PL_VALNUM(PL_EVAL(Q, x))
  locale b = PL_VALNUM(PL_EVAL(Q, y))
  si a < b
    retourner -1
  finsi
  si a > b
    retourner 1
  finsi
retourner 0
