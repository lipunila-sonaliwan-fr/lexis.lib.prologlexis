&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog : un interpréteur Prolog (ISO) pour Lexis+ : unification, résolution SLD avec retour
&& arrière, coupure, exceptions, opérateurs, DCG, base dynamique, bibliothèque de listes.
&&
&&   prolog = paquet("prolog")                 && lib/prolog.lxb
&&   p = prolog.nouveau()
&&   p:charger("pere(tom, bob). pere(bob, ann). grand_pere(X, Z) :- pere(X, Y), pere(Y, Z).")
&&   pour chaque s dans p:toutes("grand_pere(G, P)")
&&     ? s.G, s.P                              && tom ann
&&   suivant
&&   ? p:une("append(X, [c], [a, b, c])").X    && {"a", "b"}
&&   p:executer("member(X, [1, 2]), Y is X * 10")   && X = 1, Y = 10 ; X = 2, Y = 20.
&&
&& Fichiers : principal (interface Lexis+), termes (termes, unification, ordre standard),
&& lecteur (syntaxe), ecrivain (écriture, format), moteur (clauses, résolution, contrôle,
&& exceptions), arith (is/2), predefinis (prédicats prédéfinis, DCG), biblio (bibliothèque
&& écrite en Prolog).

globale PLG             && état de la bibliothèque (prédéfinis, bibliothèque compilée, métatables)
PL_INIT()

fonction VERSION()
retourner "prolog pour Lexis+ 1.0"

procedure PL_INIT()
  globale PLG = {}
  PL_INIT_PREDEFINIS()
  PLG.mt = {}
  PLG.mt.__index = @PL_M_INDEX
  PLG.mm = {}
  PLG.mm["CHARGER"] = @PL_API_CHARGER
  PLG.mm["CONSULTER"] = @PL_API_CONSULTER
  PLG.mm["REQUETE"] = @PL_API_REQUETE
  PLG.mm["UNE"] = @PL_API_UNE
  PLG.mm["TOUTES"] = @PL_API_TOUTES
  PLG.mm["PROUVER"] = @PL_API_PROUVER
  PLG.mm["EXECUTER"] = @PL_API_EXECUTER
  PLG.mm["AFFIRMER"] = @PL_API_AFFIRMER
  PLG.mm["SORTIE"] = @PL_API_SORTIE
  PLG.mm["ENTREE"] = @PL_API_ENTREE
  PLG.mm["LIMITE"] = @PL_API_LIMITE
  PLG.mm["DRAPEAU"] = @PL_API_DRAPEAU
  PLG.mm["INFERENCES"] = @PL_API_INFERENCES
  PLG.mm["LISTER"] = @PL_API_LISTER
  PLG.mm["TEXTE"] = @PL_API_TEXTE
  PLG.mr = {}
  PLG.mr["SUIVANTE"] = @PL_R_SUIVANTE
  PLG.mr["TOUTES"] = @PL_R_TOUTES
  PLG.mr["FERMER"] = @PL_R_FERMER
  PLG.mr["ENCORE"] = @PL_R_ENCORE
  PLG.mt_r = {}
  PLG.mt_r.__index = @PL_R_INDEX
  PLG.boot = nul
retourner

fonction PL_M_INDEX(o, k)
  si type(k) = "chaine"
    retourner PLG.mm[k]
  finsi
retourner nul

fonction PL_R_INDEX(o, k)
  si type(k) = "chaine"
    retourner PLG.mr[k]
  finsi
retourner nul

&& --- moteurs --------------------------------------------------------------------------------------

fonction PL_OPS_DEFAUT(P)
  P.ops = {}
  PL_DEFINIR_OP(P, 1200, "xfx", ":-")
  PL_DEFINIR_OP(P, 1200, "xfx", "-->")
  PL_DEFINIR_OP(P, 1200, "fx", ":-")
  PL_DEFINIR_OP(P, 1200, "fx", "?-")
  PL_DEFINIR_OP(P, 1100, "xfy", ";")
  PL_DEFINIR_OP(P, 1100, "xfy", "|")
  PL_DEFINIR_OP(P, 1105, "xfy", "|")
  PL_DEFINIR_OP(P, 1050, "xfy", "->")
  PL_DEFINIR_OP(P, 1050, "xfy", "*->")
  PL_DEFINIR_OP(P, 1000, "xfy", ",")
  PL_DEFINIR_OP(P, 990, "xfx", ":=")
  PL_DEFINIR_OP(P, 900, "fy", car(92) + "+")
  pour chaque o dans {"=", car(92) + "=", "==", car(92) + "==", "@<", "@>", "@=<", "@>=", "=..", "is", "=:=", "=" + car(92) + "=", "<", ">", "=<", ">=", ">:<", ":<", "as"}
    PL_DEFINIR_OP(P, 700, "xfx", o)
  suivant
  PL_DEFINIR_OP(P, 600, "xfy", ":")
  pour chaque o dans {"+", "-", "/" + car(92), car(92) + "/", "xor"}
    PL_DEFINIR_OP(P, 500, "yfx", o)
  suivant
  PL_DEFINIR_OP(P, 500, "fx", "?")
  pour chaque o dans {"*", "/", "//", "rem", "mod", "div", "<<", ">>", "divmod", "rdiv"}
    PL_DEFINIR_OP(P, 400, "yfx", o)
  suivant
  PL_DEFINIR_OP(P, 200, "xfx", "**")
  PL_DEFINIR_OP(P, 200, "xfy", "^")
  PL_DEFINIR_OP(P, 200, "fy", "-")
  PL_DEFINIR_OP(P, 200, "fy", "+")
  PL_DEFINIR_OP(P, 200, "fy", car(92))
  PL_DEFINIR_OP(P, 100, "yfx", ".")
  PL_DEFINIR_OP(P, 1, "fx", "$")
  pour chaque o dans {"dynamic", "discontiguous", "initialization", "meta_predicate", "module_transparent", "multifile", "public", "thread_local", "table"}
    PL_DEFINIR_OP(P, 1150, "fx", o)
  suivant
retourner P.ops

fonction PL_MOTEUR_VIDE()
  locale P = {preds = {}, globales = {}, nv = 0, gen = 0, sortie = nul, tampon = "", entree = nul, limite = nul, inferences = 0, dernier_ms = 0}
  P.drapeaux = {}
  P.drapeaux["double_quotes"] = "codes"
  P.drapeaux["unknown"] = "error"
  P.drapeaux["occurs_check"] = "false"
  P.dossier = systeme.dossierprogramme()
  PL_OPS_DEFAUT(P)
retourner P

fonction NOUVEAU(options)
  && Nouveau moteur Prolog, avec la bibliothèque standard.
  && options : {bibliotheque = faux} pour un moteur sans bibliothèque.
  si estnul(PLG.boot)
    locale B = PL_MOTEUR_VIDE()
    PL_CHARGER(B, PL_SOURCE_BIBLIO(), nul, vrai)
    PLG.boot = B
  finsi
  locale P = PL_MOTEUR_VIDE()
  si estnul(options) ou options.bibliotheque <> faux
    && bibliothèque partagée : les clauses (non modifiables) sont communes à tous les moteurs
    pour chaque ck, pr dans PLG.boot.preds
      P.preds[ck] = {nom = pr.nom, ar = pr.ar, ck = pr.ck, clauses = pr.clauses, dyn = faux, sys = vrai, morts = 0}
    suivant
    P.gen = PLG.boot.gen
    P.nv = PLG.boot.nv
  finsi
retourner fixermetatable({pl = P}, PLG.mt)

fonction PL_MOTEUR_DE(o)
retourner lirebrut(o, "PL")

&& --- conversions Lexis+ <-> Prolog ----------------------------------------------------------------

fonction PL_DE_LEXIS(P, v)
  && valeur Lexis+ -> terme : chaîne -> atome, nombre, logique -> true/false, liste -> liste
  locale ty = type(v)
  si ty = "chaine"
    retourner v
  finsi
  si ty = "nombre"
    retourner PL_NUM(v)
  finsi
  si ty = "logique"
    retourner sisinon(v, "true", "false")
  finsi
  si ty = "table"
    si non estnul(lirebrut(v, "F")) ou non estnul(lirebrut(v, "V")) ou non estnul(lirebrut(v, "FL"))
      retourner v
    finsi
    locale l = {}
    pour i = 1 a #v
      inserer(l, PL_DE_LEXIS(P, v[i]))
    suivant
    retourner PL_LISTE(l, "[]")
  finsi
retourner PL_VAR(P)

fonction PL_VERS_LEXIS(P, t, noms)
  && terme -> valeur Lexis+ : atome -> chaîne, nombre -> nombre, liste propre -> liste,
  && autre terme composé -> texte (writeq), variable libre -> son nom (_G123)
  t = PL_D(t)
  locale ty = type(t)
  si ty = "chaine" ou ty = "nombre"
    retourner t
  finsi
  si non estnul(t.fl)
    retourner t.fl
  finsi
  locale el = PL_ELEMENTS(t)
  si non estnul(el) et PL_EST_COMP(t)
    locale r = {}
    pour i = 1 a #el
      inserer(r, PL_VERS_LEXIS(P, el[i], noms))
    suivant
    retourner r
  finsi
retourner PL_ECRIRE(P, t, {q = vrai, nv = vrai, noms = noms})

fonction PL_NOMS_REPONSE(vnoms)
  && id de variable libre -> nom : celui de la variable de la requête qui la désigne, sinon
  && _A, _B... dans l'ordre d'apparition (comme SWI-Prolog)
  locale noms = {}
  pour i = 1 a #vnoms
    locale u = PL_D(vnoms[i].var)
    si PL_EST_VAR(u) et estnul(noms[u.id]) et non commencepar(vnoms[i].nom, "_")
      noms[u.id] = vnoms[i].nom
    finsi
  suivant
  locale k : entier = 0
  pour i = 1 a #vnoms
    si non commencepar(vnoms[i].nom, "_")
      pour chaque v dans PL_VARIABLES(vnoms[i].var)
        si estnul(noms[v.id])
          noms[v.id] = "_" + PL_NOM_VAR(k)
          k = k + 1
        finsi
      suivant
    finsi
  suivant
retourner noms

fonction PL_TEXTE_REPONSE(P, vnoms)
  && « X = tom, Y = [a,b] » (comme l'interprète interactif) ; « true » sans liaison
  locale noms = PL_NOMS_REPONSE(vnoms)
  locale parts = {}
  pour i = 1 a #vnoms
    locale nom = vnoms[i].nom
    si non commencepar(nom, "_")
      locale u = PL_D(vnoms[i].var)
      si PL_EST_VAR(u)
        si noms[u.id] <> nom
          inserer(parts, nom + " = " + noms[u.id])
        finsi
      sinon
        inserer(parts, nom + " = " + PL_ECRIRE(P, u, {q = vrai, nv = vrai, noms = noms, prio = 699}))
      finsi
    finsi
  suivant
  si #parts = 0
    retourner "true"
  finsi
retourner joindre(parts, ", ")

fonction PL_IDENTIFIANT(nom)
  && clé d'un identifiant Lexis+ (s.X) : majuscules sans accents
  locale r = majuscule(nom)
  locale de = {"ÀÂÄÁÃ", "ÉÈÊË", "ÎÏÍÌ", "ÔÖÓÒÕ", "ÙÛÜÚ", "Ç"}
  locale vers = {"A", "E", "I", "O", "U", "C"}
  pour i = 1 a #de
    pour chaque c dans caracteres(de[i])
      r = remplacertexte(r, c, vers[i])
    suivant
  suivant
retourner r

fonction PL_SOLUTION_LEXIS(P, vnoms)
  && table nom de variable -> valeur Lexis+ ; chaine(s) donne la réponse en texte
  locale noms = PL_NOMS_REPONSE(vnoms)
  locale s = {}
  pour i = 1 a #vnoms
    locale nom = vnoms[i].nom
    si non commencepar(nom, "_")
      s[PL_IDENTIFIANT(nom)] = PL_VERS_LEXIS(P, vnoms[i].var, noms)
    finsi
  suivant
retourner fixermetatable(s, {__tostring = @PL_SOL_TEXTE, texte = PL_TEXTE_REPONSE(P, vnoms)})

fonction PL_SOL_TEXTE(s)
retourner obtenirmetatable(s).texte

&& --- requêtes ----------------------------------------------------------------------------------------

fonction PL_PREPARER(P, texte, liaisons)
  && texte -> requête prête {Q, vnoms}
  locale lu = PL_LIRE_TEXTE(P, texte)
  locale Q = PL_REQUETE(P, lu.terme)
  si non estnul(liaisons)
    pour i = 1 a #lu.vnoms
      locale nom = lu.vnoms[i].nom
      locale v = liaisons[nom]
      si estnul(v)
        v = liaisons[PL_IDENTIFIANT(nom)]
      finsi
      si non estnul(v)
        PL_UNIFIER(Q, lu.vnoms[i].var, PL_DE_LEXIS(P, v))
      finsi
    suivant
  finsi
retourner {Q = Q, vnoms = lu.vnoms, P = P, texte = texte}

fonction PL_SOL_SUIVANTE(RQ)
  && solution suivante : table Lexis+, ou nul ; erreur Lexis+ si exception non interceptée
  locale r = PL_SOLUTION(RQ.Q)
  si r = "succes"
    retourner PL_SOLUTION_LEXIS(RQ.P, RQ.vnoms)
  finsi
  si r = "exception"
    erreur "prolog : " + PL_MESSAGE_ERREUR(RQ.P, RQ.Q.exception)
  finsi
retourner nul

fonction PL_API_REQUETE(o, texte, liaisons)
  && requête à parcourir : r:suivante() (nul à la fin), r:toutes([max]), r:fermer()
  locale RQ = nul
  essayer
    RQ = PL_PREPARER(PL_MOTEUR_DE(o), texte, liaisons)
  capturer msg
    erreur "prolog : " + PL_MESSAGE_LEXIS(msg) + " dans « " + texte + " »"
  finessayer
retourner fixermetatable({plr = RQ}, PLG.mt_r)

fonction PL_R_SUIVANTE(r)
retourner PL_SOL_SUIVANTE(lirebrut(r, "PLR"))

fonction PL_R_TOUTES(r, maximum)
  locale l = {}
  tantque estnul(maximum) ou #l < maximum
    locale s = PL_SOL_SUIVANTE(lirebrut(r, "PLR"))
    si estnul(s)
      sortir
    finsi
    inserer(l, s)
  fintantque
retourner l

fonction PL_R_ENCORE(r)
  && vrai si d'autres solutions sont possibles après la dernière (points de choix restants)
  locale RQ = lirebrut(r, "PLR")
retourner RQ.Q.etat <> "fini" et #RQ.Q.pile > 0

procedure PL_R_FERMER(r)
  locale RQ = lirebrut(r, "PLR")
  RQ.Q.etat = "fini"
  RQ.Q.pile = {}
retourner

fonction PL_API_UNE(o, texte, liaisons)
  && première solution (table nom -> valeur), ou nul
  locale r = PL_API_REQUETE(o, texte, liaisons)
retourner PL_SOL_SUIVANTE(lirebrut(r, "PLR"))

fonction PL_API_TOUTES(o, texte, maximum, liaisons)
  && toutes les solutions (au plus maximum)
  si type(maximum) = "table"
    liaisons = maximum
    maximum = nul
  finsi
  locale r = PL_API_REQUETE(o, texte, liaisons)
retourner PL_R_TOUTES(r, maximum)

fonction PL_API_PROUVER(o, texte, liaisons)
  && vrai si la requête a au moins une solution
retourner non estnul(PL_API_UNE(o, texte, liaisons))

fonction PL_API_EXECUTER(o, texte, maximum)
  && Comme l'interprète interactif : affiche les solutions (« X = 1 ; X = 2. », « false. »)
  && ou l'exception. Renvoie le nombre de solutions.
  locale P = PL_MOTEUR_DE(o)
  si estnul(maximum)
    maximum = 20
  finsi
  locale RQ = nul
  essayer
    RQ = PL_PREPARER(P, texte, nul)
  capturer msg
    PL_SORTIR(P, "Erreur : " + PL_MESSAGE_LEXIS(msg) + car(10))
    PL_VIDER_SORTIE(P)
    retourner 0
  finessayer
  locale n : entier = 0
  tantque n < maximum
    locale r = PL_SOLUTION(RQ.Q)
    si r = "succes"
      n = n + 1
      locale suite = #RQ.Q.pile > 0
      PL_SORTIR(P, PL_TEXTE_REPONSE(P, RQ.vnoms) + sisinon(suite, " ;", ".") + car(10))
      PL_VIDER_SORTIE(P)
      si non suite
        retourner n
      finsi
    sinonsi r = "exception"
      PL_SORTIR(P, "Erreur : " + PL_MESSAGE_ERREUR(P, RQ.Q.exception) + car(10))
      PL_VIDER_SORTIE(P)
      retourner n
    sinonsi r = "arret"
      retourner n
    sinon
      PL_SORTIR(P, "false." + car(10))
      PL_VIDER_SORTIE(P)
      retourner n
    finsi
  fintantque
retourner n

fonction PL_API_CHARGER(o, texte)
  && ajoute les clauses d'un texte Prolog ; renvoie le nombre de clauses
retourner PL_CHARGER(PL_MOTEUR_DE(o), texte, nul, faux)

fonction PL_API_CONSULTER(o, chemin)
  && charge un fichier .pl (ses clauses remplacent celles d'un chargement précédent)
  si non fichier.existe(chemin) et fichier.existe(chemin + ".pl")
    chemin = chemin + ".pl"
  finsi
  si non fichier.existe(chemin)
    erreur "prolog : fichier introuvable : " + chemin
  finsi
  locale P = PL_MOTEUR_DE(o)
  P.dossier = fichier.dossier(fichier.absolu(chemin))
retourner PL_CHARGER(P, fichier.lire(chemin), fichier.absolu(chemin), faux)

procedure PL_API_AFFIRMER(o, texte)
  && assertz d'une clause écrite en texte
  locale P = PL_MOTEUR_DE(o)
  locale lu = PL_LIRE_TEXTE(P, texte)
  locale Q = PL_REQUETE(P, "true")
  essayer
    PL_AJOUTER(Q, lu.terme, faux, nul)
  capturer msg
    erreur "prolog : " + PL_TEXTE_EXCEPTION(P, Q.balle, msg)
  finessayer
retourner

procedure PL_API_SORTIE(o, f)
  && f(texte) reçoit tout ce qu'écrit le programme ; nul : console (par lignes)
  PL_MOTEUR_DE(o).sortie = f
retourner

procedure PL_API_ENTREE(o, texte)
  && texte lu par read/1 (termes terminés par un point)
  locale P = PL_MOTEUR_DE(o)
  si estnul(texte)
    P.entree = nul
  sinon
    P.entree = PL_LECTEUR(P, texte + " ")
  finsi
retourner

procedure PL_API_LIMITE(o, n)
  && nombre maximal d'inférences par requête (nul : aucune limite)
  PL_MOTEUR_DE(o).limite = n
retourner

procedure PL_API_DRAPEAU(o, nom, drapeau)
  PL_MOTEUR_DE(o).drapeaux[nom] = drapeau
retourner

fonction PL_API_INFERENCES(o)
retourner PL_MOTEUR_DE(o).inferences

fonction PL_API_LISTER(o, spec)
  && texte des clauses d'un prédicat (listing), de tous les prédicats du programme si spec est nul
  locale P = PL_MOTEUR_DE(o)
  locale ancien = P.sortie
  PLG.capture = {}
  P.sortie = @PL_CAPTURER
  locale Q = PL_REQUETE(P, "true")
  essayer
    si estnul(spec)
      PLB_LISTING0(Q, {})
    sinon
      PLB_LISTING(Q, {PL_LIRE_TEXTE(P, spec).terme})
    finsi
  capturer msg
    P.sortie = ancien
    erreur "prolog : " + PL_TEXTE_EXCEPTION(P, Q.balle, msg)
  finessayer
  P.sortie = ancien
retourner joindre(PLG.capture, "")

procedure PL_NUL(t)
retourner

procedure PL_CAPTURER(t)
  inserer(PLG.capture, t)
retourner

fonction PL_API_TEXTE(o, chaine)
  && valeur Lexis+ -> texte Prolog (writeq)
  locale P = PL_MOTEUR_DE(o)
retourner PL_ECRIRE(P, PL_DE_LEXIS(P, chaine), {q = vrai})
