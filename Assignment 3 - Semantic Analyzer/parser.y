%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include "symbol.h"

extern int yylex();
extern FILE *yyin;
extern int line_num;
extern int col_num;
void yyerror(const char *s);

typedef struct {
    char *place;
} ExprAttr;

/* ================= TAC Buffering & State ================= */

/* Instruction Types */
typedef enum {
    Q_STANDARD, 
    Q_IF_TRUE, 
    Q_GOTO, 
    Q_LABEL  
} QuadType;

/* Instruction Structure */
typedef struct {
    QuadType type;
    char *text;     
    char *op;  
    int labelID;  
    int src_line; 
} Quad;

#define MAX_QUADS 10000
Quad code[MAX_QUADS];
int codeIdx = 0;

int tempCount = 0;
int labelCount = 0;
int in_main = 0;
int semantic_error = 0;

/* Start numbering output lines from 1 */
int start_output_line = 1; 

/* New temporary name t0, t1, ... */
char *newTemp(void) {
    char buf[32];
    sprintf(buf, "t%d", tempCount++);
    return strdup(buf);
}

/* New label ID (integer) */
int newLabel(void) {
    return labelCount++;
}

/* Emit standard instruction */
void emit(const char *fmt, ...) {
    if (!in_main) return;
    if (codeIdx >= MAX_QUADS) { fprintf(stderr, "FATAL: Code buffer full\n"); exit(1); }

    char buffer[256];
    va_list args;
    va_start(args, fmt);
    vsprintf(buffer, fmt, args);
    va_end(args);

    code[codeIdx].type = Q_STANDARD;
    code[codeIdx].text = strdup(buffer);
    code[codeIdx].labelID = -1;
    code[codeIdx].src_line = line_num; 
    codeIdx++;
}

/* Emit: if (op) goto label (Jump if True) */
void emitIfTrue(char *op, int label) {
    if (!in_main) return;
    code[codeIdx].type = Q_IF_TRUE;
    code[codeIdx].op = op;
    code[codeIdx].labelID = label;
    code[codeIdx].src_line = line_num;
    codeIdx++;
}

/* Emit: goto label */
void emitGoto(int label) {
    if (!in_main) return;
    code[codeIdx].type = Q_GOTO;
    code[codeIdx].labelID = label;
    code[codeIdx].src_line = line_num;
    codeIdx++;
}

/* Define a label at the current position */
void emitLabel(int label) {
    if (!in_main) return;
    code[codeIdx].type = Q_LABEL;
    code[codeIdx].labelID = label;
    code[codeIdx].src_line = line_num;
    codeIdx++;
}

/* Resolve labels and print final code with line numbers */
void printCode() {
    int *labelToLine = (int*)malloc(sizeof(int) * (labelCount + 1));
    int i;
    int currentLine = start_output_line;
    int lastSrcLine = -1;

    /* Pass 1: Calculate line numbers for all labels */
    for (i = 0; i < codeIdx; i++) {
        if (code[i].type == Q_LABEL) {
            labelToLine[code[i].labelID] = currentLine;
        } else {
            currentLine++;
        }
    }

    /* Pass 2: Print instructions with resolved targets */
    currentLine = start_output_line;
    for (i = 0; i < codeIdx; i++) {
        if (code[i].type == Q_LABEL) continue; 
        
        if (lastSrcLine != -1 && code[i].src_line > lastSrcLine) {
            printf("\n"); 
        }
        
        /* Print Source Line Info */
        if (code[i].src_line != lastSrcLine) {
             printf("\t\t\t\t\t[Source Code Line %d] \n", code[i].src_line);
        }
        lastSrcLine = code[i].src_line;

        /* Print Left-side Source Line Number + TAC Line Number */
        printf("%4d: ", currentLine++);
        
        switch(code[i].type) {
            case Q_STANDARD:
                printf("%s\n", code[i].text);
                break;
            case Q_IF_TRUE:
                printf("if %s goto %d\n", code[i].op, labelToLine[code[i].labelID]);
                break;
            case Q_GOTO:
                printf("goto %d\n", labelToLine[code[i].labelID]);
                break;
            case Q_LABEL:
                break;
        }
    }
    free(labelToLine);
}

%}

%code requires {
    typedef struct {
        int l1;
        int l2;
    } LabelPair;
}

/* ======================= UNION & TYPED SYMBOLS ===================== */
%union {
    char *str;    
    int intval;   
    double dblval;  
    int boolval; 
    ExprAttr expr; 
    LabelPair pair; 
}

/* Tokens that carry string values */
%token <str> T_IDENTIFIER
%token <str> T_VOID T_INT T_DOUBLE T_BOOL T_STRING
%token <str> T_STRING_CONST

/* Tokens that carry numeric / bool values */
%token <intval> T_INTEGER_CONST
%token <dblval> T_DOUBLE_CONST
%token <boolval> T_BOOL_CONST

/* Other tokens without semantic value */
%token T_ERROR
%token T_EXTENDS T_IMPLEMENTS T_FOR T_WHILE
%token T_READINTEGER T_READLINE T_CLASS T_INTERFACE
%token T_IF T_ELSE T_RETURN T_NULL T_THIS
%token T_BREAK T_NEW T_NEWARRAY T_PRINT
%token T_PLUS T_MINUS T_MULTIPLY T_DIVIDE T_MODULO T_BACKSLASH
%token T_LESS T_LESS_EQ T_GREATER T_GREATER_EQ
%token T_ASSIGN T_EQUAL T_NOT_EQUAL
%token T_AND T_OR T_NOT
%token T_SEMICOLON T_COMMA T_DOT
%token T_LBRACKET T_RBRACKET T_LPAREN T_RPAREN T_LBRACE T_RBRACE
%token T_DO

/* Nonterminal types */
%type <str> Type
%type <expr> Expr LValue Constant ExprOpt
%type <intval> IfHead
%type <pair> WhileHead

/* Precedence and associativity */
%right T_ASSIGN
%left T_OR
%left T_AND
%left T_EQUAL T_NOT_EQUAL
%left T_LESS T_LESS_EQ T_GREATER T_GREATER_EQ
%left T_PLUS T_MINUS
%left T_MULTIPLY T_DIVIDE T_MODULO
%right T_NOT UMINUS
%left T_DOT T_LBRACKET
%nonassoc T_IFX
%nonassoc T_ELSE

%start Program

%%

/* ============================== PROGRAM ============================ */
Program:
    DeclList
    ;

DeclList:
    DeclList Decl
    | Decl
    ;

Decl:
    VarDecl
    | FunDecl
    | ClassDecl
    ;

/* =============================== TYPES ============================= */
Type:
    T_INT         { $$ = $1; }
    | T_DOUBLE    { $$ = $1; }
    | T_BOOL      { $$ = $1; }
    | T_STRING    { $$ = $1; }
    | T_VOID      { $$ = $1; }
    | T_IDENTIFIER { $$ = $1; }
    ;

/* ============================ VARIABLES ============================ */
VarDecl:
    Type T_IDENTIFIER T_SEMICOLON
    {
        if (insertSymbol($2, $1, 0, 0, SCOPE_GLOBAL, line_num, col_num) < 0)
            semantic_error = 1;
        emit("// Declaration: %s %s", $1, $2);
    }
    | T_IDENTIFIER T_NEWARRAY T_LPAREN T_INTEGER_CONST T_COMMA Type T_RPAREN T_SEMICOLON
    {
        if (insertSymbol($1, $6, 1, $4, SCOPE_GLOBAL, line_num, col_num) < 0)
            semantic_error = 1;
        emit("// Array Declaration: %s", $1);
    }
    ;

/* ============================ FUNCTIONS ============================ */
FunDecl:
    Type T_IDENTIFIER T_LPAREN FormalList T_RPAREN StmtBlock
    {
        fprintf(stderr, 
            "Semantic Error at line %d, col %d: functions with parameters not supported (found '%s')\n", 
            line_num, col_num, $2);
        semantic_error = 1;
    }
    | Type T_IDENTIFIER T_LPAREN T_RPAREN 
    { 
        if (strcmp($1, "void") == 0 && strcmp($2, "main") == 0) {
            /* entering main(): enable TAC */
            in_main = 1; 
            emit("// Function: void main()");
        } else {
            fprintf(stderr, 
                "Semantic Error at line %d, col %d: function '%s' not supported (only 'void main()')\n", 
                line_num, col_num, $2);
            semantic_error = 1;
        }
    }
    StmtBlock
    {
        in_main = 0;
    }
    ;

FormalList:
    FormalList T_COMMA Type T_IDENTIFIER
    | Type T_IDENTIFIER
    ;

/* ============================== CLASSES ============================ */
ClassDecl:
    T_CLASS T_IDENTIFIER T_LBRACE FieldList T_RBRACE
    {
        fprintf(stderr, 
            "Semantic Error at line %d, col %d: classes are not supported\n", 
            line_num, col_num);
        semantic_error = 1;
    }
    | T_CLASS T_IDENTIFIER T_LBRACE T_RBRACE
    {
        fprintf(stderr, 
            "Semantic Error at line %d, col %d: classes are not supported\n", 
            line_num, col_num);
        semantic_error = 1;
    }
    ;

FieldList:
    FieldList Field
    | Field
    ;

Field:
    VarDecl
    | FunDecl
    ;

/* ========================= BLOCKS & STATEMENTS ===================== */
StmtBlock:
    T_LBRACE VarDeclList StmtList T_RBRACE
    | T_LBRACE StmtList T_RBRACE
    | T_LBRACE VarDeclList T_RBRACE
    | T_LBRACE T_RBRACE
    ;

VarDeclList:
    VarDeclList VarDecl
    | VarDecl
    ;

StmtList:
    StmtList Stmt
    | Stmt
    ;

Stmt:
    Expr T_SEMICOLON
    | IfStmt
    | WhileStmt
    | DoWhileStmt
    | ForStmt
    | ReturnStmt
    | BreakStmt
    | StmtBlock
    | T_SEMICOLON
    ;

/* =============================== IF ================================ */
IfHead: T_IF T_LPAREN Expr T_RPAREN 
    {
        int L_true = newLabel();
        int L_false = newLabel();
        
        emitIfTrue($3.place, L_true); // Jump to True block
        emitGoto(L_false);            // Else, jump to False/End
        emitLabel(L_true);            // Start of True block
        
        $$ = L_false;                 // Pass L_false up
    }
    ;

IfStmt:
    IfHead Stmt %prec T_IFX
    {
        emitLabel($1);
    }
    | IfHead Stmt T_ELSE 
    {
        int L_end = newLabel();
        emitGoto(L_end);
        
        emitLabel($1);
        
        $<intval>$ = L_end; 
    }
    Stmt
    {
        emitLabel($<intval>4);
    }
    ;

/* =============================== LOOPS ============================= */
WhileHead: T_WHILE 
    { 
        int L_test = newLabel();
        emitLabel(L_test);
        $<intval>$ = L_test; /* Store L_test */
    } 
    T_LPAREN Expr T_RPAREN
    {
        int L_test = $<intval>2;
        int L_body = newLabel();
        int L_end = newLabel();
        
        emitIfTrue($4.place, L_body);
        emitGoto(L_end);
        emitLabel(L_body);
        
        $$.l1 = L_test;
        $$.l2 = L_end;
    }
    ;

WhileStmt: WhileHead Stmt
    {
        emitGoto($1.l1);
        emitLabel($1.l2);
    }
    ;

DoWhileStmt:
    T_DO 
    {
        int L_start = newLabel();
        emitLabel(L_start);
        $<intval>$ = L_start;
    }
    Stmt T_WHILE T_LPAREN Expr T_RPAREN T_SEMICOLON
    {
        emitIfTrue($6.place, $<intval>2);
    }
    ;

ExprOpt:
    Expr        { $$.place = $1.place; }
    | /* empty */ { $$.place = NULL; }
    ;

ForStmt:
    T_FOR T_LPAREN ExprOpt T_SEMICOLON 
    {
        int L_test = newLabel();
        emitLabel(L_test);
        $<intval>$ = L_test;
    }
    ExprOpt T_SEMICOLON 
    {
        int L_body = newLabel();
        int L_end = newLabel();
        int L_test = $<intval>5; // From previous action
        
        if ($6.place != NULL) {
            emitIfTrue($6.place, L_body);
            emitGoto(L_end);
        } else {
            /* No condition = infinite loop */
        }
        
        emitLabel(L_body);
        
        LabelPair p; p.l1 = L_test; p.l2 = L_end;
        $<pair>$ = p;
    }
    ExprOpt T_RPAREN Stmt
    {
        LabelPair p = $<pair>8;
        if ($9.place != NULL) {
             emit("// Update: %s", $9.place);
        }

        emitGoto(p.l1); // goto L_test
        emitLabel(p.l2); // L_end
    }
    ;

/* ============================ RETURN/BREAK ========================= */
ReturnStmt:
    T_RETURN Expr T_SEMICOLON
    {
        emit("return %s", $2.place);
    }
    | T_RETURN T_SEMICOLON
    {
        emit("return");
    }
    ;

BreakStmt:
    T_BREAK T_SEMICOLON
    {
        emit("break");
    }
    ;

/* ============================ EXPRESSIONS ========================== */
Expr:
    LValue T_ASSIGN Expr
    {
        emit("%s = %s", $1.place, $3.place);
        $$.place = $1.place;
    }
    | Expr T_OR Expr
    {
        char *t = newTemp();
        emit("%s = %s || %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_AND Expr
    {
        char *t = newTemp();
        emit("%s = %s && %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_EQUAL Expr
    {
        char *t = newTemp();
        emit("%s = %s == %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_NOT_EQUAL Expr
    {
        char *t = newTemp();
        emit("%s = %s != %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_LESS Expr
    {
        char *t = newTemp();
        emit("%s = %s < %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_LESS_EQ Expr
    {
        char *t = newTemp();
        emit("%s = %s <= %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_GREATER Expr
    {
        char *t = newTemp();
        emit("%s = %s > %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_GREATER_EQ Expr
    {
        char *t = newTemp();
        emit("%s = %s >= %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_PLUS Expr
    {
        char *t = newTemp();
        emit("%s = %s + %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_MINUS Expr
    {
        char *t = newTemp();
        emit("%s = %s - %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_MULTIPLY Expr
    {
        char *t = newTemp();
        emit("%s = %s * %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_DIVIDE Expr
    {
        char *t = newTemp();
        emit("%s = %s / %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | Expr T_MODULO Expr
    {
        char *t = newTemp();
        emit("%s = %s %% %s", t, $1.place, $3.place);
        $$.place = t;
    }
    | T_NOT Expr
    {
        char *t = newTemp();
        emit("%s = ! %s", t, $2.place);
        $$.place = t;
    }
    | T_MINUS Expr %prec UMINUS
    {
        char *t = newTemp();
        emit("%s = - %s", t, $2.place);
        $$.place = t;
    }
    | T_LPAREN Expr T_RPAREN
    {
        $$.place = $2.place;
    }
    | LValue
    {
        $$.place = $1.place;
    }
    | Constant
    {
        $$.place = $1.place;
    }
    | T_THIS
    {
        fprintf(stderr, "Semantic Error at line %d, col %d: 'this' not supported\n", line_num, col_num);
        semantic_error = 1;
        $$.place = newTemp();
    }
    | T_IDENTIFIER T_LPAREN ActualList T_RPAREN
    {
        fprintf(stderr, "Semantic Error at line %d, col %d: function calls not supported\n", line_num, col_num);
        semantic_error = 1;
        $$.place = newTemp();
    }
    | T_IDENTIFIER T_LPAREN T_RPAREN
    {
        fprintf(stderr, "Semantic Error at line %d, col %d: function calls not supported\n", line_num, col_num);
        semantic_error = 1;
        $$.place = newTemp();
    }
    | LValue T_DOT T_IDENTIFIER T_LPAREN ActualList T_RPAREN
    {
        fprintf(stderr, "Semantic Error at line %d, col %d: method calls not supported\n", line_num, col_num);
        semantic_error = 1;
        $$.place = newTemp();
    }
    | LValue T_DOT T_IDENTIFIER T_LPAREN T_RPAREN
    {
        fprintf(stderr, "Semantic Error at line %d, col %d: method calls not supported\n", line_num, col_num);
        semantic_error = 1;
        $$.place = newTemp();
    }
    | T_NEW T_IDENTIFIER T_LPAREN T_RPAREN
    {
        fprintf(stderr, "Semantic Error at line %d, col %d: object allocation not supported\n", line_num, col_num);
        semantic_error = 1;
        $$.place = newTemp();
    }
    ;

/* ============================ LVALUES ============================== */
LValue:
    T_IDENTIFIER
    {
        int idx = lookupSymbol($1, SCOPE_GLOBAL);
        if (idx == -1) {
            fprintf(stderr, "Semantic Error at line %d, col %d: undeclared identifier '%s'\n", line_num, col_num, $1);
            semantic_error = 1;
        }
        $$.place = $1;
    }
    | LValue T_DOT T_IDENTIFIER
    {
        fprintf(stderr, "Semantic Error at line %d, col %d: field access not supported\n", line_num, col_num);
        semantic_error = 1;
        $$.place = $1.place;
    }
    | LValue T_LBRACKET Expr T_RBRACKET
    {
        int idx = lookupSymbol($1.place, SCOPE_GLOBAL);
        if (idx == -1) {
            fprintf(stderr, "Semantic Error at line %d, col %d: undeclared array '%s'\n", line_num, col_num, $1.place);
            semantic_error = 1;
        } else {
            Symbol *s = getSymbol(idx);
            if (!s || !s->isArray) {
                fprintf(stderr, "Semantic Error at line %d, col %d: '%s' is not an array\n", line_num, col_num, $1.place);
                semantic_error = 1;
            }
        }
        char *t = newTemp();
        emit("%s = %s[%s]", t, $1.place, $3.place);
        $$.place = t;
    }
    ;

/* ========================== ACTUAL PARAMS ========================== */
ActualList:
    ActualList T_COMMA Expr
    | Expr
    ;

/* ============================ CONSTANTS ============================ */
Constant:
    T_INTEGER_CONST
    {
        char *t = newTemp();
        emit("%s = %d", t, $1);
        $$.place = t;
    }
    | T_DOUBLE_CONST
    {
        char *t = newTemp();
        emit("%s = %f", t, $1);
        $$.place = t;
    }
    | T_BOOL_CONST
    {
        char *t = newTemp();
        emit("%s = %d", t, $1);
        $$.place = t;
    }
    | T_STRING_CONST
    {
        char *t = newTemp();
        emit("%s = %s", t, $1);
        $$.place = t;
    }
    | T_NULL
    {
        char *t = newTemp();
        emit("%s = null", t);
        $$.place = t;
    }
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Syntax Error at line %d, column %d: %s\n", line_num, col_num, s);
}

int main(int argc, char **argv) {
    initSymbolTable();
    
    printf("=======================================================\n");
    printf("Three Address Code Generator with Short Circuit Evaluation\n");
    printf("=======================================================\n\n");

    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            fprintf(stderr, "Error: Cannot open file '%s'\n", argv[1]);
            fprintf(stderr, "Usage: %s [input_file]\n", argv[0]);
            return 1;
        }
        printf("Reading from file: %s\n\n", argv[1]);
    } else {
        yyin = stdin;
        printf("Reading from standard input...\n");
        printf("Enter statements (Press Ctrl+D when done):\n\n");
    }

    printf("Generated Three-Address Code:\n");
    printf("------------------------------\n");

    int result = yyparse();

    if (argc > 1 && yyin != stdin) {
        fclose(yyin);
    }

    if (result != 0 || semantic_error)
        return 1;
    
    /* Print the buffered code with resolved line numbers */
    printCode();

    printf("\n------------------------------\n");
    printf("Parsing completed successfully!");
    printf("\n------------------------------\n");

    return 0;
}
