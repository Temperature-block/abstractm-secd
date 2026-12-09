type toplevel = Letrec of string * body
                | Let of string * body
                | Body of body

and body = Binding of string
          | Lit of int
          | Binop of string
          | Lam of string * body
          | App of body list
          | If of body * body * body
