&& CC BY-NC-SA 4.0 - jean-marc "jihem" quere 2026
&& prolog_tests : tests de conformité de la bibliothèque prolog (tests.txt : requête, tabulation,
&& réponse attendue pour la première solution, au format de l'interprète interactif).
globale prolog
prolog = paquet("prolog")
p = prolog.nouveau()
p:charger(":- dynamic compteur/1. :- op(700, xfx, ===). :- op(200, xfy, ^^).")
n = 0
ok = 0
globale fichier_des_tests = fichier.lire(fichier.joindre(fichier.dossier(systeme.args[0]),"tests.txt"))
pour chaque ligne dans decouper(fichier_des_tests,car(10))
  si rogner(ligne) <> "" et non commencepar(ligne, "%")
    locale parts = decouper(ligne, car(9))
    locale q = parts[1]
    locale attendu = parts[2]
    locale obtenu = ""
    essayer
      locale s = p:une(q)
      si estnul(s)
        obtenu = "false"
      sinon
        obtenu = chaine(s)
      finsi
    capturer msg
      obtenu = "error " + msg
    finessayer
    n = n + 1
    locale bon = obtenu = attendu ou (attendu = "error" et commencepar(obtenu, "error")) ou (commencepar(attendu, "error(") et commencepar(obtenu, "error"))
    si bon
      ok = ok + 1
    sinon
      ? "#" + chaine(n), q
      ? "    attendu :", attendu
      ? "    obtenu  :", obtenu
    finsi
  finsi
suivant
? ok, "/", n, "tests corrects"
