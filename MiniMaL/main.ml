open Ast
open Concrete_secd

let parse s =
  let lexbuf = Lexing.from_string s in
  try
    Parser.toplevel Lexer.read lexbuf
  with Parser.Error ->
    let pos = lexbuf.Lexing.lex_curr_p in
    Printf.eprintf "Syntax error at line %d, character %d (unexpected token: '%s')\n"
      pos.Lexing.pos_lnum
      (pos.Lexing.pos_cnum - pos.Lexing.pos_bol)
      (Lexing.lexeme lexbuf);
    exit 1

let read_whole_file filename =
  try
    In_channel.with_open_text filename In_channel.input_all
  with
  | Sys_error msg -> failwith ("Failed to read file: " ^ msg)


let lookup env x =
  let rec go i = function
    | [] -> failwith ("unbound variable: " ^ x)
    | y :: ys -> if y = x then i else go (i + 1) ys
  in
  go 0 env

let getbinop op env =
  let arith n = (LAMBDA.Var (lookup env "Arith"), LAMBDA.Lit n) in
  let test  n = (LAMBDA.Var (lookup env "Test"),  LAMBDA.Lit n) in
  match op with
  | "ADD" -> arith 0
  | "SUB" -> arith 1
  | "LSL" -> arith 2
  | "LSR" -> arith 3
  | "ASR" -> arith 4
  | "AND" -> arith 5
  | "OR"  -> arith 6
  | "XOR" -> arith 7
  | "LT"  -> test 0
  | "GT"  -> test 1
  | "LE"  -> test 2
  | "GE"  -> test 3
  | "EQ"  -> test 4
  | "NEQ" -> test 5
  | _ -> invalid_arg ("getbinop: unknown operator " ^ op)

let rec convertnode env = function
  | Lit x -> LAMBDA.Lit x
  | Binding x -> LAMBDA.Var (lookup env x)
  | If (x,t,f) ->
      LAMBDA.Seq (LAMBDA.If (convertnode env t, convertnode env f),convertnode env x)
  | App (x::xs) ->
      List.fold_left (fun acc a -> LAMBDA.App (acc, convertnode env a))
        (convertnode env x) xs
  | Lam (x,b) -> LAMBDA.Lam (convertnode (x::env) b)
  | Binop op ->
      let inner_env = "add1-" :: "add0-" :: env in
      let (prim, code) = getbinop op inner_env in
      LAMBDA.Lam (LAMBDA.Lam (
        LAMBDA.App (LAMBDA.App (LAMBDA.App (prim, code), LAMBDA.Var 1), LAMBDA.Var 0)))              


(* only part of code i had to rely on ai *)
let z =
  let half = Lam ("x", App [Binding "f";
                            Lam ("v", App [Binding "x"; Binding "x"; Binding "v"])]) in
  Lam ("f", App [half; half])


(* translate let/letrec/body *)
let rec translate = function
  | [Body b] -> b
  | [Let (x, e)] -> translate [Let (x, e); Body (Binding x)]
  | [Letrec (x, e)] -> translate [Letrec (x, e); Body (Binding x)]
  | Body b :: rest -> App [Lam ("_", translate rest); b]
  | Let (x, e) :: rest -> App [Lam (x, translate rest); e]
  | Letrec (x, e) :: rest -> App [Lam (x, translate rest); App [z; Lam (x, e)]]


let () =
  if Array.length Sys.argv > 1 then begin
    let tree = parse (read_whole_file Sys.argv.(1)) in
    let prog = convertnode ["Test"; "Arith"] (translate tree) in
    let res = Concrete_secd.run ([], [Test; Arith], [Term prog], []) in
    print_endline (Concrete_secd.string_of_value res)
  end

