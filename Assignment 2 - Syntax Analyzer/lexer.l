%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "y.tab.h" 

extern YYSTYPE yylval;

/* Global position tracking */
int line_num = 1;
int col_num = 1;

void report_error(const char *msg);
%}

/* =========================== DEFINITIONS =========================== */

/* Character classes */
DIGIT           [0-9]
HEX_DIGIT       [0-9a-fA-F]
LETTER          [a-zA-Z]
IDENTIFIER      {LETTER}({LETTER}|{DIGIT}|_)*

/* Numbers */
DECIMAL         {DIGIT}+
HEXADECIMAL     0[xX]{HEX_DIGIT}+
DOUBLE_BASIC    {DIGIT}+\.{DIGIT}*
DOUBLE_SCI      {DIGIT}+\.{DIGIT}*[eE][+-]?{DIGIT}+

/* String and whitespace */
STRING          \"([^\\\"\n]|\\.)*\"
WHITESPACE      [ \t]+
NEWLINE         \n

/* Comments */
LINE_COMMENT    \/\/.*
BLOCK_COMMENT   \/\*

/* Comment state */
%x COMMENT

%%

 /* =========================== KEYWORDS =========================== */
void            { col_num += yyleng; yylval.str = "void"; return T_VOID; }
int             { col_num += yyleng; yylval.str = "int"; return T_INT; }
double          { col_num += yyleng; yylval.str = "double"; return T_DOUBLE; }
bool            { col_num += yyleng; yylval.str = "bool"; return T_BOOL; }
string          { col_num += yyleng; yylval.str = "string"; return T_STRING; }
extends         { col_num += yyleng; return T_EXTENDS; }
implements      { col_num += yyleng; return T_IMPLEMENTS; }
for             { col_num += yyleng; return T_FOR; }
while           { col_num += yyleng; return T_WHILE; }
do              { col_num += yyleng; return T_DO; }
ReadInteger     { col_num += yyleng; return T_READINTEGER; }
ReadLine        { col_num += yyleng; return T_READLINE; }
class           { col_num += yyleng; return T_CLASS; }
interface       { col_num += yyleng; return T_INTERFACE; }
if              { col_num += yyleng; return T_IF; }
else            { col_num += yyleng; return T_ELSE; }
return          { col_num += yyleng; return T_RETURN; }
null            { col_num += yyleng; return T_NULL; }
this            { col_num += yyleng; return T_THIS; }
break           { col_num += yyleng; return T_BREAK; }
New             { col_num += yyleng; return T_NEW; }
NewArray        { col_num += yyleng; return T_NEWARRAY; }
Print           { col_num += yyleng; return T_PRINT; }

 /* Boolean constants */
true|false      { 
                    col_num += yyleng;
                    return T_BOOL_CONST; 
                }

 /* =========================== OPERATORS =========================== */
"<="            { col_num += yyleng; return T_LESS_EQ; }
">="            { col_num += yyleng; return T_GREATER_EQ; }
"=="            { col_num += yyleng; return T_EQUAL; }
"!="            { col_num += yyleng; return T_NOT_EQUAL; }
"&&"            { col_num += yyleng; return T_AND; }
"||"            { col_num += yyleng; return T_OR; }

"+"             { col_num += yyleng; return T_PLUS; }
"-"             { col_num += yyleng; return T_MINUS; }
"*"             { col_num += yyleng; return T_MULTIPLY; }
"/"             { col_num += yyleng; return T_DIVIDE; }
"%"             { col_num += yyleng; return T_MODULO; }
"\\"            { col_num += yyleng; return T_BACKSLASH; }
"<"             { col_num += yyleng; return T_LESS; }
">"             { col_num += yyleng; return T_GREATER; }
"="             { col_num += yyleng; return T_ASSIGN; }
"!"             { col_num += yyleng; return T_NOT; }

 /* =========================== DELIMITERS =========================== */
";"             { col_num += yyleng; return T_SEMICOLON; }
","             { col_num += yyleng; return T_COMMA; }
"."             { col_num += yyleng; return T_DOT; }
"["             { col_num += yyleng; return T_LBRACKET; }
"]"             { col_num += yyleng; return T_RBRACKET; }
"("             { col_num += yyleng; return T_LPAREN; }
")"             { col_num += yyleng; return T_RPAREN; }
"{"             { col_num += yyleng; return T_LBRACE; }
"}"             { col_num += yyleng; return T_RBRACE; }

 /* =========================== CONSTANTS =========================== */
{HEXADECIMAL}   { 
                    col_num += yyleng;
                    yylval.intval = atoi(yytext);
                    return T_INTEGER_CONST; 
                }

{DECIMAL}       { 
                    col_num += yyleng;
                    yylval.intval = atoi(yytext);
                    return T_INTEGER_CONST; 
                }

{DOUBLE_SCI}    { 
                    col_num += yyleng;
                    yylval.dblval = atof(yytext);
                    return T_DOUBLE_CONST; 
                }

{DOUBLE_BASIC}  { 
                    col_num += yyleng;
                    yylval.dblval = atof(yytext);
                    return T_DOUBLE_CONST; 
                }

{STRING}        { 
                    col_num += yyleng;
                    yylval.str = strdup(yytext);
                    return T_STRING_CONST; 
                }

{IDENTIFIER}    { 
                    col_num += yyleng; 
                    if (strlen(yytext) > 31) {
                        report_error("Identifier exceeds 31 characters");
                        return T_ERROR;
                    }
                    yylval.str = strdup(yytext);
                    return T_IDENTIFIER; 
                }

 /* =========================== COMMENTS =========================== */
{LINE_COMMENT}      { col_num += yyleng; }
{BLOCK_COMMENT}     { BEGIN(COMMENT); col_num += 2; }

<COMMENT>"*/"       { BEGIN(INITIAL); col_num += 2; }
<COMMENT>[^*\n]+    { col_num += yyleng; }
<COMMENT>"*"        { col_num++; }
<COMMENT>{NEWLINE}  { line_num++; col_num = 1; }
<COMMENT><<EOF>>    {
                        report_error("Unterminated block comment");
                        return T_ERROR;
                    }


 /* =========================== WHITESPACE =========================== */
{WHITESPACE}    { col_num += yyleng; }
{NEWLINE}       { line_num++; col_num = 1; }

 /* =========================== ERROR HANDLING =========================== */
\"[^\n\"]*{NEWLINE} { 
                        report_error("String cannot span multiple lines"); 
                        return T_ERROR; 
                    }

\"[^\n\"]*$       { 
                        report_error("Unterminated string"); 
                        return T_ERROR; 
                    }

.               { 
                        char msg[50];
                        sprintf(msg, "Unexpected character '%c'", yytext[0]);
                        report_error(msg);
                        col_num++;
                        return T_ERROR;
                    }

%%

/* ======================== HELPER FUNCTIONS ======================== */

void report_error(const char *msg) {
    fprintf(stderr, "Lexical Error at line %d, col %d: %s\n", line_num, col_num, msg);
}

int yywrap() {
    return 1;
}
