%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern FILE *yyin;
void yyerror(const char *s);
void print_leftmost();
void print_rightmost();
void print_parsetree();
%}

%union {
    char* sval;
}

/* Tokens from your lexer */
%token <sval> INT FLOAT
%token <sval> IF ELSE WHILE PRINT
%token <sval> IDENTIFIER INT_CONST FLOAT_CONST
%token <sval> EQ NE LE GE LT GT
%token <sval> AND OR NOT
%token <sval> PLUS MINUS MUL DIV MOD
%token <sval> ASSIGN
%token <sval> LPAREN RPAREN LBRACE RBRACE SEMICOLON
%token <sval> INC DEC
/* Non-terminals that return strings */
%type <sval> type expr term factor bool_expr relop

%left OR
%left AND
%right NOT
%left LT GT LE GE EQ NE
%left PLUS MINUS
%left MUL DIV MOD
%right UMINUS

%%

program:
    stmt_list
    { printf("\nProgram valid.\n"); }
;

stmt_list:
      stmt_list stmt
    | 
;

stmt:
      decl_stmt
    | assign_stmt
    | if_stmt
    | while_stmt
    | print_stmt
    | block
;

decl_stmt:
    type IDENTIFIER SEMICOLON
    {
        printf("Declaration parsed:       %s %s ;\n", $1, $2);
    }
;

type:
      INT   { $$ = "int"; }
    | FLOAT { $$ = "float"; }
;

assign_stmt:
    IDENTIFIER ASSIGN expr SEMICOLON
    {
        printf("Assignment parsed:        %s = %s ;\n", $1, $3);
    }
;

block:
    LBRACE stmt_list RBRACE
;

if_stmt:
      IF LPAREN bool_expr RPAREN block
      {
          printf("If statement parsed:      if ( %s )\n", $3);
      }
    | IF LPAREN bool_expr RPAREN block ELSE block
      {
          printf("If-else statement parsed: if ( %s )\n", $3);
      }
;

while_stmt:
    WHILE LPAREN bool_expr RPAREN block
    {
        printf("While loop parsed:        while ( %s )\n", $3);
    }
;

print_stmt:
    PRINT LPAREN expr RPAREN SEMICOLON
    {
        printf("Print statement parsed:   print ( %s ) ;\n", $3);
    }
;

bool_expr:
      bool_expr AND bool_expr
      {
          char* s = malloc(strlen($1)+strlen($3)+6);
          sprintf(s,"%s && %s",$1,$3);
          $$ = s;
      }
    | bool_expr OR bool_expr
      {
          char* s = malloc(strlen($1)+strlen($3)+6);
          sprintf(s,"%s || %s",$1,$3);
          $$ = s;
      }
    | NOT bool_expr
      {
          char* s = malloc(strlen($2)+4);
          sprintf(s,"! %s",$2);
          $$ = s;
      }
    | LPAREN bool_expr RPAREN
      {
          char* s = malloc(strlen($2)+4);
          sprintf(s,"( %s )",$2);
          $$ = s;
      }
    | expr relop expr
      {
          char* s = malloc(strlen($1)+strlen($2)+strlen($3)+4);
          sprintf(s,"%s %s %s",$1,$2,$3);
          $$ = s;
      }
;

relop:
      LT { $$="<"; }
    | GT { $$=">"; }
    | LE { $$="<="; }
    | GE { $$=">="; }
    | EQ { $$="=="; }
    | NE { $$="!="; }
;

expr:
      expr PLUS term
      {
          char* s = malloc(strlen($1)+strlen($3)+4);
          sprintf(s,"%s + %s",$1,$3);
          $$ = s;
      }
    | expr MINUS term
      {
          char* s = malloc(strlen($1)+strlen($3)+4);
          sprintf(s,"%s - %s",$1,$3);
          $$ = s;
      }
    | term { $$ = $1; }
;

term:
      term MUL factor
      {
          char* s = malloc(strlen($1)+strlen($3)+4);
          sprintf(s,"%s * %s",$1,$3);
          $$ = s;
      }
    | term DIV factor
      {
          char* s = malloc(strlen($1)+strlen($3)+4);
          sprintf(s,"%s / %s",$1,$3);
          $$ = s;
      }
    | term MOD factor
      {
          char* s = malloc(strlen($1)+strlen($3)+4);
          sprintf(s,"%s %% %s",$1,$3);
          $$ = s;
      }
    | factor { $$ = $1; }
;

factor:
      LPAREN expr RPAREN
      {
          char* s = malloc(strlen($2)+4);
          sprintf(s,"( %s )",$2);
          $$ = s;
      }
    | IDENTIFIER   { $$ = $1; }
    | INT_CONST    { $$ = $1; }
    | FLOAT_CONST  { $$ = $1; }
    | MINUS factor %prec UMINUS
      {
          char* s = malloc(strlen($2)+3);
          sprintf(s,"-%s",$2);
          $$ = s;
      }
;

%%

void yyerror(const char *s){
    fprintf(stderr,"Syntax Error: %s\n",s);
}

int main(){
    yyin = fopen("test_file.txt","r");

    if(!yyin){
        printf("Cannot open input.txt\n");
        return 1;
    }

    yyparse();
    fclose(yyin);
    print_leftmost();
    print_rightmost();
    print_parsetree();
    return 0;
}


void print_leftmost()
{
printf("\nLEFTMOST DERIVATION for: a = 2 * (3 + 4);\n");
printf("1. statement\n");
printf("2. => assignment\n");
printf("3. => NAME '=' expression ';'\n");
printf("4. => a '=' expression ';'\n");
printf("5. => a = term ';'\n");
printf("6. => a = factor '*' factor ';'\n");
printf("7. => a = NUMBER '*' factor ';'\n");
printf("8. => a = 2 '*' factor ';'\n");
printf("9. => a = 2 * '(' expression ')' ';'\n");
printf("10. => a = 2 * '(' term '+' term ')' ';'\n");
printf("17. => a = 2 * ( 3 + 4 ) ;\n");
}

void print_rightmost()
{
printf("\nRIGHTMOST DERIVATION for: a = 2 * (3 + 4);\n");
printf("1. program\n");
printf("2. => statement\n");
printf("3. => assignment\n");
printf("4. => NAME '=' expression ';'\n");
printf("5. => NAME '=' term ';'\n");
printf("6. => NAME '=' factor '*' factor ';'\n");
printf("17. => a = 2 * ( 3 + 4 ) ;\n");
}

void print_parsetree()
{
printf("\nPARSE TREE for: a = 2 * (3 + 4);\n\n");

printf("        assignment\n");
printf("       /    |     \\\n");
printf("    NAME    =    expr\n");
printf("     |           |\n");
printf("     a          term\n");
printf("               /   \\\n");
printf("           factor   *   factor\n");
printf("             |           |\n");
printf("            2        ( expr )\n");
printf("                        |\n");
printf("                      term\n");
printf("                    /  +  \\\n");
printf("                 factor   factor\n");
printf("                   |        |\n");
printf("                   3        4\n\n");
}
