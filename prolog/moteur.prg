&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog : base de clauses, compilation des clauses, moteur de résolution SLD.
&&
&& Le moteur est une boucle (sans récursion Lexis+) sur :
&&   - une liste de buts (cellules {g = but, s = suivante, c = hauteur de coupure}) ;
&&   - une pile de points de choix (clauses restantes, alternatives, findall, catch...) ;
&&   - une piste des variables liées, défaite au retour arrière.
&& La coupure ramène la pile des points de choix à la hauteur qu'elle avait à l'appel du
&& prédicat. Les clauses sont compilées : leurs variables deviennent des emplacements {ph = k}
&& remplis à l'unification de la tête ; les sous-termes clos sont partagés.

&& --- compilation des clauses ------------------------------------------------------------------

fonction PL_MOTIF(t, carte, compte)
  && terme -> motif (variables -> {ph = k}) ; compte.n : nombre d'emplacements
  t = PL_D(t)
  si type(t) <> "table" ou non estnul(t.fl)
    retourner t
  finsi
  si t.v = vrai
    si estnul(carte[t.id])
      compte.n = compte.n + 1
      carte[t.id] = {ph = compte.n}
    finsi
    retourner carte[t.id]
  finsi
  locale sommet = {f = t.f, a = {}}
  locale noeuds = {sommet}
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
          compte.n = compte.n + 1
          carte[u.id] = {ph = compte.n}
        finsi
        dst[i] = carte[u.id]
      sinon
        locale nd = {f = u.f, a = {}}
        dst[i] = nd
        inserer(noeuds, nd)
        inserer(pile, {u, nd})
      finsi
    suivant
  fintantque
  && sous-termes clos (sans emplacement) : marqués g, partagés à l'instanciation
  pour k = #noeuds a 1 pas -1
    locale nd = noeuds[k]
    locale clos = vrai
    pour i = 1 a #nd.a
      locale u = nd.a[i]
      si type(u) = "table"
        si non estnul(u.ph)
          clos = faux
        sinonsi non estnul(u.f) et u.g <> vrai
          clos = faux
        finsi
      finsi
    suivant
    si clos
      nd.g = vrai
    finsi
  suivant
retourner sommet

fonction PL_INST(P, m, F)
  && motif -> terme (emplacements -> variables du cadre F, créées au besoin)
  si type(m) <> "table"
    retourner m
  finsi
  si non estnul(m.f) et m.g <> vrai
    retourner PL_INST_R(P, m, F, 0)
  finsi
retourner PL_INST_P(P, m, F)

fonction PL_INST_R(P, m, F, prof)
  && version récursive (rapide) pour les motifs peu profonds ; au-delà : pile explicite
  si prof > 40
    retourner PL_INST_P(P, m, F)
  finsi
  locale src = m.a
  locale dst = {}
  pour i = 1 a #src
    locale u = src[i]
    si type(u) <> "table"
      dst[i] = u
    sinonsi non estnul(u.ph)
      locale v = F[u.ph]
      si estnul(v)
        P.nv = P.nv + 1
        v = {v = vrai, id = P.nv}
        F[u.ph] = v
      finsi
      dst[i] = v
    sinonsi estnul(u.f) ou u.g = vrai
      dst[i] = u
    sinon
      dst[i] = PL_INST_R(P, u, F, prof + 1)
    finsi
  suivant
retourner {f = m.f, a = dst}

fonction PL_INST_P(P, m, F)
  si type(m) <> "table"
    retourner m
  finsi
  si non estnul(m.ph)
    locale v = F[m.ph]
    si estnul(v)
      v = PL_VAR(P)
      F[m.ph] = v
    finsi
    retourner v
  finsi
  si estnul(m.f) ou m.g = vrai
    retourner m
  finsi
  locale sommet = {f = m.f, a = {}}
  locale pile = {{m, sommet}}
  tantque #pile > 0
    locale e = pile[#pile]
    retirer de pile position #pile
    locale src = e[1].a
    locale dst = e[2].a
    pour i = 1 a #src
      locale u = src[i]
      si type(u) <> "table"
        dst[i] = u
      sinonsi non estnul(u.ph)
        locale v = F[u.ph]
        si estnul(v)
          v = PL_VAR(P)
          F[u.ph] = v
        finsi
        dst[i] = v
      sinonsi estnul(u.f) ou u.g = vrai
        dst[i] = u
      sinon
        locale nd = {f = u.f, a = {}}
        dst[i] = nd
        inserer(pile, {u, nd})
      finsi
    suivant
  fintantque
retourner sommet

fonction PL_IDX(t)
  && indexation du premier argument : {g = genre (a, n, f, c), v = valeur, n = arité} ; nul : variable
  t = PL_D(t)
  locale ty = type(t)
  si ty = "chaine"
    retourner {g = "a", v = t}
  finsi
  si ty = "nombre"
    retourner {g = "n", v = t}
  finsi
  si non estnul(t.ph) ou t.v = vrai
    retourner nul
  finsi
  si non estnul(t.fl)
    retourner {g = "f", v = t.fl}
  finsi
retourner {g = "c", v = t.f, n = #t.a}

fonction PL_CK(m)
  && « nom/arité » d'un but (motif ou terme)
  si type(m) = "chaine"
    retourner m + "/0"
  finsi
  si type(m) = "table" et non estnul(m.f)
    retourner m.f + "/" + chaine(#m.a)
  finsi
retourner nul

fonction PL_COMPILER(Q, terme)
  && clause -> {nom, ar, tete (motifs des arguments), corps (motifs des buts), cks (clés des buts),
  &&   ig / iv / ia (indexation du premier argument)}
  locale P = Q.P
  terme = PL_D(terme)
  locale tete = terme
  locale corps = "true"
  si PL_EST_COMP(terme) et terme.f = ":-" et #terme.a = 2
    tete = PL_D(terme.a[1])
    corps = PL_D(terme.a[2])
  finsi
  si PL_EST_VAR(tete)
    PL_INSTANCIATION(Q)
  finsi
  si non PL_EST_APPELABLE(tete)
    PL_ERREUR_TYPE(Q, "callable", tete)
  finsi
  locale carte = {}
  locale compte = {n = 0}
  locale args = {}
  locale nom = tete
  si PL_EST_COMP(tete)
    nom = tete.f
    pour i = 1 a #tete.a
      inserer(args, PL_MOTIF(tete.a[i], carte, compte))
    suivant
  finsi
  && corps aplati : (A, (B, C)) -> {A, B, C} ; variable X -> call(X)
  locale buts = {}
  locale pile = {corps}
  tantque #pile > 0
    locale b = PL_D(pile[#pile])
    retirer de pile position #pile
    si PL_EST_COMP(b) et b.f = "," et #b.a = 2
      inserer(pile, b.a[2])
      inserer(pile, b.a[1])
    sinonsi PL_EST_VAR(b)
      inserer(buts, PL_MOTIF({f = "call", a = {b}}, carte, compte))
    sinonsi PL_EST_NOMBRE(b)
      PL_ERREUR_TYPE(Q, "callable", corps)
    sinonsi non (type(b) = "chaine" et b = "true")
      inserer(buts, PL_MOTIF(b, carte, compte))
    finsi
  fintantque
  locale cl = {nom = nom, ar = #args, tete = args, corps = buts, nv = compte.n, cks = {}}
  pour i = 1 a #buts
    cl.cks[i] = PL_CK(buts[i])
  suivant
  si #args > 0
    locale ix = PL_IDX(args[1])
    si non estnul(ix)
      cl.ig = ix.g
      cl.iv = ix.v
      cl.ia = ix.n
    finsi
  finsi
retourner cl

fonction PL_DECOMPILER(P, cl)
  && clause compilée -> terme Tête :- Corps (variables nouvelles)
  locale F = {}
  locale args = {}
  pour i = 1 a #cl.tete
    inserer(args, PL_INST(P, cl.tete[i], F))
  suivant
  locale tete = cl.nom
  si #args > 0
    tete = {f = cl.nom, a = args}
  finsi
  locale corps = "true"
  si #cl.corps > 0
    corps = PL_INST(P, cl.corps[#cl.corps], F)
    pour i = #cl.corps - 1 a 1 pas -1
      corps = {f = ",", a = {PL_INST(P, cl.corps[i], F), corps}}
    suivant
  finsi
retourner {tete = tete, corps = corps}

fonction PL_UNIF_TETE(Q, motifs, args, F)
  && unifie les arguments d'un but avec les motifs de la tête d'une clause
  locale P = Q.P
  pour i = 1 a #motifs
    locale m = motifs[i]
    locale t = args[i]
    locale tm = type(m)
    si tm = "table" et non estnul(m.ph)
      locale v = F[m.ph]
      si estnul(v)
        F[m.ph] = t
      sinonsi non PL_UNIF(Q, v, t, faux)
        retourner faux
      finsi
    sinon
      tantque type(t) = "table" et non estnul(t.b)
        t = t.b
      fintantque
      locale tt = type(t)
      si tt = "table" et t.v = vrai
        PL_LIER(Q, t, PL_INST(P, m, F))
      sinonsi tm = "chaine" ou tm = "nombre"
        si tt <> tm ou t <> m
          retourner faux
        finsi
      sinonsi tt <> "table"
        retourner faux
      sinonsi non estnul(m.fl)
        si estnul(t.fl) ou t.fl <> m.fl
          retourner faux
        finsi
      sinonsi estnul(t.f) ou t.f <> m.f ou #t.a <> #m.a
        retourner faux
      sinonsi m.g = vrai
        si non PL_UNIF(Q, m, t, faux)
          retourner faux
        finsi
      sinonsi non PL_UNIF_SOUS(Q, m, t, F)
        retourner faux
      finsi
    finsi
  suivant
retourner vrai

fonction PL_UNIF_SOUS(Q, m0, t0, F)
  && motif composé (même foncteur que t0) : arguments, avec une pile pour les sous-termes
  locale P = Q.P
  locale sm = {}
  locale st = {}
  locale n : entier = 0
  pour i = #m0.a a 1 pas -1
    n = n + 1
    sm[n] = m0.a[i]
    st[n] = t0.a[i]
  suivant
  tantque n > 0
    locale m = sm[n]
    locale t = st[n]
    n = n - 1
    locale tm = type(m)
    si tm = "table" et non estnul(m.ph)
      locale v = F[m.ph]
      si estnul(v)
        F[m.ph] = t
      sinonsi non PL_UNIF(Q, v, t, faux)
        retourner faux
      finsi
    sinon
      tantque type(t) = "table" et non estnul(t.b)
        t = t.b
      fintantque
      locale tt = type(t)
      si tt = "table" et t.v = vrai
        PL_LIER(Q, t, PL_INST(P, m, F))
      sinonsi tm = "chaine" ou tm = "nombre"
        si tt <> tm ou t <> m
          retourner faux
        finsi
      sinonsi tt <> "table"
        retourner faux
      sinonsi non estnul(m.fl)
        si estnul(t.fl) ou t.fl <> m.fl
          retourner faux
        finsi
      sinonsi estnul(t.f) ou t.f <> m.f ou #t.a <> #m.a
        retourner faux
      sinonsi m.g = vrai
        si non PL_UNIF(Q, m, t, faux)
          retourner faux
        finsi
      sinon
        pour i = #m.a a 1 pas -1
          n = n + 1
          sm[n] = m.a[i]
          st[n] = t.a[i]
        suivant
      finsi
    finsi
  fintantque
retourner vrai

&& --- base de clauses ----------------------------------------------------------------------------

fonction PL_PREDICAT(P, nom, ar, creer)
  locale ck = nom + "/" + chaine(ar)
  locale pr = P.preds[ck]
  si estnul(pr) et creer
    pr = {nom = nom, ar = ar, ck = ck, clauses = {}, dyn = faux, sys = faux, morts = 0}
    P.preds[ck] = pr
  finsi
retourner pr

fonction PL_EST_PREDEFINI(ck)
retourner non estnul(PLG.disp[ck])

procedure PL_AJOUTER(Q, terme, debut_, source)
  && ajoute une clause (assertz, ou asserta si debut_)
  locale P = Q.P
  locale cl = PL_COMPILER(Q, terme)
  locale ck = cl.nom + "/" + chaine(cl.ar)
  si PL_EST_PREDEFINI(ck)
    PL_JETER(Q, PL_C2("error", PL_C("permission_error", {"modify", "static_procedure", PL_C2("/", cl.nom, cl.ar)}), PL_VAR(P)))
  finsi
  locale pr = PL_PREDICAT(P, cl.nom, cl.ar, vrai)
  si pr.sys
    si estnul(source)
      PL_JETER(Q, PL_C2("error", PL_C("permission_error", {"modify", "static_procedure", PL_C2("/", cl.nom, cl.ar)}), PL_VAR(P)))
    finsi
    && un programme redéfinit un prédicat de la bibliothèque : la définition du programme remplace
    pr.sys = faux
    pr.clauses = {}
  finsi
  && rechargement d'un fichier : ses anciennes clauses sont remplacées
  si non estnul(source) et non estnul(Q.charge)
    si Q.charge.vus[ck] <> vrai
      Q.charge.vus[ck] = vrai
      si pr.source = source
        pr.clauses = {}
      finsi
      pr.source = source
    finsi
  finsi
  P.gen = P.gen + 1
  cl.ne = P.gen
  si debut_
    && nouvelle liste : les parcours en cours gardent l'ancienne
    locale l = {cl}
    pour i = 1 a #pr.clauses
      inserer(l, pr.clauses[i])
    suivant
    pr.clauses = l
  sinon
    inserer(pr.clauses, cl)
  finsi
retourner

procedure PL_TUER(P, pr, cl)
  && retire une clause (vue logique : les parcours en cours la voient encore)
  P.gen = P.gen + 1
  cl.mort = P.gen
  pr.morts = pr.morts + 1
  si pr.morts > 32 et pr.morts * 2 > #pr.clauses
    locale l = {}
    pour i = 1 a #pr.clauses
      si estnul(pr.clauses[i].mort)
        inserer(l, pr.clauses[i])
      finsi
    suivant
    pr.clauses = l
    pr.morts = 0
  finsi
retourner

fonction PL_VISIBLE(cl, gen)
retourner cl.ne <= gen et (estnul(cl.mort) ou cl.mort > gen)

&& --- requêtes ---------------------------------------------------------------------------------------

fonction PL_REQUETE(P, but)
  locale Q = {P = P, piste = {}, pile = {}, balle = nul, exception = nul, arret = faux, etat = "pret"}
  Q.buts = {g = but, s = nul, c = 0}
  Q.debut_inf = P.inferences
retourner Q

fonction PL_SOLUTION(Q)
  && solution suivante : "succes", "echec", "exception" (Q.exception), "arret" (halt)
  si Q.etat = "fini"
    retourner "echec"
  finsi
  si Q.etat = "succes"
    si non PL_RETOUR(Q)
      Q.etat = "fini"
      retourner "echec"
    finsi
  finsi
  locale r = PL_RESOUDRE(Q)
  si r = "succes"
    Q.etat = "succes"
  sinon
    Q.etat = "fini"
  finsi
  PL_VIDER_SORTIE(Q.P)
retourner r

fonction PL_RESOUDRE(Q)
  locale P = Q.P
  tantque vrai
    locale cell = Q.buts
    si estnul(cell)
      retourner "succes"
    finsi
    Q.buts = cell.s
    locale ok = vrai
    si non estnul(cell.sp)
      ok = PL_SPECIAL(Q, cell)
    sinon
      P.inferences = P.inferences + 1
      si non estnul(P.limite) et P.inferences - Q.debut_inf > P.limite
        Q.balle = PL_C2("error", PL_C1("resource_error", "inferences"), "limite")
        ok = faux
      sinon
        ok = PL_APPELER(Q, PL_D(cell.g), cell)
      finsi
    finsi
    si Q.arret
      retourner "arret"
    finsi
    si non estnul(Q.balle)
      si non PL_LANCER(Q)
        retourner "exception"
      finsi
    sinonsi non ok
      si non PL_RETOUR(Q)
        retourner "echec"
      finsi
    finsi
  fintantque
retourner "echec"

procedure PL_COUPER(Q, h)
  locale pile = Q.pile
  locale n : entier = #pile
  tantque n > h
    retirer de pile position n
    n = n - 1
  fintantque
retourner

procedure PL_EMPILER(Q, cp)
  cp.tr = #Q.piste
  cp.vm = Q.P.nv
  inserer(Q.pile, cp)
retourner

fonction PL_SPECIAL(Q, cell)
  locale sp = cell.sp
  faire cas
  cas sp = "ite"
    PL_COUPER(Q, cell.h)
    retourner vrai
  cas sp = "soft"
    cell.cp.mort = vrai
    retourner vrai
  cas sp = "cutfail"
    PL_COUPER(Q, cell.h)
    retourner faux
  cas sp = "collect"
    inserer(cell.cp.res, PL_COPIER(Q.P, cell.cp.tmpl, nul))
    retourner faux
  cas sp = "catchexit"
    locale cp = cell.cp
    locale n : entier = #Q.pile
    si n > 0 et Q.pile[n] = cp
      retirer de Q.pile position n
    sinon
      cp.actif = faux
      PL_EMPILER(Q, {k = "react", cible = cp})
    finsi
    retourner vrai
  fincas
retourner vrai

fonction PL_APPELER(Q, g, cell)
  locale P = Q.P
  locale ty = type(g)
  locale args = PLG.vide
  locale ck = cell.ck
  si ty = "table"
    si g.v = vrai
      Q.cour = "call/1"
      PL_BALLE_INSTANCIATION(Q)
      retourner faux
    finsi
    si estnul(g.f)
      Q.balle = PL_ERREUR_TERME(Q, PL_C2("type_error", "callable", g))
      retourner faux
    finsi
    args = g.a
    si estnul(ck)
      ck = g.f + "/" + chaine(#args)
    finsi
  sinonsi ty = "nombre"
    Q.balle = PL_ERREUR_TERME(Q, PL_C2("type_error", "callable", g))
    retourner faux
  sinonsi estnul(ck)
    ck = g + "/0"
  finsi
  locale d = PLG.disp[ck]
  si non estnul(d)
    locale dk = d.k
    si dk = "c"
      retourner PL_CONTROLE(Q, d.v, g, args, cell)
    finsi
    locale f = d.v
    Q.cour = ck
    si dk = "d"
      && prédéfini déterministe
      locale r = faux
      essayer
        r = f(Q, args)
      capturer msg
        PL_CAPTURE(Q, msg)
        retourner faux
      finessayer
      retourner r = vrai
    finsi
    && prédéfini non déterministe
    locale cp = {k = "gen", fn = f, args = args, etat = nul, suite = Q.buts}
    PL_EMPILER(Q, cp)
    locale r = nul
    essayer
      r = f(Q, args, nul)
    capturer msg
      PL_CAPTURE(Q, msg)
      retourner faux
    finessayer
    si estnul(r) ou r.der = vrai
      PL_RETIRER_CP(Q, cp)
    sinon
      cp.etat = r
    finsi
    retourner non estnul(r)
  finsi
  && prédicats de la base
  locale pr = P.preds[ck]
  si estnul(pr)
    si P.drapeaux["unknown"] = "fail"
      retourner faux
    finsi
    locale na = PL_NOM(g)
    Q.balle = PL_ERREUR_TERME(Q, PL_C2("existence_error", "procedure", PL_C2("/", na[1], na[2])))
    retourner faux
  finsi
  locale st = {k = "clauses", args = args, cls = pr.clauses, i = 1, gen = P.gen, suite = Q.buts, h = #Q.pile, surpile = faux}
  st.tr = #Q.piste
  st.vm = P.nv
  si #args > 0
    locale t1 = args[1]
    tantque type(t1) = "table" et non estnul(t1.b)
      t1 = t1.b
    fintantque
    locale ty1 = type(t1)
    si ty1 = "chaine"
      st.ig = "a"
      st.iv = t1
    sinonsi ty1 = "nombre"
      st.ig = "n"
      st.iv = t1
    sinonsi non estnul(t1.f)
      st.ig = "c"
      st.iv = t1.f
      st.ia = #t1.a
    sinonsi non estnul(t1.fl)
      st.ig = "f"
      st.iv = t1.fl
    finsi
  finsi
retourner PL_CLAUSES(Q, st)

procedure PL_RETIRER_CP(Q, cp)
  locale n : entier = #Q.pile
  si n > 0 et Q.pile[n] = cp
    retirer de Q.pile position n
  finsi
retourner

fonction PL_SUIVANTE(st, i)
  && prochaine clause visible dont le premier argument est compatible
  locale cls = st.cls
  locale n : entier = #cls
  locale ig = st.ig
  locale gen = st.gen
  tantque i <= n
    locale cl = cls[i]
    si cl.ne <= gen et (estnul(cl.mort) ou cl.mort > gen)
      si estnul(ig) ou estnul(cl.ig)
        retourner i
      finsi
      si cl.ig = ig et cl.iv = st.iv
        si ig <> "c" ou cl.ia = st.ia
          retourner i
        finsi
      finsi
    finsi
    i = i + 1
  fintantque
retourner 0

fonction PL_CLAUSES(Q, st)
  locale P = Q.P
  tantque vrai
    locale j = PL_SUIVANTE(st, st.i)
    si j = 0
      si st.surpile
        PL_RETIRER_CP(Q, st)
        st.surpile = faux
      finsi
      retourner faux
    finsi
    locale k = PL_SUIVANTE(st, j + 1)
    si k > 0
      st.i = k
      si non st.surpile
        inserer(Q.pile, st)
        st.surpile = vrai
      finsi
    sinonsi st.surpile
      PL_RETIRER_CP(Q, st)
      st.surpile = faux
    finsi
    locale cl = st.cls[j]
    locale F = {}
    si PL_UNIF_TETE(Q, cl.tete, st.args, F)
      locale buts = st.suite
      locale corps = cl.corps
      locale cks = cl.cks
      pour i = #corps a 1 pas -1
        buts = {g = PL_INST(P, corps[i], F), s = buts, c = st.h, ck = cks[i]}
      suivant
      Q.buts = buts
      retourner vrai
    finsi
    PL_DEFAIRE(Q, st.tr)
    si k = 0
      retourner faux
    finsi
  fintantque
retourner faux

fonction PL_RETOUR(Q)
  && retour arrière jusqu'au dernier point de choix qui offre une alternative
  tantque vrai
    locale n : entier = #Q.pile
    si n = 0
      retourner faux
    finsi
    locale cp = Q.pile[n]
    PL_DEFAIRE(Q, cp.tr)
    locale k = cp.k
    si k = "clauses"
      si PL_CLAUSES(Q, cp)
        retourner vrai
      finsi
    sinonsi k = "gen"
      locale r = nul
      Q.cour = nul
      essayer
        r = cp.fn(Q, cp.args, cp.etat)
      capturer msg
        PL_CAPTURE(Q, msg)
        PL_RETIRER_CP(Q, cp)
        si PL_LANCER(Q)
          retourner vrai
        finsi
        retourner faux
      finessayer
      si estnul(r) ou r.der = vrai
        PL_RETIRER_CP(Q, cp)
      sinon
        cp.etat = r
      finsi
      si non estnul(r)
        Q.buts = cp.suite
        retourner vrai
      finsi
    sinon
      retirer de Q.pile position n
      faire cas
      cas k = "alt"
        si cp.mort <> vrai
          Q.buts = cp.buts
          retourner vrai
        finsi
      cas k = "findall"
        locale l = PL_LISTE(cp.res, cp.queue)
        si PL_UNIFIER(Q, l, cp.liste)
          Q.buts = cp.suite
          retourner vrai
        finsi
      cas k = "react"
        cp.cible.actif = vrai
      fincas
    finsi
  fintantque
retourner faux

fonction PL_LANCER(Q)
  && exception Q.balle : remonte jusqu'à un catch/3 dont le motif s'unifie
  locale balle = Q.balle
  Q.balle = nul
  tantque #Q.pile > 0
    locale n : entier = #Q.pile
    locale cp = Q.pile[n]
    retirer de Q.pile position n
    si cp.k = "catch" et cp.actif <> faux
      PL_DEFAIRE(Q, cp.tr)
      locale h : entier = #Q.piste
      si PL_UNIFIER(Q, cp.catcher, balle)
        Q.buts = {g = cp.recup, s = cp.suite, c = cp.c}
        retourner vrai
      finsi
      PL_DEFAIRE(Q, h)
    finsi
  fintantque
  PL_DEFAIRE(Q, 0)
  Q.exception = balle
retourner faux

procedure PL_CAPTURE(Q, msg)
  && erreur Lexis+ pendant un prédéfini : exception Prolog (déjà posée, ou erreur système)
  si estnul(Q.balle)
    si commencepar(msg, "§syntaxe:")
      Q.balle = PL_ERREUR_TERME(Q, PL_C1("syntax_error", droite(msg, longueur(msg) - 9)))
    sinonsi non contient(msg, "§exception")
      Q.balle = PL_ERREUR_TERME(Q, PL_C1("system_error", msg))
    finsi
  finsi
retourner

&& --- structures de contrôle ------------------------------------------------------------------------

fonction PL_CONTROLE(Q, ctl, g, args, cell)
  locale P = Q.P
  faire cas
  cas ctl = "true"
    retourner vrai
  cas ctl = "fail"
    retourner faux
  cas ctl = "et"
    Q.buts = {g = args[1], s = {g = args[2], s = Q.buts, c = cell.c}, c = cell.c}
    retourner vrai
  cas ctl = "coupe"
    PL_COUPER(Q, cell.c)
    retourner vrai
  cas ctl = "ou"
    locale gauche_ = PL_D(args[1])
    si PL_EST_COMP(gauche_) et #gauche_.a = 2 et gauche_.f = "->"
      retourner PL_SI(Q, gauche_.a[1], gauche_.a[2], args[2], cell, faux)
    finsi
    si PL_EST_COMP(gauche_) et #gauche_.a = 2 et gauche_.f = "*->"
      retourner PL_SI(Q, gauche_.a[1], gauche_.a[2], args[2], cell, vrai)
    finsi
    PL_EMPILER(Q, {k = "alt", buts = {g = args[2], s = Q.buts, c = cell.c}})
    Q.buts = {g = gauche_, s = Q.buts, c = cell.c}
    retourner vrai
  cas ctl = "si"
    retourner PL_SI(Q, args[1], args[2], "fail", cell, faux)
  cas ctl = "sisouple"
    Q.buts = {g = args[1], s = {g = args[2], s = Q.buts, c = cell.c}, c = #Q.pile}
    retourner vrai
  cas ctl = "non"
    locale h = #Q.pile
    PL_EMPILER(Q, {k = "alt", buts = Q.buts})
    Q.buts = {g = args[1], s = {sp = "cutfail", h = h}, c = h + 1}
    retourner vrai
  cas ctl = "call"
    locale but = PL_D(args[1])
    si #args > 1
      locale extra = {}
      pour i = 2 a #args
        inserer(extra, args[i])
      suivant
      but = PL_AJOUTER_ARGS(Q, but, extra)
      si estnul(but)
        retourner faux
      finsi
    sinonsi PL_EST_VAR(but)
      PL_BALLE_INSTANCIATION(Q)
      retourner faux
    sinonsi non PL_EST_APPELABLE(but)
      Q.balle = PL_ERREUR_TERME(Q, PL_C2("type_error", "callable", but))
      retourner faux
    finsi
    Q.buts = {g = but, s = Q.buts, c = #Q.pile}
    retourner vrai
  cas ctl = "findall"
    locale cp = {k = "findall", res = {}, tmpl = args[1], liste = args[3], queue = "[]", suite = Q.buts}
    si #args = 4
      cp.queue = args[4]
    finsi
    PL_EMPILER(Q, cp)
    Q.buts = {g = args[2], s = {sp = "collect", cp = cp}, c = #Q.pile}
    retourner vrai
  cas ctl = "forall"
    && forall(C, A) :- \+ (C, \+ A)
    locale h = #Q.pile
    PL_EMPILER(Q, {k = "alt", buts = Q.buts})
    Q.buts = {g = {f = ",", a = {args[1], {f = "\+", a = {args[2]}}}}, s = {sp = "cutfail", h = h}, c = h + 1}
    retourner vrai
  cas ctl = "catch"
    locale cp = {k = "catch", catcher = args[2], recup = args[3], suite = Q.buts, c = cell.c, actif = vrai}
    PL_EMPILER(Q, cp)
    Q.buts = {g = args[1], s = {sp = "catchexit", cp = cp, s = Q.buts}, c = #Q.pile}
    retourner vrai
  cas ctl = "throw"
    locale b = PL_D(args[1])
    si PL_EST_VAR(b)
      Q.cour = "throw/1"
      PL_BALLE_INSTANCIATION(Q)
      retourner faux
    finsi
    Q.balle = PL_COPIER(P, b, nul)
    retourner faux
  cas ctl = "halt"
    Q.arret = vrai
    retourner vrai
  fincas
retourner faux

fonction PL_SI(Q, cond, alors, sinon_, cell, souple)
  locale h : entier = #Q.pile
  locale cp = {k = "alt", buts = {g = sinon_, s = Q.buts, c = cell.c}}
  PL_EMPILER(Q, cp)
  locale suite = {g = alors, s = Q.buts, c = cell.c}
  si souple
    Q.buts = {g = cond, s = {sp = "soft", cp = cp, s = suite}, c = h + 1}
  sinon
    Q.buts = {g = cond, s = {sp = "ite", h = h, s = suite}, c = h + 1}
  finsi
retourner vrai

fonction PL_AJOUTER_ARGS(Q, but, extra)
  && call/N : but + arguments supplémentaires
  but = PL_D(but)
  si PL_EST_VAR(but)
    PL_BALLE_INSTANCIATION(Q)
    retourner nul
  finsi
  si type(but) = "chaine"
    retourner {f = but, a = extra}
  finsi
  si PL_EST_COMP(but)
    locale a = {}
    pour i = 1 a #but.a
      inserer(a, but.a[i])
    suivant
    pour i = 1 a #extra
      inserer(a, extra[i])
    suivant
    retourner {f = but.f, a = a}
  finsi
  Q.balle = PL_ERREUR_TERME(Q, PL_C2("type_error", "callable", but))
retourner nul

&& --- erreurs ISO ----------------------------------------------------------------------------------

fonction PL_CONTEXTE(Q)
  && context(Nom/Arité, _) du prédéfini en cours
  locale P = Q.P
  si estnul(Q.cour)
    retourner PL_VAR(P)
  finsi
  locale c = Q.cour
  locale pos : entier = 0
  pour i = longueur(c) a 1 pas -1
    si souschaine(c, i, 1) = "/"
      pos = i
      sortir
    finsi
  suivant
  si pos = 0
    retourner PL_VAR(P)
  finsi
retourner PL_C2("context", PL_C2("/", gauche(c, pos - 1), nombre(droite(c, longueur(c) - pos))), PL_VAR(P))

fonction PL_ERREUR_TERME(Q, formel)
retourner PL_C2("error", formel, PL_CONTEXTE(Q))

procedure PL_BALLE_INSTANCIATION(Q)
  Q.balle = PL_ERREUR_TERME(Q, "instantiation_error")
retourner

procedure PL_JETER(Q, terme)
  Q.balle = terme
  erreur "§exception"
retourner

procedure PL_INSTANCIATION(Q)
  PL_JETER(Q, PL_ERREUR_TERME(Q, "instantiation_error"))
retourner

procedure PL_ERREUR_TYPE(Q, genre, culprit)
  PL_JETER(Q, PL_ERREUR_TERME(Q, PL_C2("type_error", genre, culprit)))
retourner

procedure PL_ERREUR_DOMAINE(Q, genre, culprit)
  PL_JETER(Q, PL_ERREUR_TERME(Q, PL_C2("domain_error", genre, culprit)))
retourner

procedure PL_ERREUR_EVAL(Q, quoi)
  PL_JETER(Q, PL_ERREUR_TERME(Q, PL_C1("evaluation_error", quoi)))
retourner

procedure PL_ERREUR_REPR(Q, quoi)
  PL_JETER(Q, PL_ERREUR_TERME(Q, PL_C1("representation_error", quoi)))
retourner

procedure PL_ERREUR_EXISTENCE(Q, genre, culprit)
  PL_JETER(Q, PL_ERREUR_TERME(Q, PL_C2("existence_error", genre, culprit)))
retourner

procedure PL_ERREUR_PERMISSION(Q, action, genre, culprit)
  PL_JETER(Q, PL_ERREUR_TERME(Q, PL_C("permission_error", {action, genre, culprit})))
retourner

&& --- chargement d'un programme ----------------------------------------------------------------------

fonction PL_CHARGER(P, texte, source, systeme_)
  && Ajoute les clauses d'un texte ; exécute ses directives. Renvoie le nombre de clauses.
  locale R = PL_LECTEUR(P, texte)
  locale Q = PL_REQUETE(P, "true")
  Q.charge = {vus = {}}
  locale n : entier = 0
  locale inits = {}
  tantque vrai
    locale t = nul
    essayer
      t = PL_LIRE_CLAUSE(R)
    capturer msg
      PL_AVERTIR(P, PL_MESSAGE_LEXIS(msg) + sisinon(estnul(source), "", " [" + source + "]"))
      PL_SAUTER_CLAUSE(R)
      boucler
    finessayer
    si estnul(t)
      sortir
    finsi
    t = PL_D(t)
    si PL_EST_COMP(t) et #t.a = 1 et (t.f = ":-" ou t.f = "?-")
      locale d = PL_D(t.a[1])
      si PL_EST_COMP(d) et d.f = "initialization"
        inserer(inits, d.a[1])
      sinon
        PL_DIRECTIVE(P, d)
      finsi
      boucler
    finsi
    si PL_EST_COMP(t) et t.f = "-->" et #t.a = 2
      essayer
        t = PL_DCG_REGLE(Q, t.a[1], t.a[2])
      capturer msg
        PL_AVERTIR(P, "règle DCG incorrecte : " + PL_TEXTE_Q(P, t))
        boucler
      finessayer
    finsi
    essayer
      PL_AJOUTER(Q, t, faux, sisinon(estnul(source), "texte", source))
      n = n + 1
    capturer msg
      PL_AVERTIR(P, "clause refusée : " + PL_TEXTE_EXCEPTION(P, Q.balle, msg))
      Q.balle = nul
    finessayer
  fintantque
  si systeme_
    && prédicats de la bibliothèque : statiques, remplaçables par un programme
    pour chaque ck, vu dans Q.charge.vus
      P.preds[ck].sys = vrai
      P.preds[ck].source = nul
    suivant
  finsi
  pour i = 1 a #inits
    PL_DIRECTIVE(P, inits[i])
  suivant
  PL_VIDER_SORTIE(P)
retourner n

procedure PL_DIRECTIVE(P, d)
  locale Q = PL_REQUETE(P, d)
  locale r = PL_SOLUTION(Q)
  si r = "echec"
    PL_AVERTIR(P, "directive échouée : " + PL_TEXTE_Q(P, d))
  sinonsi r = "exception"
    PL_AVERTIR(P, "directive " + PL_TEXTE_Q(P, d) + " : " + PL_TEXTE_EXCEPTION(P, Q.exception, nul))
  finsi
retourner

procedure PL_AVERTIR(P, message)
  PL_SORTIR(P, "Avertissement : " + message + car(10))
retourner

fonction PL_MESSAGE_LEXIS(msg)
  si commencepar(msg, "§syntaxe:")
    retourner "erreur de syntaxe : " + droite(msg, longueur(msg) - 9)
  finsi
retourner msg

fonction PL_TEXTE_EXCEPTION(P, balle, msg)
  si estnul(balle)
    retourner PL_MESSAGE_LEXIS(sisinon(estnul(msg), "?", msg))
  finsi
retourner PL_TEXTE_Q(P, balle)

fonction PL_MESSAGE_ERREUR(P, balle)
  && exception -> message lisible (erreurs ISO), comme l'interprète interactif
  locale b = PL_D(balle)
  si non (PL_EST_COMP(b) et b.f = "error" et #b.a = 2)
    retourner "exception non interceptée : " + PL_TEXTE_Q(P, b)
  finsi
  locale e = PL_D(b.a[1])
  locale ctx = PL_D(b.a[2])
  locale ou_ = ""
  si PL_EST_COMP(ctx) et ctx.f = "context" et #ctx.a = 2 et non PL_EST_VAR(PL_D(ctx.a[1]))
    ou_ = " (dans " + PL_TEXTE_Q(P, ctx.a[1]) + ")"
  finsi
  locale q = {q = vrai, nv = vrai}
  si type(e) = "chaine" et e = "instantiation_error"
    retourner "arguments insuffisamment instanciés" + ou_
  finsi
  si PL_EST_COMP(e)
    locale a1 = PL_ECRIRE(P, e.a[1], q)
    faire cas
    cas e.f = "type_error" et #e.a = 2
      si a1 = "evaluable"
        retourner "arithmétique : " + PL_ECRIRE(P, e.a[2], q) + " n'est pas une fonction évaluable" + ou_
      finsi
      retourner "type incorrect : " + a1 + " attendu, " + PL_ECRIRE(P, e.a[2], q) + " reçu" + ou_
    cas e.f = "domain_error" et #e.a = 2
      retourner "domaine incorrect : " + a1 + " attendu, " + PL_ECRIRE(P, e.a[2], q) + " reçu" + ou_
    cas e.f = "existence_error" et #e.a = 2
      si a1 = "procedure"
        retourner "procédure inconnue : " + PL_ECRIRE(P, e.a[2], q)
      finsi
      retourner "inexistant (" + a1 + ") : " + PL_ECRIRE(P, e.a[2], q) + ou_
    cas e.f = "evaluation_error" et #e.a = 1
      si a1 = "zero_divisor"
        retourner "arithmétique : division par zéro" + ou_
      finsi
      retourner "arithmétique : " + a1 + ou_
    cas e.f = "permission_error" et #e.a = 3
      retourner "opération interdite : " + a1 + " " + PL_ECRIRE(P, e.a[2], q) + " " + PL_ECRIRE(P, e.a[3], q) + ou_
    cas e.f = "representation_error"
      retourner "représentation impossible : " + a1 + ou_
    cas e.f = "resource_error"
      retourner "ressource épuisée : " + a1 + ou_
    cas e.f = "syntax_error"
      retourner "erreur de syntaxe : " + PL_ECRIRE(P, e.a[1], {}) + ou_
    cas e.f = "system_error"
      retourner "erreur système : " + PL_ECRIRE(P, e.a[1], {}) + ou_
    fincas
  finsi
retourner "exception non interceptée : " + PL_TEXTE_Q(P, b)

&& --- sortie ---------------------------------------------------------------------------------------

procedure PL_SORTIR(P, texte)
  si texte = ""
    retourner
  finsi
  si non estnul(P.sortie)
    locale f = P.sortie
    f(texte)
    retourner
  finsi
  && console : lignes complètes affichées au fil de l'eau
  P.tampon = P.tampon + texte
  si contient(P.tampon, car(10))
    locale lignes = decouper(P.tampon, car(10))
    pour i = 1 a #lignes - 1
      ? lignes[i]
    suivant
    P.tampon = lignes[#lignes]
  finsi
retourner

procedure PL_VIDER_SORTIE(P)
  si estnul(P.sortie) et P.tampon <> ""
    ? P.tampon
    P.tampon = ""
  finsi
retourner
