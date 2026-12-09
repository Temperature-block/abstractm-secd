#include <iostream>
#include<cstdint>
#define top 0
#define gettag(x) (32<<x)>>32

class secd {

private:

typedef enum {Lit = 1,Var,Lam,App,If,Apply } c_type;

typedef enum {Int=1,Closure,Var} s_type;

unsigned _BitInt(36) *mem;

unsigned _BitInt(36) *s,e,c,d,h,st;

uint32_t s_count,e_count,c_count,d_count;

void push(_BitInt(36) **to,_BitInt(36) *from,uint32_t *count){
  **to = *from;
  *to = *to + 1;
  *count = *count+1;
}

void pop(_BitInt(36) **to,uint32_t *count){
  if(*count != 0) {
  *to = *to - 1;
  *count = *count-1;
}
}


int get_rule(){

        if(s_count !=0 && c_count == 0 && d_count == 0) return 0;
        else if(s_count !=0 && c_count == 0 && d_count == 0) return 1;
        else if(gettag(c[top]) == Lit) return 2;
        else if(gettag(c[top]) == Var) return 3;
        else if(gettag(c[top]) == Lam) return 4;
        else if(gettag(c[top]) == App) return 5;
        else if(gettag(c[top]) == If) return 6;
        else if(gettag(c[top]) == Apply && gettag(s[top]) == Closure && s_count == 2) return 7;
        else if(gettag(c[top]) == Apply && s[top] == (0xFFFFFFFF0uwb | Var) && s_count == 3) return 8;
        else if(gettag(c[top]) == Apply && s[top] == ((0xFFFFFFFF0uwb -1) | Var) && s_count == 3) return 9;
        else if(gettag(c[top]) == Apply && gettag(c[top])) return 10;
        else return -1;
}

public:
secd(_BitInt(36) *set):mem(set){
   s = mem[0];
   e = mem[1];
   c = mem[2];
   d = mem[3];
   h = mem[4];
   st = mem[5];
   push(&s,st,&s_count);
}


void run(){
  switch(get_rule()){
     case(0):
             break;
 }
}

};
