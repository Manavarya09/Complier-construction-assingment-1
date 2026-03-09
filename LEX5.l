%{
#include <stdio.h>
#include <stdlib.h>
void print_token(const char* type, const char* value);
%}

DIGIT [0-9]
LETTER [A-Za-z]
ID {LETTER}({LETTER}|{DIGIT}|_)*
INT {DIGIT}+
FLOAT {DIGIT}+"."{DIGIT}+
WHITESPACE [ \t\n]+

%%

"int" { print_token("KEYWORD", yytext); }
"float" { print_token("KEYWORD", yytext); }
"if" { print_token("KEYWORD", yytext); }
"else" { print_token("KEYWORD", yytext); }
"while" { print_token("KEYWORD", yytext); }
"for" { print_token("KEYWORD", yytext); }
"return" { print_token("KEYWORD", yytext); }
"break" { print_token("KEYWORD", yytext); }
"continue" { print_token("KEYWORD", yytext); }
"print" { print_token("KEYWORD", yytext); }

{FLOAT} { print_token("FLOAT_LITERAL", yytext); }
{INT} { print_token("INT_LITERAL", yytext); }
{ID} { print_token("IDENTIFIER", yytext); }

"=="|"!="|"<="|">="|"<"|">" { print_token("RELATIONAL_OP", yytext); }
"&&"|"||"|"!" { print_token("LOGICAL_OP", yytext); }
"+"|"-"|"*"|"/"|"%" { print_token("ARITHMETIC_OP", yytext); }

"=" { print_token("ASSIGN_OP", yytext); }

"("|")"|"{"|"}"|";"|"," { print_token("DELIMITER", yytext); }

"//".* { }

{WHITESPACE} { }

. { printf("Lexical Error: Unexpected character '%s'\n", yytext); }

%%

void print_token(const char* type, const char* value) {
printf("%s is %s : ", value, type);
printf("<%s , %s>\n", type, value);
}

int main() {
yyin = fopen("test_file.txt","r");
if(!yyin){
printf("Error opening file\n");
return 1;
}
yylex();
fclose(yyin);
return 0;
}

int yywrap() {
return 1;
}