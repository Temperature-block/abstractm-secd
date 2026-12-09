%{
open Ast
%}

%token ADD SUB LSL LSR ASR AND OR XOR LT GT LE GE EQ NEQ
%token LET LETREC IF THEN ELSE LAM
%token <string> IDENT
%token <int> INT_LIT
%token ASGN LP RP DOT
%token EOF
%token SEMI

%start <Ast.toplevel list> toplevel

%%

toplevel : 
         | e = separated_nonempty_list(SEMI,expr); EOF { e }
         ;


expr :
     | l = letb { l }
     | b = body { Body(b) }
     ;

letb :
     | LETREC; i = IDENT; ASGN;b = body { Letrec(i,b) }
     | LET; i = IDENT; ASGN;b = body { Let(i,b) }
     ;

body:
    | a = atom { a }
    | a = atom; l = nonempty_list(atom) { App(a::l) }
    | LAM; i = IDENT; DOT; b = body { Lam(i,b) }
    | IF; c = body; THEN; t = body; ELSE; f = body { If(c,t,f) }
    ;

atom:
    | i = IDENT { Binding(i) }
    | l = INT_LIT { Lit(l) }
    | b = binop { Binop(b) }
    | LP; b = body; RP { b }
    ;

binop:
     | ADD  { "ADD" }
     | SUB  { "SUB" }
     | LSL  { "LSL" }
     | LSR  { "LSR" }
     | ASR  { "ASR" }
     | AND  { "AND" }
     | OR   { "OR" }
     | XOR  { "XOR" }
     | LT   { "LT" }
     | GT   { "GT" }
     | LE   { "LE" }
     | GE   { "GE" }
     | EQ   { "EQ" }
     | NEQ  { "NEQ" }
     ;
