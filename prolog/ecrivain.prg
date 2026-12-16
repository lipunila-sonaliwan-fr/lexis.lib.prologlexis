&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog : écriture des termes (write, writeq, print, write_canonical, write_term) et format/2.
&& L'écriture est itérative : une pile d'éléments à produire (textes et termes avec leur
&& priorité maximale). Un espace sépare deux éléments qui se colleraient à la relecture
&& (deux symboles « - -1 », deux mots « X is Y »).

fonction PL_SYMBOLES(s)
  && texte fait uniquement de caractères symboles
  si s = ""
    retourner faux
  finsi
  pour chaque c dans caracteres(s)
    si non PL_SYMBOLE(c)
      retourner faux
    finsi
  suivant
retourner vrai

fonction PL_MOT(s)
  && atome lettre-chiffre commençant par une minuscule
  si s = ""
    retourner faux
  finsi
  locale cs = caracteres(s)
  si non PL_MINUSCULE(cs[1])
    retourner faux
  finsi
  pour i = 2 a #cs
    si non PL_ALNUM(cs[i])
      retourner faux
    finsi
  suivant
retourner vrai

fonction PL_ATOME_TEXTE(a, cite)
  si non cite
    retourner a
  finsi
  si a = "[]" ou a = "{}" ou a = "!" ou a = ";" ou PL_MOT(a) ou PL_SYMBOLES(a)
    retourner a
  finsi
  locale r = {"'"}
  pour chaque c dans caracteres(a)
    locale k = code(c)
    si c = "'"
      inserer(r, car(92) + "'")
    sinonsi c = car(92)
      inserer(r, car(92) + car(92))
    sinonsi k = 10
      inserer(r, car(92) + "n")
    sinonsi k = 9
      inserer(r, car(92) + "t")
    sinonsi k = 13
      inserer(r, car(92) + "r")
    sinonsi k < 32 ou k = 127
      inserer(r, car(92) + "x" + PL_EN_BASE(k, 16, faux) + car(92))
    sinon
      inserer(r, c)
    finsi
  suivant
  inserer(r, "'")
retourner joindre(r, "")

fonction PL_FLOTTANT_TEXTE(x)
  si x <> x
    retourner "nan"
  finsi
  si x > 1e308
    retourner "inf"
  finsi
  si x < -1e308
    retourner "-inf"
  finsi
  si x = plancher(x) et x < 1e15 et x > -1e15
    retourner chaine(x) + ".0"
  finsi
  locale t = remplacertexte(chaine(x), "e+", "e")
  si position("e", t) > 0 et position(".", t) = 0
    t = remplacertexte(t, "e", ".0e")
  finsi
retourner t

fonction PL_EN_BASE(n, base_n, maj)
  locale ch = sisinon(maj, "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ", "0123456789abcdefghijklmnopqrstuvwxyz")
  si n = 0
    retourner "0"
  finsi
  locale neg = n < 0
  si neg
    n = -n
  finsi
  locale r = ""
  tantque n > 0
    r = souschaine(ch, mod(n, base_n) + 1, 1) + r
    n = entier(n / base_n)
  fintantque
retourner sisinon(neg, "-", "") + r

fonction PL_NOM_VAR(n)
  && 0 -> A, 25 -> Z, 26 -> A1...
  locale l = car(65 + mod(n, 26))
  si n >= 26
    retourner l + chaine(entier(n / 26))
  finsi
retourner l

fonction PL_CLASSE(c)
  && 1 : symbole, 2 : lettre ou chiffre, 0 : autre
  si PL_SYMBOLE(c)
    retourner 1
  finsi
  si PL_ALNUM(c)
    retourner 2
  finsi
retourner 0

fonction PL_ECRIRE(P, t, o)
  && Texte d'un terme. o : {q = citer, ignops, nv = numbervars, noms = id -> nom}
  si estnul(o)
    o = {}
  finsi
  locale out = {}
  locale dernier = ""
  locale pile = {{t = t, pr = sisinon(estnul(o.prio), 1200, o.prio)}}
  locale compte : entier = 0
  tantque #pile > 0
    locale it = pile[#pile]
    retirer de pile position #pile
    compte = compte + 1
    si compte > 50000
      && terme cyclique (X = f(X)) ou démesuré : écriture tronquée
      inserer(out, "...")
      sortir
    finsi
    locale s = nul
    si non estnul(it.s)
      s = it.s
    sinon
      locale u = PL_D(it.t)
      locale mp = it.pr
      locale ty = type(u)
      si ty = "nombre"
        s = chaine(u)
      sinonsi ty = "chaine"
        s = PL_ATOME_TEXTE(u, o.q = vrai)
        && atome opérateur en position d'opérande : entre parenthèses
        locale op = P.ops[u]
        si non estnul(op) et mp < 999 et o.ignops <> vrai
          locale pr = 0
          si non estnul(op.inf)
            pr = op.inf.pr
          finsi
          si non estnul(op.pre) et op.pre.pr > pr
            pr = op.pre.pr
          finsi
          si pr > mp
            s = "(" + s + ")"
          finsi
        finsi
      sinonsi non estnul(u.fl)
        s = PL_FLOTTANT_TEXTE(u.fl)
      sinonsi u.v = vrai
        si non estnul(o.noms) et non estnul(o.noms[u.id])
          s = o.noms[u.id]
        sinon
          s = "_G" + chaine(u.id)
        finsi
      sinon
        && composé : on empile ses parties dans l'ordre inverse
        locale parts = PL_PARTIES(P, u, mp, o)
        pour k = #parts a 1 pas -1
          inserer(pile, parts[k])
        suivant
      finsi
    finsi
    si non estnul(s) et s <> ""
      si dernier <> ""
        locale c1 = PL_CLASSE(dernier)
        locale c2 = PL_CLASSE(gauche(s, 1))
        si c1 <> 0 et c1 = c2
          inserer(out, " ")
        finsi
      finsi
      inserer(out, s)
      dernier = droite(s, 1)
    finsi
  fintantque
retourner joindre(out, "")

fonction PL_PARTIES(P, u, mp, o)
  && éléments à écrire pour un composé
  locale f = u.f
  locale n : entier = #u.a
  locale r = {}
  && listes
  si f = "." et n = 2
    inserer(r, {s = "["})
    inserer(r, {t = u.a[1], pr = 999})
    locale q = PL_D(u.a[2])
    tantque PL_EST_COMP(q) et q.f = "." et #q.a = 2
      inserer(r, {s = sisinon(o.esp = vrai, ", ", ",")})
      inserer(r, {t = q.a[1], pr = 999})
      q = PL_D(q.a[2])
    fintantque
    si non (type(q) = "chaine" et q = "[]")
      inserer(r, {s = "|"})
      inserer(r, {t = q, pr = 999})
    finsi
    inserer(r, {s = "]"})
    retourner r
  finsi
  si f = "{}" et n = 1 et o.ignops <> vrai
    inserer(r, {s = "{"})
    inserer(r, {t = u.a[1], pr = 1200})
    inserer(r, {s = "}"})
    retourner r
  finsi
  si f = "$VAR" et n = 1 et o.nv = vrai
    locale k = PL_D(u.a[1])
    si type(k) = "nombre"
      inserer(r, {s = PL_NOM_VAR(k)})
      retourner r
    finsi
    si type(k) = "chaine"
      inserer(r, {s = k})
      retourner r
    finsi
  finsi
  locale op = P.ops[f]
  si o.ignops <> vrai et non estnul(op)
    && opérateur infixe
    si n = 2 et non estnul(op.inf)
      locale pr = op.inf.pr
      locale lp = sisinon(op.inf.t = "yfx", pr, pr - 1)
      locale rp = sisinon(op.inf.t = "xfy", pr, pr - 1)
      locale paren = pr > mp
      si paren
        inserer(r, {s = "("})
      finsi
      inserer(r, {t = u.a[1], pr = lp})
      si f = ","
        inserer(r, {s = ","})
      sinonsi PL_MOT(f)
        inserer(r, {s = " " + f + " "})
      sinon
        inserer(r, {s = PL_ATOME_TEXTE(f, o.q = vrai)})
      finsi
      inserer(r, {t = u.a[2], pr = rp})
      si paren
        inserer(r, {s = ")"})
      finsi
      retourner r
    finsi
    && opérateur préfixe
    si n = 1 et non estnul(op.pre)
      locale pr = op.pre.pr
      locale ap = sisinon(op.pre.t = "fy", pr, pr - 1)
      locale paren = pr > mp
      si paren
        inserer(r, {s = "("})
      finsi
      locale arg = PL_D(u.a[1])
      si PL_EST_NOMBRE(arg) et (f = "-" ou f = "+")
        && -(1) : écrit -(1), pour ne pas être relu comme le nombre -1
        inserer(r, {s = f + "("})
        inserer(r, {t = arg, pr = 999})
        inserer(r, {s = ")"})
        si paren
          inserer(r, {s = ")"})
        finsi
        retourner r
      finsi
      inserer(r, {s = PL_ATOME_TEXTE(f, o.q = vrai)})
      si PL_MOT(f)
        inserer(r, {s = " "})
      finsi
      inserer(r, {t = arg, pr = ap})
      si paren
        inserer(r, {s = ")"})
      finsi
      retourner r
    finsi
    && opérateur postfixe
    si n = 1 et non estnul(op.post)
      locale pr = op.post.pr
      locale ap = sisinon(op.post.t = "yf", pr, pr - 1)
      locale paren = pr > mp
      si paren
        inserer(r, {s = "("})
      finsi
      inserer(r, {t = u.a[1], pr = ap})
      inserer(r, {s = PL_ATOME_TEXTE(f, o.q = vrai)})
      si paren
        inserer(r, {s = ")"})
      finsi
      retourner r
    finsi
  finsi
  && notation canonique f(a1, ..., an)
  inserer(r, {s = PL_ATOME_TEXTE(f, o.q = vrai) + "("})
  pour i = 1 a n
    si i > 1
      inserer(r, {s = sisinon(o.esp = vrai, ", ", ",")})
    finsi
    inserer(r, {t = u.a[i], pr = 999})
  suivant
  inserer(r, {s = ")"})
retourner r

fonction PL_TEXTE_Q(P, t)
retourner PL_ECRIRE(P, t, {q = vrai, nv = vrai})

fonction PL_TEXTE_W(P, t)
retourner PL_ECRIRE(P, t, {nv = vrai})

&& --- format/2 --------------------------------------------------------------------------------

fonction PL_TEXTE_DE(Q, t)
  && atome, nombre, liste de codes ou de caractères -> texte
  t = PL_D(t)
  si type(t) = "chaine"
    retourner t
  finsi
  si PL_EST_NOMBRE(t)
    retourner PL_ECRIRE(Q.P, t, {})
  finsi
  locale el = PL_ELEMENTS(t)
  si estnul(el)
    si PL_EST_VAR(t) ou PL_EST_VAR(PL_QUEUE(t))
      PL_INSTANCIATION(Q)
    finsi
    PL_ERREUR_TYPE(Q, "text", t)
  finsi
  locale r = {}
  pour i = 1 a #el
    locale c = PL_D(el[i])
    si type(c) = "nombre"
      inserer(r, car(c))
    sinonsi type(c) = "chaine"
      inserer(r, c)
    sinon
      PL_ERREUR_TYPE(Q, "text", t)
    finsi
  suivant
retourner joindre(r, "")

fonction PL_FORMAT(Q, fmt, args)
  && texte produit paren format(Fmt, Args)
  locale P = Q.P
  locale f = caracteres(PL_TEXTE_DE(Q, fmt))
  locale la = PL_ELEMENTS(args)
  si estnul(la)
    la = {args}
  finsi
  locale ia : entier = 1
  locale res = ""
  locale seg : entier = 0           && début du segment de colonne courant (longueur de res)
  locale remplis = {}      && positions de remplissage {pos, c} dans le segment
  locale arret = 0         && dernière colonne d'arrêt
  locale i : entier = 1
  locale n : entier = #f
  tantque i <= n
    locale c = f[i]
    si c <> "~"
      res = res + c
      si c = car(10)
        seg = longueur(res)
        remplis = {}
        arret = 0
      finsi
      i = i + 1
      boucler
    finsi
    i = i + 1
    si i > n
      PL_JETER_FORMAT(Q, "~ en fin de format")
    finsi
    && argument numérique : ~10|, ~*c, ~`-t
    locale num = nul
    locale remplissage = " "
    si f[i] = "*"
      num = PL_ENTIER_ARG(Q, la, ia)
      ia = ia + 1
      i = i + 1
    sinonsi f[i] = "`"
      remplissage = f[i + 1]
      i = i + 2
    sinon
      locale ch = ""
      tantque i <= n et PL_CHIFFRE(f[i])
        ch = ch + f[i]
        i = i + 1
      fintantque
      si ch <> ""
        num = nombre(ch)
      finsi
    finsi
    locale d = f[i]
    i = i + 1
    faire cas
    cas d = "w" ou d = "p" ou d = "q" ou d = "a"
      si ia > #la
        PL_JETER_FORMAT(Q, "pas assez d'arguments")
      finsi
      locale opt = {nv = vrai}
      si d = "q" ou d = "p"
        opt.q = vrai
      finsi
      si d = "a" et non PL_EST_ATOMIQUE(PL_D(la[ia]))
        si PL_EST_VAR(PL_D(la[ia]))
          PL_INSTANCIATION(Q)
        finsi
        PL_ERREUR_TYPE(Q, "atomic", la[ia])
      finsi
      res = res + PL_ECRIRE(P, la[ia], opt)
      ia = ia + 1
    cas d = "d" ou d = "D"
      si ia > #la
        PL_JETER_FORMAT(Q, "pas assez d'arguments")
      finsi
      locale v = PL_D(la[ia])
      ia = ia + 1
      si type(v) <> "nombre"
        PL_ERREUR_TYPE(Q, "integer", v)
      finsi
      locale neg = v < 0
      locale txt = chaine(sisinon(neg, -v, v))
      locale frac = ""
      si non estnul(num) et num > 0
        tantque longueur(txt) <= num
          txt = "0" + txt
        fintantque
        frac = "." + droite(txt, num)
        txt = gauche(txt, longueur(txt) - num)
      finsi
      si d = "D"
        locale g = ""
        tantque longueur(txt) > 3
          g = "," + droite(txt, 3) + g
          txt = gauche(txt, longueur(txt) - 3)
        fintantque
        txt = txt + g
      finsi
      res = res + sisinon(neg, "-", "") + txt + frac
    cas d = "f" ou d = "e" ou d = "g"
      si ia > #la
        PL_JETER_FORMAT(Q, "pas assez d'arguments")
      finsi
      locale v = PL_EVAL(Q, la[ia])
      ia = ia + 1
      locale x = PL_VALNUM(v)
      locale nd = sisinon(estnul(num), 6, num)
      si d = "f"
        res = res + PL_FIXE(x, nd)
      sinonsi d = "e"
        res = res + PL_EXPO(x, nd)
      sinon
        res = res + chaine(x)
      finsi
    cas d = "n"
      pour k = 1 a sisinon(estnul(num), 1, num)
        res = res + car(10)
      suivant
      seg = longueur(res)
      remplis = {}
      arret = 0
    cas d = "c"
      si ia > #la
        PL_JETER_FORMAT(Q, "pas assez d'arguments")
      finsi
      locale v = PL_D(la[ia])
      ia = ia + 1
      pour k = 1 a sisinon(estnul(num), 1, num)
        res = res + car(v)
      suivant
    cas d = "r" ou d = "R"
      locale v = PL_D(la[ia])
      ia = ia + 1
      res = res + PL_EN_BASE(v, sisinon(estnul(num), 8, num), d = "R")
    cas d = "s"
      res = res + PL_TEXTE_DE(Q, la[ia])
      ia = ia + 1
    cas d = "~"
      res = res + "~"
    cas d = "i"
      ia = ia + 1
    cas d = "t"
      inserer(remplis, {pos = longueur(res) - seg, c = remplissage})
    cas d = "|" ou d = "+"
      locale pr = PL_DERNIERE_LIGNE(res)
      locale col = longueur(res) - pr
      locale cible = col
      si d = "+"
        cible = arret + sisinon(estnul(num), 8, num)
      sinonsi non estnul(num)
        cible = num
      finsi
      locale manque = cible - col
      si manque > 0
        locale segment = droite(res, longueur(res) - seg)
        locale avant = gauche(res, seg)
        si #remplis = 0
          && sans ~t : texte à gauche (~|) ; à droite pour ~+ (colonne de nombres)
          si d = "+"
            segment = repliquer(" ", manque) + segment
          sinon
            segment = segment + repliquer(" ", manque)
          finsi
        sinon
          locale rp = remplis[1]
          segment = gauche(segment, rp.pos) + repliquer(rp.c, manque) + droite(segment, longueur(segment) - rp.pos)
        finsi
        res = avant + segment
      finsi
      arret = cible
      seg = longueur(res)
      remplis = {}
    autrement
      PL_JETER_FORMAT(Q, "directive inconnue ~" + d)
    fincas
  fintantque
  si ia <= #la
    PL_JETER_FORMAT(Q, "trop d'arguments")
  finsi
retourner res

fonction PL_DERNIERE_LIGNE(s)
  && longueur jusqu'au dernier saut de ligne inclus
  locale cs = caracteres(s)
  pour k = #cs a 1 pas -1
    si cs[k] = car(10)
      retourner k
    finsi
  suivant
retourner 0

fonction PL_ENTIER_ARG(Q, la, ia)
  locale v = PL_D(la[ia])
  si type(v) <> "nombre"
    PL_ERREUR_TYPE(Q, "integer", v)
  finsi
retourner v

procedure PL_JETER_FORMAT(Q, message)
  PL_JETER(Q, PL_C2("error", PL_C2("format", message, "[]"), PL_VAR(Q.P)))
retourner

fonction PL_FIXE(x, nd)
  && x avec nd décimales
  locale t = rogner(chaine(x, 60, nd))
  si nd = 0
    locale pr = position(".", t)
    si pr > 0
      t = gauche(t, pr - 1)
    finsi
  finsi
retourner t

fonction PL_EXPO(x, nd)
  && notation scientifique : 1.234560e+03
  si x = 0
    retourner PL_FIXE(0, nd) + "e+00"
  finsi
  locale neg = x < 0
  si neg
    x = -x
  finsi
  locale e = plancher(log(x) / log(10))
  locale m = x / (10 ^ e)
  si m >= 10
    m = m / 10
    e = e + 1
  finsi
  si m < 1
    m = m * 10
    e = e - 1
  finsi
  locale mt = PL_FIXE(m, nd)
  si gauche(mt, 2) = "10"
    m = m / 10
    e = e + 1
    mt = PL_FIXE(m, nd)
  finsi
  locale et = chaine(sisinon(e < 0, -e, e))
  si longueur(et) < 2
    et = "0" + et
  finsi
retourner sisinon(neg, "-", "") + mt + "e" + sisinon(e < 0, "-", "+") + et
