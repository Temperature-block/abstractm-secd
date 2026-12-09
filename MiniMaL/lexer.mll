{
open Parser
}

let white   = [' ' '\t' '\n']+
let integer = '-'? ['0'-'9']+
let ident   = ['A'-'Z' 'a'-'z' '_']+

rule read =
  parse
  | white   { read lexbuf }
  | "ADD"   { ADD }
  | "SUB"   { SUB }
  | "LSL"   { LSL }
  | "LSR"   { LSR }
  | "ASR"   { ASR }
  | "AND"   { AND }
  | "OR"    { OR }
  | "XOR"   { XOR }
  | "LT"    { LT }
  | "GT"    { GT }
  | "LE"    { LE }
  | "GE"    { GE }
  | "EQ"    { EQ }
  | "NEQ"   { NEQ }
  | "lam"   { LAM }
  | "Letrec" { LETREC }
  | "Let"   { LET }
  | "If"    { IF }
  | "then"  { THEN }
  | "else"  { ELSE }
  | ident   { IDENT (Lexing.lexeme lexbuf) }
  | integer { INT_LIT (int_of_string (Lexing.lexeme lexbuf)) }
  | ":="    { ASGN }
  | "("     { LP }
  | ")"     { RP }
  | "."     { DOT }
  | ";"     { SEMI }
  | eof     { EOF }
  | _       { failwith "Unexpected character" }
