(* 
 signature of lambda calculus
*)

module  LAMBDA = struct

type id = string

type term = Lit of int
            | Var of int
            | App of term * term
            | Lam of string * term

type program = term

end



(*
 type of values we will store on env
*)

type value = Int of int
             | Arith | Test
             | Partial of (value * valur list) (* the value here will only ever be 
                                                  Arith ot Test no need to worry we will fix it with GADT in future and list is always int*)
             | Closure of (string * LAMBDA.term * env)
and

env = (string * value) list

module ENV = struct

type t = value

type env = (string * t) list

let extend atom envm = atom::envm

(* loc is "slot" from top of stack ie 0 is top *)

(* function
                | [] -> None
                | (x,y)::t ->  if x = id then Some(y) else lookup id t *)

let  lookup loc env = let rec helper acc = 
                              match env with 
                                    | [] -> None
                                    | (x,y)::t -> if loc == acc then Some(y) else helper (acc+1)
                
                in helper 0

end


let e_init = ENV.extend ("succ",Succ) []

type control = Apply
              | If of term * term
              | Term of LAMBDA.term

let enough_args = function
                  | [] -> invalid_arg "empty stack"
                  | Int a::Int b:: Int c::rst -> true
                  | _ -> false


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

let apply_op fn args = match fn, args with
                       | Arith, [Int op; Int a; Int b]::rst -> Int (arith op a b)::rst
                       | Test,  Int op :: Int a :: Int b :: rst -> Int (test op a b) :: rst
                       | _ -> invalid_arg "bad arg"                                                      


let make_partial fn args = match fn,args with
                           | Arith , Int op::Int a::Int b::rst -> Partial (Arith, [Int op;Int a;Int b])::rst
                           | Arith , Int op::Int a::rst -> Partial (Arith, [Int op;Int a])::rst
                           | Arith , Int op::rst -> Partial (Arith, [Int op])::rst
                           | Test , Int op::Int a::Int b::rst -> Partial (Test, [Int op;Int a;Int b])::rst
                           | Test , Int op::Int a::rst -> Partial (Test, [Int op;Int a])::rst
                           | Test, Int op::rst -> Partial (Test, [Int op])::rst

(* single function version *) 

let rec run (s,e,c,d) = match (s,e,c,d) with

                  | ([v],en,[],[]) -> v        (* 1 *)

                  | ([v],_,[],(stck,env,cont)::dmp) -> run ((v::stck),env,cont,dmp) (* 2 *)

                  | (_,_, Term ( Lit t )::crst,_) -> run ((Int t)::s,e,crst,d)  (* 3 *)

                  | (_,_, Term ( Var t )::crst,_) -> run ((Option.get (ENV.lookup (t) e))::s,e,crst,d) (* 4 *)

                  | (_,_, Term ( Lam (x,t) )::crst,_) -> run (Closure (x,t,e)::s,e,crst,d) (* 5 *)

                  | (_,_, Term ( App (t0,t1) )::crst,_) -> run (s,e,Term t1 :: Term t0 :: Apply::crst,d) (* 6 *)

                  | (Int n::stck, _, If (tru,fals)::crst, _) -> run (stck, e, (if n <> 0 then tru else fals) :: crst, d)

                  (* | (Succ::Int n::stck,e,Apply::crst,_) -> run (Int(n+1)::stck,e,crst,d) (* 7 *) we dont need this for now *)

                  | (Closure (x,t,en)::obj::stck,env,Apply::crst,_) -> run ( [],ENV.extend (x,obj) en , [Term t],(stck,e,crst)::d) (* 8 *)

                  | Arith::stck,_,Apply::crst,_-> if (enough_args stck) then run (apply_op (Arith,stck),e,crst,d) 
                                                                        else run (make_partial(Arith,stck),e,crst,d) (* 9 *)

                  | Test::stck,_,Apply::crst,_-> if (enough_args stck) then run (apply_op (Test,stck),e,crst,d)
                                                                        else run (make_partial(Test,stck),e,crst,d) (* 10 *)
 
                  | Partial x::stck,_,Apply::crsr,_ -> (* code to check if stck has enough or get another partial *)
