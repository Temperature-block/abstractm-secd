mkdir ./build
ocamlc -c -o ./build/ast.cmo ./ast.ml

menhir --ocamlc "ocamlc -I ./build" --infer --base  ./build/parser ./parser.mly

ocamllex -o ./build/lexer.ml ./lexer.mll

ocamlc -I ./build -c -o ./build/parser.cmo ./build/parser.mli
ocamlc -I ./build -c -o ./build/parser.cmo ./build/parser.ml
ocamlc -I ./build -c -o ./build/lexer.cmo ./build/lexer.ml

ocamlc -I ./build -c -o ./build/calc.cmo ./calc.ml
ocamlc -I ./build -c -o ./build/concrete_secd.cmo ../concrete_secd.ml
ocamlc -I ./build -c -o ./build/main.cmo ./main.ml
ocamlc -I ./build -o ./build/main ./build/ast.cmo ./build/calc.cmo ./build/concrete_secd.cmo ./build/parser.cmo ./build/lexer.cmo ./build/main.cmo
