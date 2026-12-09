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


type control = Apply
              | Term of LAMBDA.term
