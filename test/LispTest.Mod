MODULE LispTest;  (** LispTest.Run: expressions evaluated by Lisp, their values compared; needs the desktop's display *)

IMPORT Texts, Lisp, Out := out;

VAR fails, checks: LONGINT;

PROCEDURE Check(what: ARRAY OF CHAR; ok: BOOLEAN);
BEGIN
  INC(checks);
  IF ~ok THEN INC(fails); Out.String("FAIL "); Out.String(what); Out.Ln END
END Check;

(* the value of the expression e: the text Lisp writes for it *)
PROCEDURE Value(e: ARRAY OF CHAR; VAR v: ARRAY OF CHAR);
VAR T: Texts.Text; W: Texts.Writer; R: Texts.Reader; ch: CHAR; beg, i: LONGINT;
BEGIN
  NEW(T); Texts.Open(T, ""); Texts.OpenWriter(W); Texts.WriteString(W, e); Texts.Append(T, W.buf);
  beg := Lisp.Log.len; Lisp.EvalText(T, 0, T.len);
  Texts.OpenReader(R, Lisp.Log, beg); Texts.Read(R, ch); i := 0;
  WHILE ~R.eot & (ch # 0DX) & (i < LEN(v) - 1) DO v[i] := ch; INC(i); Texts.Read(R, ch) END;
  v[i] := 0X
END Value;

PROCEDURE Is(e, want: ARRAY OF CHAR);
VAR v: ARRAY 256 OF CHAR;
BEGIN
  Value(e, v); Check(e, v = want);
  IF v # want THEN Out.String("  got "); Out.String(v); Out.Ln END
END Is;

(* a definition: its value is the function, written F[n](...) *)
PROCEDURE Def(e: ARRAY OF CHAR);
VAR v: ARRAY 256 OF CHAR;
BEGIN
  Value(e, v); Check(e, (v[0] = "F") & (v[1] = "["))
END Def;

(* a definition longer than a string constant may be, in two pieces *)
PROCEDURE Def2(a, b: ARRAY OF CHAR);
VAR e: ARRAY 256 OF CHAR; i, j: LONGINT;
BEGIN
  i := 0; WHILE a[i] # 0X DO e[i] := a[i]; INC(i) END;
  j := 0; WHILE b[j] # 0X DO e[i] := b[j]; INC(i); INC(j) END;
  e[i] := 0X; Def(e)
END Def2;

PROCEDURE Run*;
BEGIN
  fails := 0; checks := 0;
  Is("(add 1 2)", "3");
  Is("(sub 10 3 2)", "5");
  Is("(mul 12345678901234567890 98765432109876543210)", "1219326311370217952237463801111263526900");
  Is("(fact 30)", "265252859812191058636308480000000");
  Is("(car '(a b c))", "a");
  Is("(cdr '(a b c))", "(b c)");
  Is("(cons 'x '(y))", "(x y)");
  Is("(setq sq (lambda (x) (mul x x)))", "F[1]((mul #0 #0))");
  Is("(sq 25)", "625");
  Is("(lss 1 2)", "t");
  Is("(lss 2 1)", "nil");
  Is("(gcd 84 36)", "12");
  (* the examples of the manual, share/Lisp.Text *)
  Def("(setq append (lambda (x y) (cond ((eq x nil) y) (t (cons (car x) (append (cdr x) y))))))");
  Is("(append '(a b c) '(x y z))", "(a b c x y z)");
  Def("(setq s (lambda (x) (cons 's (cons x nil))))");
  Def("(setq p (lambda (x) (car (cdr x))))");
  Def("(setq myAdd (lambda (x y) (cond ((atom x) y) (t (s (myAdd (p x) y))))))");
  Def("(setq myMul (lambda (x y) (cond ((atom x) 0) (t (myAdd (myMul (p x) y) y)))))");
  Def("(setq gen (lambda (n) (cond ((eql n 0) 0) (t (s (gen (sub n 1)))))))");
  Is("(myMul (gen 2) (gen 3))", "(s (s (s (s (s (s 0))))))");
  Def2("(setq hanoi (lambda (from over to n) (cond ((lss 0 n) ", "(hanoi from to over (sub n 1)) (move from to) (hanoi over from to (sub n 1))))))");
  Def("(setq print (lambda (x) (write x) (writeLn)))");
  Def("(setq move (lambda (from to) (print (cons from (cons to nil)))))");
  Is("(hanoi 'a 'b 'c 4)", "(a b)");
  Def("(setq sum (lambda (n) (cond ((lss 0 n) (add n (sum (sub n 1)))) (t 0))))");
  Is("(sum 100)", "5050");
  Def("(setq fib (lambda (n) (cond ((lss n 2) n) (t (add (fib (sub n 1)) (fib (sub n 2)))))))");
  Is("(fib 20)", "6765");
  Def("(setq tak (lambda (x y z) (cond ((leq x y) z) (t (tak (tak (sub x 1) y z) (tak (sub y 1) z x) (tak (sub z 1) x y))))))");
  Is("(tak 18 12 6)", "7");
  Def("(setq list (lambda x x))");
  Is("(list a b c)", "(a b c)");
  Out.String("LispTest: "); Out.Int(checks, 0); Out.String(" checks, "); Out.Int(fails, 0); Out.String(" failed"); Out.Ln
END Run;

END LispTest.
