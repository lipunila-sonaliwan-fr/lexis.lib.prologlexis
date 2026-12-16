&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog_demo : un atelier Prolog graphique avec la bibliothèque prolog (lib/prolog.lxb).
&&   en haut : le programme (éditeur avec coloration Prolog), « Charger » le consulte ;
&&   en bas  : la console, une requête par ligne ; « Suivante » donne la solution suivante (« ; »).
&& Les programmes d'exemple sont dans le dossier programmes/.

globale ui
globale prolog
globale D            && contrôles et état de l'atelier
ui = paquet("interface")
ui.icone(fichier.joindre(systeme.dossierprogramme(), "lib", "prolog.png"))
prolog = paquet("prolog")
D = {console = {}, rq = nul, limite = 400000, exemples = EXEMPLES()}
DEFINIR_LANGAGE()

locale fen = ui.fenetre{titre = "Prolog pour Lexis+", largeur = 1150, hauteur = 820, disposition = "bordure"}
locale r1 = fen:ajouter(ui.rangee())
r1.ancrage = "haut"
r1.marge = 4
r1:ajouter(ui.etiquette("Programme :"))
locale noms = {}
pour i = 1 a #D.exemples
  inserer(noms, D.exemples[i].titre)
suivant
D.choix = r1:ajouter(ui.combo(noms))
D.choix.surselection = @CHOISIR
locale bc = r1:ajouter(ui.bouton("Charger"))
bc.surclic = @CHARGER
locale bv = r1:ajouter(ui.bouton("Effacer la console"))
bv.surclic = @EFFACER
D.etat = fen:ajouter(ui.etiquette(""))
D.etat.ancrage = "bas"
locale sep = fen:ajouter(ui.separateur{vertical = faux, position = 0.5})
sep.ancrage = "centre"
D.prog = sep:ajouter(ui.editeur())
D.uprog = D.prog:nouveau("programme.pl")
D.prog:langage("prolog", D.uprog)
locale bas_ = sep:ajouter(ui.conteneur("bordure"))
locale r2 = bas_:ajouter(ui.rangee())
r2.ancrage = "haut"
r2.marge = 4
r2:ajouter(ui.etiquette("?-"))
D.requete = r2:ajouter(ui.saisie{indication = "requête, puis Entrée (le point final est facultatif)"})
D.requete.poids = 1
D.requete.surtouchebas = @TOUCHE
locale bx = r2:ajouter(ui.bouton("Exécuter"))
bx.surclic = @EXECUTER
D.bsuiv = r2:ajouter(ui.bouton("Suivante (;)"))
D.bsuiv.surclic = @SUIVANTE
D.cons = bas_:ajouter(ui.editeur())
D.cons.ancrage = "centre"
D.ucons = D.cons:nouveau("console")
D.cons:langage("prolog", D.ucons)
D.cons:lecture(vrai, D.ucons)
D.cons:minicarte(faux)

D.choix.valeur = "1"
CHOISIR(nul)
ui.executer()

&& --- langage Prolog pour l'éditeur -----------------------------------------------------------

procedure DEFINIR_LANGAGE()
  locale fonctions = "append member memberchk length nth0 nth1 last reverse msort sort predsort keysort findall bagof setof aggregate_all forall between succ plus atom_codes atom_chars char_code atom_length atom_concat sub_atom atom_number number_codes atomic_list_concat upcase_atom downcase_atom term_to_atom functor arg copy_term assert asserta assertz retract retractall abolish write writeln writeq print nl tab format read call once ignore catch throw maplist foldl include exclude partition sum_list max_list min_list numlist select permutation phrase var nonvar atom number integer float atomic compound callable is_list ground halt listing consult op dynamic"
  ui.definirlangage("prolog", {titre = "Prolog", extensions = "pl pro", motscles = "is mod rem div xor not", fonctions = fonctions, constantes = "true fail false otherwise", commentaire = "%", commentairebloc = {"/*", "*/"}, chaines = "'" + '"' + "`", appels = vrai})
retourner

&& --- programmes d'exemple --------------------------------------------------------------------

fonction EXEMPLES()
  locale e = {}
  inserer(e, {titre = "Famille", fichier = "famille.pl", essais = {"grand_parent(arthur, P)", "descendants(arthur, L)", "cousin(denise, C)"}})
  inserer(e, {titre = "Listes", fichier = "listes.pl", essais = {"append(X, Y, [a, b, c])", "tri_rapide([5, 3, 8, 1], T)", "permutation([a, b, c], P)"}})
  inserer(e, {titre = "Arithmétique", fichier = "calcul.pl", essais = {"fib(60, F)", "premiers(50, L)", "collatz(9, L)"}})
  inserer(e, {titre = "Énigmes", fichier = "puzzles.pl", essais = {"reines(8, Q)", "hanoi(3, a, c, b)", "zebre(Z, E)"}})
  inserer(e, {titre = "Grammaires (DCG)", fichier = "langage.pl", essais = {"calculer('(1 + 2) * 7', V)", "phrase(phrase_fr(A), [le, chat, mange, la, souris])"}})
  inserer(e, {titre = "Système expert", fichier = "expert.pl", essais = {"assertz(vu(plumes)), assertz(vu(vole_bien)), identifier(A)"}})
  inserer(e, {titre = "Vide", fichier = nul, essais = {"X = f(Y), Y = 1", "between(1, 5, X), X mod 2 =:= 0"}})
retourner e

procedure CHOISIR(ev)
  locale i = nombre(chaine(D.choix.valeur))
  si estnul(i) ou i < 1 ou i > #D.exemples
    i = 1
  finsi
  locale ex = D.exemples[i]
  locale texte = "% Programme Prolog : une clause par point, puis « Charger »." + car(10)
  si non estnul(ex.fichier)
    texte = fichier.lire(fichier.joindre(systeme.dossierprogramme(), "programmes", ex.fichier))
  finsi
  D.prog:fixertexte(texte, D.uprog)
  D.essais = ex.essais
  CHARGER(nul)
retourner

&& --- console ---------------------------------------------------------------------------------

procedure ECRIRE(texte)
  && ajoute du texte à la console (gardée à 3000 lignes) et montre la fin
  locale lignes = decouper(texte, car(10))
  si #D.console = 0
    inserer(D.console, "")
  finsi
  D.console[#D.console] = D.console[#D.console] + lignes[1]
  pour i = 2 a #lignes
    inserer(D.console, lignes[i])
  suivant
  tantque #D.console > 3000
    retirer de D.console position 1
  fintantque
  D.cons:fixertexte(joindre(D.console, car(10)), D.ucons, vrai)
  && curseur sur la dernière ligne : la vue la montre
  D.cons:aller(#D.console, 1, D.ucons)
retourner

procedure SORTIE(texte)
  && tout ce qu'écrit le programme Prolog (write, format, avertissements...)
  ECRIRE(texte)
retourner

procedure EFFACER(ev)
  D.console = {}
  ECRIRE("")
retourner

procedure CHARGER(ev)
  && nouveau moteur, avec le programme de l'éditeur
  D.p = prolog.nouveau()
  D.p:sortie(@SORTIE)
  D.p:limite(D.limite)
  D.rq = nul
  locale n = D.p:charger(D.prog:texte(D.uprog))
  ECRIRE("% " + chaine(n) + " clause(s) chargée(s)." + car(10))
  si #D.essais > 0
    ECRIRE("% Essayez : " + joindre(D.essais, "   ") + car(10))
    D.requete.texte = D.essais[1]
  finsi
  D.etat.texte = prolog.version() + " — limite de " + chaine(D.limite) + " inférences par requête"
retourner

procedure TOUCHE(ev)
  si ev.touche = 13 ou ev.touche = 1073741912
    EXECUTER(ev)
  finsi
retourner

procedure EXECUTER(ev)
  locale q = rogner(D.requete.texte)
  si finitpar(q, ".")
    q = rogner(gauche(q, longueur(q) - 1))
  finsi
  si q = ""
    retourner
  finsi
  si non estnul(D.rq)
    D.rq:fermer()
  finsi
  ECRIRE("?- " + q + "." + car(10))
  essayer
    D.rq = D.p:requete(q)
  capturer msg
    ECRIRE("Erreur : " + remplacertexte(msg, "prolog : ", "") + car(10))
    D.rq = nul
    retourner
  finessayer
  D.i0 = D.p:inferences()
  SUIVANTE(nul)
retourner

procedure SUIVANTE(ev)
  && solution suivante de la requête en cours (comme « ; » dans l'interprète interactif)
  si estnul(D.rq)
    retourner
  finsi
  locale t0 : decimal = systeme.horloge()
  locale s = nul
  essayer
    s = D.rq:suivante()
  capturer msg
    ECRIRE("Erreur : " + remplacertexte(msg, "prolog : ", "") + car(10))
    D.rq = nul
    retourner
  finessayer
  locale duree : decimal = systeme.horloge() - t0
  si estnul(s)
    ECRIRE("false." + car(10))
    D.rq = nul
  sinonsi D.rq:encore()
    ECRIRE(chaine(s) + " ;" + car(10))
  sinon
    ECRIRE(chaine(s) + "." + car(10))
    D.rq = nul
  finsi
  D.etat.texte = chaine(D.p:inferences() - D.i0) + " inférences, " + rogner(chaine(duree, 8, 3)) + " s" + sisinon(estnul(D.rq), "", " — « Suivante » pour une autre solution")
retourner
