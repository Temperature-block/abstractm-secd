exception Invalid_secd of string

module  LAMBDA = struct

type id = string

type term = Lit of int
            | Var of int
            | App of term * term
            | Lam of term
            | If of term * term
            | Seq of term * term

type program = term

end


type value = Int of int
             | Arith | Test
             | Closure of (LAMBDA.term * env)
and

env = value list

module ENV = struct


let extend atom envm = atom::envm

let  lookup loc env = 
                    let rec helper acc = 
                              function 
                                    | [] -> None
                                    | x::t -> if loc == acc then Some(x) else helper (acc+1) t
                
                in helper 0 env
end



type control = Apply
              | Term of LAMBDA.term


let arith op a b = match op with
                   | 0 -> a + b
                   | 1 -> a - b
                   | 2 -> a lsl b
                   | 3 -> a lsr  b
                   | 4 -> a asr b
                   | 5 -> a land b
                   | 6 -> a lor b
                   | 7 -> a lxor b
                   | _ -> invalid_arg "unknown op"

let test op a b = let r = match op with
                  | 0 -> a < b
                  | 1 -> a > b
                  | 2 -> a <= b
                  | 3 -> a >= b
                  | 4 -> a = b
                  | 5 -> a <> b
                  | _ -> invalid_arg "test: unknown op"
                  in
                  if r then 1 else 0


(* single function version *) 

open LAMBDA
let rec run (s,e,c,d) = match (s,e,c,d) with

                  | ([v],_,[],[]) -> v        (* 1 *)

                  | ([v],_,[],(stck,env,cont)::dmp) -> run ((v::stck),env,cont,dmp) (* 2 *)

                  | (_,_, Term ( Lit t )::crst,_) -> run ((Int t)::s,e,crst,d)  (* 3 *)

                  | (_,_, Term ( Var t )::crst,_) -> run ((Option.get (ENV.lookup (t) e))::s,e,crst,d) (* 4 *)

                  | (_,_, Term ( Lam (t) )::crst,_) -> run (Closure (t,e)::s,e,crst,d) (* 5 *)

                  | (_,_, Term ( App (t0,t1) )::crst,_) -> run (s,e,Term t1 :: Term t0 :: Apply::crst,d) (* 6 *)

                  | (_,_, Term (Seq (t0,t1)) ::crst,_) -> run (s,e,Term t1 :: Term t0::crst,d) (* 7 *)

                  | (Int n::stck, _, Term(If (tru,fals))::crst, _) -> run (stck, e, Term (if n <> 0 then tru else fals) :: crst, d) (* 8 *)

                  | (Closure (t,en)::obj::stck,env,Apply::crst,_) -> run ( [],ENV.extend obj en , [Term t],(stck,e,crst)::d) (* 9 *)

                  | (Arith::Int a::Int b::Int c::stck,_,Apply::crst,_) -> run (Int (arith a b c)::stck,e,crst,d) (* 10 *)

                  | (Test::Int a::Int b::Int c::stck,_,Apply::crst,_)-> run(Int (test a b c)::stck,e,crst,d) (* 11 *)
 
                  | Int n::stck, _, Apply::crst, _ -> run (Int n::stck,e,crst,d) (* 12 *)
                  
                  | (_,_,_,_) -> raise (Invalid_secd "Illegal SECD state reached")


let string_of_value = function
  | Int n -> string_of_int n
  | Arith -> "<arith>"
  | Test -> "<test>"
  | Closure _ -> "<closure>"

