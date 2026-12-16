&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog : lecture des termes (syntaxe ISO) : analyse lexicale, puis analyse par priorités
&& d'opérateurs (table modifiable par op/3). Les suites d'opérateurs xfy de même priorité
&& (a, b, c, ... ou a ; b ; c) sont lues en boucle, sans récursion.

&& --- analyse lexicale ---------------------------------------------------------------------------

fonction PL_SYMBOLE(c)
retourner position(c, "+-*/^<>=~:.?@#&$") > 0 ou c = car(92)

fonction PL_CHIFFRE(c)
retourner position(c, "0123456789") > 0

fonction PL_MINUSCULE(c)
  si position(c, "abcdefghijklmnopqrstuvwxyz") > 0
    retourner vrai
  finsi
retourner code(c) > 127 et c = minuscule(c) et c <> majuscule(c)

fonction PL_MAJUSCULE(c)
  si position(c, "ABCDEFGHIJKLMNOPQRSTUVWXYZ_") > 0
    retourner vrai
  finsi
retourner code(c) > 127 et c = majuscule(c) et c <> minuscule(c)

fonction PL_ALNUM(c)
retourner PL_MINUSCULE(c) ou PL_MAJUSCULE(c) ou PL_CHIFFRE(c)

fonction PL_BLANC(c)
retourner c = " " ou c = car(10) ou c = car(13) ou c = car(9) ou c = car(12) ou c = car(11)

procedure PL_ERREUR_SYNTAXE(message, ligne)
  erreur "§syntaxe:" + message + sisinon(estnul(ligne), "", " (ligne " + chaine(ligne) + ")")
retourner

fonction PL_JETONS(texte)
  && Découpe un texte en jetons : {k, v, sp (blanc avant), fn (suivi de « ( »), q (cité), l (ligne)}
  && k : atome, var, ent, flt, chn ("..."), bq (`...`), p (ponctuation), fin, eof
  locale cs = caracteres(texte)
  locale n : entier = #cs
  locale r = {}
  locale i = 1
  locale ligne = 1
  locale sp = vrai
  tantque i <= n
    locale c = cs[i]
    && blancs et commentaires
    si PL_BLANC(c)
      si c = car(10)
        ligne = ligne + 1
      finsi
      sp = vrai
      i = i + 1
      boucler
    finsi
    si c = "%"
      tantque i <= n et cs[i] <> car(10)
        i = i + 1
      fintantque
      sp = vrai
      boucler
    finsi
    si c = "/" et i < n et cs[i + 1] = "*"
      i = i + 2
      tantque i <= n et non (cs[i] = "*" et i < n et cs[i + 1] = "/")
        si cs[i] = car(10)
          ligne = ligne + 1
        finsi
        i = i + 1
      fintantque
      i = i + 2
      sp = vrai
      boucler
    finsi
    locale jt = {k = "", v = "", sp = sp, l = ligne}
    sp = faux
    si PL_CHIFFRE(c)
      && nombres
      locale j = i
      si c = "0" et i < n et cs[i + 1] = "'"
        && 0'c : code d'un caractère
        j = i + 2
        si j <= n et cs[j] = car(92)
          locale esc = PL_ECHAPPEMENT(cs, j, n)
          jt.k = "ent"
          jt.v = esc.code
          i = esc.suite
        sinonsi j + 1 <= n et cs[j] = "'" et cs[j + 1] = "'"
          jt.k = "ent"
          jt.v = 39
          i = j + 2
        sinon
          jt.k = "ent"
          jt.v = code(cs[j])
          i = j + 1
        finsi
      sinonsi c = "0" et i < n et (cs[i + 1] = "x" ou cs[i + 1] = "o" ou cs[i + 1] = "b") et i + 1 < n et PL_HEXA_CHIFFRE(cs[i + 2], cs[i + 1])
        locale base_n : entier = sisinon(cs[i + 1] = "x", 16, sisinon(cs[i + 1] = "o", 8, 2))
        j = i + 2
        locale v = 0
        tantque j <= n et PL_HEXA_CHIFFRE(cs[j], cs[i + 1])
          v = v * base_n + position(minuscule(cs[j]), "0123456789abcdef") - 1
          j = j + 1
        fintantque
        jt.k = "ent"
        jt.v = v
        i = j
      sinon
        tantque j <= n et (PL_CHIFFRE(cs[j]) ou (cs[j] = "_" et j < n et PL_CHIFFRE(cs[j + 1])))
          j = j + 1
        fintantque
        locale flottant = faux
        si j < n et cs[j] = "." et PL_CHIFFRE(cs[j + 1])
          flottant = vrai
          j = j + 1
          tantque j <= n et PL_CHIFFRE(cs[j])
            j = j + 1
          fintantque
        finsi
        si j <= n et (cs[j] = "e" ou cs[j] = "E")
          locale k : entier = j + 1
          si k <= n et (cs[k] = "+" ou cs[k] = "-")
            k = k + 1
          finsi
          si k <= n et PL_CHIFFRE(cs[k])
            flottant = vrai
            j = k
            tantque j <= n et PL_CHIFFRE(cs[j])
              j = j + 1
            fintantque
          finsi
        finsi
        locale txt = remplacertexte(joindre(PL_TRANCHE(cs, i, j - 1), ""), "_", "")
        si flottant
          jt.k = "flt"
          jt.v = nombre(txt)
          && 1.0Inf, 1.5NaN (notation de SWI-Prolog)
          si j + 2 <= n et cs[j] = "I" et cs[j + 1] = "n" et cs[j + 2] = "f"
            jt.v = 1e308 * 10
            j = j + 3
          sinonsi j + 2 <= n et cs[j] = "N" et cs[j + 1] = "a" et cs[j + 2] = "N"
            jt.v = (1e308 * 10) - (1e308 * 10)
            j = j + 3
          finsi
        sinon
          jt.k = "ent"
          jt.v = nombre(txt)
        finsi
        i = j
      finsi
    sinonsi PL_MAJUSCULE(c)
      locale j = i
      tantque j <= n et PL_ALNUM(cs[j])
        j = j + 1
      fintantque
      jt.k = "var"
      jt.v = joindre(PL_TRANCHE(cs, i, j - 1), "")
      i = j
    sinonsi PL_MINUSCULE(c)
      locale j = i
      tantque j <= n et PL_ALNUM(cs[j])
        j = j + 1
      fintantque
      jt.k = "atome"
      jt.v = joindre(PL_TRANCHE(cs, i, j - 1), "")
      i = j
    sinonsi c = "'" ou c = '"' ou c = "`"
      locale lu = PL_CITE(cs, i, n, c)
      jt.k = sisinon(c = "'", "atome", sisinon(c = '"', "chn", "bq"))
      jt.v = lu.texte
      jt.q = vrai
      ligne = ligne + lu.lignes
      i = lu.suite
    sinonsi c = "(" ou c = ")" ou c = "[" ou c = "]" ou c = "{" ou c = "}" ou c = "," ou c = "|"
      si c = "|" et i < n et cs[i + 1] = "|"
        jt.k = "atome"
        jt.v = "||"
        i = i + 2
      sinon
        jt.k = "p"
        jt.v = c
        i = i + 1
      finsi
    sinonsi c = "!" ou c = ";"
      jt.k = "atome"
      jt.v = c
      i = i + 1
    sinonsi PL_SYMBOLE(c)
      locale j = i
      tantque j <= n et PL_SYMBOLE(cs[j])
        j = j + 1
      fintantque
      locale s = joindre(PL_TRANCHE(cs, i, j - 1), "")
      si s = "." et (j > n ou PL_BLANC(cs[j]) ou cs[j] = "%")
        jt.k = "fin"
        jt.v = "."
      sinon
        jt.k = "atome"
        jt.v = s
      finsi
      i = j
    sinon
      PL_ERREUR_SYNTAXE("caractère inattendu « " + c + " »", ligne)
    finsi
    && nom suivi immédiatement d'une parenthèse : notation fonctionnelle
    si jt.k = "atome" et i <= n et cs[i] = "("
      jt.fn = vrai
    finsi
    inserer(r, jt)
  fintantque
  inserer(r, {k = "eof", v = "", sp = vrai, l = ligne})
retourner r

fonction PL_HEXA_CHIFFRE(c, base_c)
  si base_c = "x"
    retourner position(minuscule(c), "0123456789abcdef") > 0
  finsi
  si base_c = "o"
    retourner position(c, "01234567") > 0
  finsi
retourner c = "0" ou c = "1"

fonction PL_TRANCHE(cs, i, j)
  locale r = {}
  pour k = i a j
    inserer(r, cs[k])
  suivant
retourner r

fonction PL_ECHAPPEMENT(cs, i, n)
  && séquence d'échappement commençant par \ en i : {code, suite} (code -1 : rien, \ en fin de ligne)
  locale c = cs[i + 1]
  locale r = {code = 0, suite = i + 2}
  faire cas
  cas c = "n"
    r.code = 10
  cas c = "t"
    r.code = 9
  cas c = "r"
    r.code = 13
  cas c = "a"
    r.code = 7
  cas c = "b"
    r.code = 8
  cas c = "f"
    r.code = 12
  cas c = "v"
    r.code = 11
  cas c = "e"
    r.code = 27
  cas c = "s"
    r.code = 32
  cas c = "0" et (i + 2 > n ou non PL_CHIFFRE(cs[i + 2]))
    r.code = 0
  cas c = car(10)
    r.code = -1
  cas c = "x"
    locale j = i + 2
    locale v = 0
    tantque j <= n et position(minuscule(cs[j]), "0123456789abcdef") > 0
      v = v * 16 + position(minuscule(cs[j]), "0123456789abcdef") - 1
      j = j + 1
    fintantque
    si j <= n et cs[j] = car(92)
      j = j + 1
    finsi
    r.code = v
    r.suite = j
  cas PL_CHIFFRE(c)
    locale j = i + 1
    locale v = 0
    tantque j <= n et position(cs[j], "01234567") > 0
      v = v * 8 + nombre(cs[j])
      j = j + 1
    fintantque
    si j <= n et cs[j] = car(92)
      j = j + 1
    finsi
    r.code = v
    r.suite = j
  autrement
    r.code = code(c)
  fincas
retourner r

fonction PL_CITE(cs, i, n, q)
  && texte cité commençant en i (délimiteur q) : {texte, suite, lignes}
  locale r = {}
  locale j = i + 1
  locale lignes : entier = 0
  tantque vrai
    si j > n
      PL_ERREUR_SYNTAXE("texte cité non terminé", nul)
    finsi
    locale c = cs[j]
    si c = q
      si j < n et cs[j + 1] = q
        inserer(r, q)
        j = j + 2
      sinon
        j = j + 1
        sortir
      finsi
    sinonsi c = car(92)
      locale e = PL_ECHAPPEMENT(cs, j, n)
      si e.code >= 0
        inserer(r, car(e.code))
      finsi
      si e.code = -1
        lignes = lignes + 1
      finsi
      j = e.suite
    sinon
      si c = car(10)
        lignes = lignes + 1
      finsi
      inserer(r, c)
      j = j + 1
    finsi
  fintantque
retourner {texte = joindre(r, ""), suite = j, lignes = lignes}

&& --- analyse syntaxique -----------------------------------------------------------------------

fonction PL_LECTEUR(P, texte)
  && état de lecture d'un texte : jetons, position, variables de la clause en cours
retourner {P = P, t = PL_JETONS(texte), i = 1, vars = {}, vnoms = {}, lp = 0}

fonction PL_FIN_TEXTE(R)
retourner R.t[R.i].k = "eof"

fonction PL_LIRE_CLAUSE(R)
  && Terme suivant (jusqu'au point final), ou nul en fin de texte. R.vnoms : {nom, var}...
  R.vars = {}
  R.vnoms = {}
  si R.t[R.i].k = "eof"
    retourner nul
  finsi
  locale t = PL_LIRE(R, 1200)
  locale j = R.t[R.i]
  si j.k <> "fin"
    PL_ERREUR_SYNTAXE("opérateur attendu après l'expression, « " + chaine(j.v) + " » trouvé", j.l)
  finsi
  R.i = R.i + 1
retourner t

procedure PL_SAUTER_CLAUSE(R)
  && après une erreur de syntaxe : jusqu'au point final suivant
  tantque R.t[R.i].k <> "fin" et R.t[R.i].k <> "eof"
    R.i = R.i + 1
  fintantque
  si R.t[R.i].k = "fin"
    R.i = R.i + 1
  finsi
retourner

fonction PL_OPINFIXE(P, j)
  && définition infixe {p, t, nom} du jeton j, ou nul
  si j.k = "p"
    si j.v = ","
      retourner {pr = 1000, t = "xfy", nom = ","}
    finsi
    si j.v = "|"
      retourner {pr = 1100, t = "xfy", nom = ";"}
    finsi
    retourner nul
  finsi
  si j.k <> "atome"
    retourner nul
  finsi
  locale o = P.ops[j.v]
  si estnul(o) ou estnul(o.inf)
    retourner nul
  finsi
retourner {pr = o.inf.pr, t = o.inf.t, nom = j.v}

fonction PL_LIRE(R, maxp)
  locale P = R.P
  locale g = PL_PRIMAIRE(R, maxp)
  locale gp = R.lp
  tantque vrai
    locale j = R.t[R.i]
    locale oi = PL_OPINFIXE(P, j)
    si non estnul(oi) et oi.pr <= maxp
      locale gauche_ = sisinon(oi.t = "yfx", oi.pr, oi.pr - 1)
      si gp <= gauche_
        R.i = R.i + 1
        si oi.t = "xfy"
          && chaîne a op b op c... de même priorité, associée à droite
          locale items = {g}
          locale noms = {oi.nom}
          tantque vrai
            inserer(items, PL_LIRE(R, oi.pr - 1))
            locale o2 = PL_OPINFIXE(P, R.t[R.i])
            si non estnul(o2) et o2.pr = oi.pr et o2.t = "xfy"
              inserer(noms, o2.nom)
              R.i = R.i + 1
            sinon
              sortir
            finsi
          fintantque
          locale d = items[#items]
          pour k = #items - 1 a 1 pas -1
            d = {f = noms[k], a = {items[k], d}}
          suivant
          g = d
        sinon
          locale dr = PL_LIRE(R, sisinon(oi.t = "xfx", oi.pr - 1, oi.pr - 1))
          g = {f = oi.nom, a = {g, dr}}
        finsi
        gp = oi.pr
        boucler
      finsi
    finsi
    && opérateur postfixe
    si j.k = "atome"
      locale o = P.ops[j.v]
      si non estnul(o) et non estnul(o.post) et o.post.pr <= maxp
        locale lim = sisinon(o.post.t = "yf", o.post.pr, o.post.pr - 1)
        si gp <= lim
          R.i = R.i + 1
          g = {f = j.v, a = {g}}
          gp = o.post.pr
          boucler
        finsi
      finsi
    finsi
    sortir
  fintantque
  R.lp = gp
retourner g

fonction PL_TERMINATEUR(j)
  && jeton qui ne peut pas commencer un terme
  si j.k = "fin" ou j.k = "eof"
    retourner vrai
  finsi
retourner j.k = "p" et (j.v = ")" ou j.v = "]" ou j.v = "}" ou j.v = "," ou j.v = "|")

procedure PL_ATTENDRE(R, v)
  locale j = R.t[R.i]
  si j.k <> "p" ou j.v <> v
    PL_ERREUR_SYNTAXE("« " + v + " » attendu, « " + chaine(j.v) + " » trouvé", j.l)
  finsi
  R.i = R.i + 1
retourner

fonction PL_VARIABLE_LUE(R, nom)
  si nom = "_"
    retourner PL_VAR(R.P)
  finsi
  pour i = 1 a #R.vnoms
    si R.vnoms[i].nom = nom
      R.vnoms[i].n = R.vnoms[i].n + 1
      retourner R.vnoms[i].var
    finsi
  suivant
  locale v = PL_VAR(R.P)
  inserer(R.vnoms, {nom = nom, var = v, n = 1})
retourner v

fonction PL_TEXTE_CITE(R, texte, mode)
  && "..." selon le drapeau double_quotes : codes, chars ou atom
  si mode = "atom"
    retourner texte
  finsi
  locale l = {}
  pour chaque c dans caracteres(texte)
    inserer(l, sisinon(mode = "chars", c, code(c)))
  suivant
retourner PL_LISTE(l, "[]")

fonction PL_PRIMAIRE(R, maxp)
  locale P = R.P
  locale j = R.t[R.i]
  R.lp = 0
  faire cas
  cas j.k = "ent"
    R.i = R.i + 1
    retourner j.v
  cas j.k = "flt"
    R.i = R.i + 1
    retourner {fl = j.v}
  cas j.k = "var"
    R.i = R.i + 1
    retourner PL_VARIABLE_LUE(R, j.v)
  cas j.k = "chn"
    R.i = R.i + 1
    retourner PL_TEXTE_CITE(R, j.v, P.drapeaux["double_quotes"])
  cas j.k = "bq"
    R.i = R.i + 1
    retourner PL_TEXTE_CITE(R, j.v, "codes")
  cas j.k = "p" et j.v = "("
    R.i = R.i + 1
    locale g = PL_LIRE(R, 1200)
    PL_ATTENDRE(R, ")")
    R.lp = 0
    retourner g
  cas j.k = "p" et j.v = "["
    R.i = R.i + 1
    si R.t[R.i].k = "p" et R.t[R.i].v = "]"
      R.i = R.i + 1
      retourner PL_APRES_ATOME(R, "[]", maxp)
    finsi
    locale el = {PL_LIRE(R, 999)}
    tantque R.t[R.i].k = "p" et R.t[R.i].v = ","
      R.i = R.i + 1
      inserer(el, PL_LIRE(R, 999))
    fintantque
    locale queue = "[]"
    si R.t[R.i].k = "p" et R.t[R.i].v = "|"
      R.i = R.i + 1
      queue = PL_LIRE(R, 999)
    finsi
    PL_ATTENDRE(R, "]")
    R.lp = 0
    retourner PL_LISTE(el, queue)
  cas j.k = "p" et j.v = "{"
    R.i = R.i + 1
    si R.t[R.i].k = "p" et R.t[R.i].v = "}"
      R.i = R.i + 1
      retourner PL_APRES_ATOME(R, "{}", maxp)
    finsi
    locale g = PL_LIRE(R, 1200)
    PL_ATTENDRE(R, "}")
    R.lp = 0
    retourner {f = "{}", a = {g}}
  cas j.k = "atome"
    R.i = R.i + 1
    locale nom = j.v
    && notation fonctionnelle f(...)
    si j.fn = vrai
      R.i = R.i + 1
      locale args = {PL_LIRE(R, 999)}
      tantque R.t[R.i].k = "p" et R.t[R.i].v = ","
        R.i = R.i + 1
        inserer(args, PL_LIRE(R, 999))
      fintantque
      PL_ATTENDRE(R, ")")
      R.lp = 0
      retourner {f = nom, a = args}
    finsi
    locale suiv = R.t[R.i]
    && nombre négatif : « - » collé à un nombre
    si nom = "-" et j.q <> vrai et (suiv.k = "ent" ou suiv.k = "flt") et non suiv.sp
      R.i = R.i + 1
      si suiv.k = "ent"
        retourner -suiv.v
      finsi
      retourner {fl = -suiv.v}
    finsi
    && opérateur préfixe
    locale o = P.ops[nom]
    si j.q <> vrai et non estnul(o) et non estnul(o.pre)
      si PL_TERMINATEUR(suiv)
        R.lp = sisinon(o.pre.pr <= maxp, o.pre.pr, 0)
        retourner nom
      finsi
      && suivi d'un opérateur infixe : c'est un atome (« - = x »), sauf si cet opérateur
      && peut aussi commencer un terme (préfixe) ou s'il est suivi de « ( »
      locale oi = PL_OPINFIXE(P, suiv)
      si non estnul(oi) et suiv.k = "atome" et suiv.fn <> vrai
        locale o3 = P.ops[suiv.v]
        si estnul(o3.pre)
          R.lp = 0
          retourner nom
        finsi
      finsi
      locale pp = o.pre.pr
      si pp > maxp
        pp = 999
      finsi
      locale argmax = sisinon(o.pre.t = "fy", pp, pp - 1)
      locale arg = PL_LIRE(R, argmax)
      R.lp = pp
      retourner {f = nom, a = {arg}}
    finsi
    retourner PL_APRES_ATOME(R, nom, maxp)
  fincas
  si j.k = "fin" ou j.k = "eof"
    PL_ERREUR_SYNTAXE("fin de clause inattendue", j.l)
  finsi
  PL_ERREUR_SYNTAXE("terme attendu, « " + chaine(j.v) + " » trouvé", j.l)
retourner nul

fonction PL_APRES_ATOME(R, nom, maxp)
  && un atome qui est un opérateur prend sa priorité (sauf entre parenthèses ou en argument)
  locale o = R.P.ops[nom]
  R.lp = 0
  si non estnul(o)
    locale pr = 0
    si non estnul(o.inf)
      pr = o.inf.pr
    finsi
    si non estnul(o.pre) et o.pre.pr > pr
      pr = o.pre.pr
    finsi
    si pr <= maxp
      R.lp = 0
    finsi
  finsi
retourner nom

fonction PL_LIRE_TEXTE(P, texte)
  && un seul terme ; le point final est facultatif. Renvoie {terme, vnoms}
  locale t = rogner(texte)
  locale n : entier = longueur(t)
  si n = 0 ou non finitpar(t, ".") ou (n >= 2 et PL_SYMBOLE(souschaine(t, n - 1, 1)))
    t = t + " ."
  finsi
  locale R = PL_LECTEUR(P, t + " ")
  locale terme = PL_LIRE_CLAUSE(R)
  si estnul(terme)
    PL_ERREUR_SYNTAXE("terme vide", nul)
  finsi
  si non PL_FIN_TEXTE(R)
    PL_ERREUR_SYNTAXE("un seul terme attendu", nul)
  finsi
retourner {terme = terme, vnoms = R.vnoms}
