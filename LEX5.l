%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser2.tab.h"

extern int yylineno;
extern char *yytext;
extern int yylex();
extern FILE *yyin;
%}

DIGIT [0-9]
LETTER [A-Za-z]
ID {LETTER}({LETTER}|{DIGIT}|_)*
NUM {DIGIT}+
FLOATNUM {DIGIT}+"."{DIGIT}+
WHITESPACE [ \t\n]+

%%

"int"      { yylval.sval = strdup(yytext); return INT; }
"float"    { yylval.sval = strdup(yytext); return FLOAT; }
"if"       { yylval.sval = strdup(yytext); return IF; }
"else"     { yylval.sval = strdup(yytext); return ELSE; }
"while"    { yylval.sval = strdup(yytext); return WHILE; }
"print"    { yylval.sval = strdup(yytext); return PRINT; }

{FLOATNUM}  { yylval.sval = strdup(yytext); return FLOAT_CONST; }
{NUM}       { yylval.sval = strdup(yytext); return INT_CONST; }
{ID}        { yylval.sval = strdup(yytext); return IDENTIFIER; }

"=="       { yylval.sval = strdup(yytext); return EQ; }
"!="       { yylval.sval = strdup(yytext); return NE; }
"<="       { yylval.sval = strdup(yytext); return LE; }
">="       { yylval.sval = strdup(yytext); return GE; }
"<"        { yylval.sval = strdup(yytext); return LT; }
">"        { yylval.sval = strdup(yytext); return GT; }

"&&"       { yylval.sval = strdup(yytext); return AND; }
"||"       { yylval.sval = strdup(yytext); return OR; }
"!"        { yylval.sval = strdup(yytext); return NOT; }

"+"        { yylval.sval = strdup(yytext); return PLUS; }
"-"        { yylval.sval = strdup(yytext); return MINUS; }
"*"        { yylval.sval = strdup(yytext); return MUL; }
"/"        { yylval.sval = strdup(yytext); return DIV; }
"%"        { yylval.sval = strdup(yytext); return MOD; }

"="        { yylval.sval = strdup(yytext); return ASSIGN; }

"("        { yylval.sval = strdup(yytext); return LPAREN; }
")"        { yylval.sval = strdup(yytext); return RPAREN; }
"{"        { yylval.sval = strdup(yytext); return LBRACE; }
"}"        { yylval.sval = strdup(yytext); return RBRACE; }
";"        { yylval.sval = strdup(yytext); return SEMICOLON; }

"++"       { yylval.sval = strdup(yytext); return INC; }
"--"       { yylval.sval = strdup(yytext); return DEC; }

"//".*     { /* skip single-line comments */ }

{WHITESPACE} { /* ignore whitespace */ }

.           { fprintf(stderr, "Lexical Error: Unexpected character '%s'\n", yytext); }

%%

int yywrap() { return 1; }