%{

#include <stdio.h>
#include <string.h>
#include <stdlib.h>

/* =========================== TOKEN DEFINITIONS =========================== */
typedef enum {
    /* Keywords */
    T_VOID, T_INT, T_DOUBLE, T_BOOL, T_STRING,
    T_EXTENDS, T_IMPLEMENTS, T_FOR, T_WHILE, 
    T_READINTEGER, T_READLINE, T_CLASS, T_INTERFACE,
    T_IF, T_ELSE, T_RETURN, T_NULL, T_THIS,
    T_BREAK, T_NEW, T_NEWARRAY, T_PRINT,
    
    /* Literals and Identifiers */
    T_IDENTIFIER, T_INTEGER_CONST, T_DOUBLE_CONST, 
    T_BOOL_CONST, T_STRING_CONST,
    
    /* Operators */
    T_PLUS, T_MINUS, T_MULTIPLY, T_DIVIDE, T_MODULO, T_BACKSLASH,
    T_LESS, T_LESS_EQ, T_GREATER, T_GREATER_EQ, 
    T_ASSIGN, T_EQUAL, T_NOT_EQUAL,
    T_AND, T_OR, T_NOT,
    
    /* Delimiters */
    T_SEMICOLON, T_COMMA, T_DOT,
    T_LBRACKET, T_RBRACKET, T_LPAREN, T_RPAREN, T_LBRACE, T_RBRACE,
    
    /* Special */
    T_EOF, T_ERROR
} TokenType;

/* Global position tracking */
int line_num = 1;
int col_num = 1;

/* =========================== HELPER FUNCTIONS =========================== */

const char* token_name(TokenType type) {
    static const char* names[] = {
        /* Keywords */
        "VOID", "INT", "DOUBLE", "BOOL", "STRING",
        "EXTENDS", "IMPLEMENTS", "FOR", "WHILE",
        "READINTEGER", "READLINE", "CLASS", "INTERFACE",
        "IF", "ELSE", "RETURN", "NULL", "THIS",
        "BREAK", "NEW", "NEWARRAY", "PRINT",
        
        /* Literals and Identifiers */
        "IDENTIFIER", "INTEGER_CONST", "DOUBLE_CONST", 
        "BOOL_CONST", "STRING_CONST",
        
        /* Operators */
        "PLUS", "MINUS", "MULTIPLY", "DIVIDE", "MODULO", "BACKSLASH",
        "LESS", "LESS_EQ", "GREATER", "GREATER_EQ",
        "ASSIGN", "EQUAL", "NOT_EQUAL",
        "AND", "OR", "NOT",
        
        /* Delimiters */
        "SEMICOLON", "COMMA", "DOT",
        "LBRACKET", "RBRACKET", "LPAREN", "RPAREN", "LBRACE", "RBRACE",
        
        /* Special */
        "EOF", "ERROR"
    };
    
    if (type >= 0 && type < sizeof(names)/sizeof(names[0])) {
        return names[type];
    }
    return "UNKNOWN";
}

void print_token(TokenType type, const char* lexeme) {
    printf("%-4d %-4d %-15s %s\n", line_num, col_num, token_name(type), lexeme);
    col_num += strlen(lexeme);
}

void update_position(int chars) {
    col_num += chars;
}

void report_error(const char* msg) {
    fprintf(stderr, "ERROR [%d:%d] %s\n", line_num, col_num, msg);
}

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
STRING          \"[^\n\"]*\"
WHITESPACE      [ \t]+
NEWLINE         \n

/* Comments */
LINE_COMMENT    \/\/.*
BLOCK_COMMENT   \/\*

/* Comment state */
%x COMMENT

%%

 /* =========================== KEYWORDS =========================== */
void            { print_token(T_VOID, yytext); return T_VOID; }
int             { print_token(T_INT, yytext); return T_INT; }
double          { print_token(T_DOUBLE, yytext); return T_DOUBLE; }
bool            { print_token(T_BOOL, yytext); return T_BOOL; }
string          { print_token(T_STRING, yytext); return T_STRING; }
extends         { print_token(T_EXTENDS, yytext); return T_EXTENDS; }
implements      { print_token(T_IMPLEMENTS, yytext); return T_IMPLEMENTS; }
for             { print_token(T_FOR, yytext); return T_FOR; }
while           { print_token(T_WHILE, yytext); return T_WHILE; }
ReadInteger     { print_token(T_READINTEGER, yytext); return T_READINTEGER; }
ReadLine        { print_token(T_READLINE, yytext); return T_READLINE; }
class           { print_token(T_CLASS, yytext); return T_CLASS; }
interface       { print_token(T_INTERFACE, yytext); return T_INTERFACE; }
if              { print_token(T_IF, yytext); return T_IF; }
else            { print_token(T_ELSE, yytext); return T_ELSE; }
return          { print_token(T_RETURN, yytext); return T_RETURN; }
null            { print_token(T_NULL, yytext); return T_NULL; }
this            { print_token(T_THIS, yytext); return T_THIS; }
break           { print_token(T_BREAK, yytext); return T_BREAK; }
New             { print_token(T_NEW, yytext); return T_NEW; }
NewArray        { print_token(T_NEWARRAY, yytext); return T_NEWARRAY; }
Print           { print_token(T_PRINT, yytext); return T_PRINT; }

 /* Boolean constants */
true            { print_token(T_BOOL_CONST, yytext); return T_BOOL_CONST; }
false           { print_token(T_BOOL_CONST, yytext); return T_BOOL_CONST; }

 /* =========================== OPERATORS =========================== */
 /* Multi-character operators */
"<="            { print_token(T_LESS_EQ, yytext); return T_LESS_EQ; }
">="            { print_token(T_GREATER_EQ, yytext); return T_GREATER_EQ; }
"=="            { print_token(T_EQUAL, yytext); return T_EQUAL; }
"!="            { print_token(T_NOT_EQUAL, yytext); return T_NOT_EQUAL; }
"&&"            { print_token(T_AND, yytext); return T_AND; }
"||"            { print_token(T_OR, yytext); return T_OR; }

 /* Single-character operators */
"+"             { print_token(T_PLUS, yytext); return T_PLUS; }
"-"             { print_token(T_MINUS, yytext); return T_MINUS; }
"*"             { print_token(T_MULTIPLY, yytext); return T_MULTIPLY; }
"/"             { print_token(T_DIVIDE, yytext); return T_DIVIDE; }
"%"             { print_token(T_MODULO, yytext); return T_MODULO; }
"\\"            { print_token(T_BACKSLASH, yytext); return T_BACKSLASH; }
"<"             { print_token(T_LESS, yytext); return T_LESS; }
">"             { print_token(T_GREATER, yytext); return T_GREATER; }
"="             { print_token(T_ASSIGN, yytext); return T_ASSIGN; }
"!"             { print_token(T_NOT, yytext); return T_NOT; }

 /* =========================== DELIMITERS =========================== */
";"             { print_token(T_SEMICOLON, yytext); return T_SEMICOLON; }
","             { print_token(T_COMMA, yytext); return T_COMMA; }
"."             { print_token(T_DOT, yytext); return T_DOT; }
"["             { print_token(T_LBRACKET, yytext); return T_LBRACKET; }
"]"             { print_token(T_RBRACKET, yytext); return T_RBRACKET; }
"("             { print_token(T_LPAREN, yytext); return T_LPAREN; }
")"             { print_token(T_RPAREN, yytext); return T_RPAREN; }
"{"             { print_token(T_LBRACE, yytext); return T_LBRACE; }
"}"             { print_token(T_RBRACE, yytext); return T_RBRACE; }

 /* =========================== CONSTANTS =========================== */
{HEXADECIMAL}   { print_token(T_INTEGER_CONST, yytext); return T_INTEGER_CONST; }
{DECIMAL}       { print_token(T_INTEGER_CONST, yytext); return T_INTEGER_CONST; }
{DOUBLE_SCI}    { print_token(T_DOUBLE_CONST, yytext); return T_DOUBLE_CONST; }
{DOUBLE_BASIC}  { print_token(T_DOUBLE_CONST, yytext); return T_DOUBLE_CONST; }

{STRING}        { 
                    print_token(T_STRING_CONST, yytext); 
                    return T_STRING_CONST; 
                }

{IDENTIFIER}    { 
                    if (strlen(yytext) > 31) {
                        report_error("Identifier exceeds 31 characters");
                        return T_ERROR;
                    }
                    print_token(T_IDENTIFIER, yytext); 
                    return T_IDENTIFIER; 
                }

 /* =========================== COMMENTS =========================== */
{LINE_COMMENT}      { update_position(strlen(yytext)); }
{BLOCK_COMMENT}     { BEGIN(COMMENT); update_position(2); }

<COMMENT>"*/"       { BEGIN(INITIAL); update_position(2); }
<COMMENT>[^*\n]+    { update_position(strlen(yytext)); }
<COMMENT>"*"        { update_position(1); }
<COMMENT>{NEWLINE}  { line_num++; col_num = 1; }

 /* =========================== WHITESPACE =========================== */
{WHITESPACE}    { update_position(strlen(yytext)); }
{NEWLINE}       { line_num++; col_num = 1; }

 /* =========================== ERROR HANDLING =========================== */
\"[^\n\"]*{NEWLINE}  { 
                        report_error("String cannot span multiple lines"); 
                        return T_ERROR; 
                    }

\"[^\n\"]*$          { 
                        report_error("Unterminated string"); 
                        return T_ERROR; 
                    }

.                   { 
                        char msg[50];
                        sprintf(msg, "Unexpected character '%c'", yytext[0]);
                        report_error(msg);
                        update_position(1);
                        return T_ERROR;
                    }

<<EOF>>             { return T_EOF; }

%%

/* =========================== MAIN PROGRAM =========================== */

int yywrap() {
    return 1;
}

void print_header() {
    printf("=====================================\n");
    printf("      LEXICAL ANALYSIS RESULTS      \n");
    printf("=====================================\n");
    printf("Line Col  Token Type      Lexeme\n");
    printf("---- ---- --------------- --------\n");
}

int main(int argc, char** argv) {
    /* Handle file input */
    if (argc > 1) {
        FILE* input = fopen(argv[1], "r");
        if (!input) {
            fprintf(stderr, "Cannot open file: %s\n", argv[1]);
            return 1;
        }
        yyin = input;
    }
    
    print_header();
    
    /* Process tokens */
    TokenType token;
    int error_count = 0;
    
    while ((token = yylex()) != T_EOF) {
        if (token == T_ERROR) {
            error_count++;
            continue;
        }
    }
    
    printf("=====================================\n");
    if (error_count > 0) {
        printf("Completed with %d error(s)\n", error_count);
    } else {
        printf("Lexical analysis completed successfully!\n");
    }
    
    /* Cleanup */
    if (argc > 1) {
        fclose(yyin);
    }
    
    return error_count > 0 ? 1 : 0;
}
