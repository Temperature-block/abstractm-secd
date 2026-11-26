Js_of_ocaml_toplevel.JsooTop.initialize

(* 
 signature of lambda calculus
*)

module  LAMBDA = struct

type id = string

type term = Lit of int
            | Var of string
            | App of term * term
            | Lam of string * term

type program = term

end



(*
 type of values we will store on env
*)

type value = Int of int
             | Succ
             | Closure of (string * LAMBDA.term * env)
and

env = (string * value) list

module ENV = struct

type t = value

type env = (string * t) list

let extend atom envm = atom::envm

let rec lookup id = function
                | [] -> None
                | (x,y)::t ->  if x = id then Some(y) else lookup id t

end


let e_init = ENV.extend ("succ",Succ) []

type control = Apply
              | Term of LAMBDA.term

(* single function version *) 

let rec run (s,e,c,d) = match (s,e,c,d) with
                  | ([v],en,[],[]) -> v        (* case where nothing is left to evaluate *)
                  | ([v],_,[],(stck,env,cont)::dmp) -> run ((v::stck),env,cont,dmp) (* case where dump has stuff to evaluate *)
                  | (_,_, Term ( Lit t )::crst,_) -> run ((Int t)::s,e,crst,d)  (* tc of int lit term*)
                  | (_,_, Term ( Var t )::crst,_) -> run ((Option.get (ENV.lookup(t) e))::s,e,crst,d)
                  | (_,_, Term ( Lam (x,t) )::crst,_) -> run (Closure (x,t,e)::s,e,crst,d)
                  | (_,_, Term ( App (t0,t1) )::crst,_) -> run (s,e,Term t1 :: Term t0 :: Apply::crst,d)
                  | (Succ::Int n::stck,e,Apply::crst,d) -> run (Int(n+1)::stck,e,crst,d)
                  | (Closure (x,t,en)::obj::stck,env,Apply::c,_) -> run ( [],ENV.extend (x,obj) en , [Term t],(stck,e,c)::d)
