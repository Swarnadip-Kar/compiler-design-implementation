%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int yyparse();
extern FILE *yyin;
extern int line_num;
extern int col_num;

void yyerror(const char *s);

int var_decl_count = 0;
int fun_decl_count = 0;
int class_decl_count = 0;
int if_stmt_count = 0;
int while_stmt_count = 0;
int for_stmt_count = 0;
int do_while_count = 0;
int expr_count = 0;
int func_call_count = 0;
int main_found = 0;

%}

%union {
  char* str;       // for identifiers and type keywords
  int intval;      // for integer constants
  double dblval;   // for double constants
  int boolval;     // for boolean constants
}


%token <str> T_IDENTIFIER

%token <str> T_VOID T_INT T_DOUBLE T_BOOL T_STRING
%type <str> Type

%token <intval> T_INTEGER_CONST
%token <dblval> T_DOUBLE_CONST
%token <boolval> T_BOOL_CONST
%token <str> T_STRING_CONST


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

Program:
    DeclList
    { 
        printf("\n========== PARSING STATISTICS ==========\n");
        printf("Variable Declarations: %d\n", var_decl_count);
        printf("Function Declarations: %d\n", fun_decl_count);
        printf("Class Declarations: %d\n", class_decl_count);
        printf("If Statements: %d\n", if_stmt_count);
        printf("While Loops: %d\n", while_stmt_count);
        printf("Do-While Loops: %d\n", do_while_count);
        printf("For Loops: %d\n", for_stmt_count);
        printf("Expressions: %d\n", expr_count);
        printf("Function Calls: %d\n", func_call_count);

        if (main_found) {
            printf("Main Function Declared: true\n");
        } else {
            printf("Main Function Declared: false\n");
        }
        printf("========================================\n");
    }
    ;

DeclList: DeclList Decl | Decl ;
Decl: VarDecl | FunDecl | ClassDecl ;

Type:
    T_INT       { printf("  Line %d: [Type: int]\n", line_num); $$ = yylval.str; }
    | T_DOUBLE  { printf("  Line %d: [Type: double]\n", line_num); $$ = yylval.str; }
    | T_BOOL    { printf("  Line %d: [Type: bool]\n", line_num); $$ = yylval.str; }
    | T_STRING  { printf("  Line %d: [Type: string]\n", line_num); $$ = yylval.str; }
    | T_VOID    { printf("  Line %d: [Type: void]\n", line_num); $$ = yylval.str; }
    | T_IDENTIFIER { $$ = yylval.str; }
    ;


VarDecl:
    Type T_IDENTIFIER T_SEMICOLON
    { 
        var_decl_count++;
        printf("Line %d: Variable declaration\n-------------------------------------\n", line_num);
    }
    | T_IDENTIFIER T_NEWARRAY T_LPAREN T_INTEGER_CONST T_COMMA Type T_RPAREN T_SEMICOLON
    { 
        var_decl_count++;
        printf("Line %d: Array declaration (NewArray)\n-------------------------------------\n", line_num);
    }
    ;

FunDecl:
    Type T_IDENTIFIER T_LPAREN FormalList T_RPAREN StmtBlock
    { 
        fun_decl_count++;
        printf("Line %d: Function with parameters\n-------------------------------------\n", line_num);
    }
    | Type T_IDENTIFIER T_LPAREN T_RPAREN StmtBlock
    { 
        fun_decl_count++;
        if ($1 && $2 && (strcmp($1, "void") == 0)&&(strcmp($2, "main") == 0)) {
            main_found = 1;
            printf("Line %d: MAIN Function (no parameters)\n-------------------------------------\n", line_num);   
        }
        else
            printf("Line %d: Function (no parameters)\n-------------------------------------\n", line_num);
    }
    ;

FormalList:
    FormalList T_COMMA Type T_IDENTIFIER
    | Type T_IDENTIFIER
    ;

ClassDecl:
    T_CLASS T_IDENTIFIER T_LBRACE FieldList T_RBRACE
    { 
        class_decl_count++;
        printf("Line %d: Class declaration\n-------------------------------------\n", line_num);
    }
    | T_CLASS T_IDENTIFIER T_LBRACE T_RBRACE
    { 
        class_decl_count++;
        printf("Line %d: Empty class\n-------------------------------------\n", line_num);
    }
    ;

FieldList: FieldList Field | Field ;
Field: VarDecl | FunDecl ;

StmtBlock:
    T_LBRACE VarDeclList StmtList T_RBRACE
    | T_LBRACE StmtList T_RBRACE
    | T_LBRACE VarDeclList T_RBRACE
    | T_LBRACE T_RBRACE
    ;

VarDeclList: VarDeclList VarDecl | VarDecl ;
StmtList: StmtList Stmt | Stmt ;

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

IfStmt:
    T_IF T_LPAREN Expr T_RPAREN Stmt %prec T_IFX
    { 
        if_stmt_count++;
        printf("Line %d: If statement\n-------------------------------------\n", line_num);
    }
    | T_IF T_LPAREN Expr T_RPAREN Stmt T_ELSE Stmt
    { 
        if_stmt_count++;
        printf("Line %d: If-else statement\n-------------------------------------\n", line_num);
    }
    ;

WhileStmt:
    T_WHILE T_LPAREN Expr T_RPAREN Stmt
    { 
        while_stmt_count++;
        printf("Line %d: While loop\n-------------------------------------\n", line_num);
    }
    ;

DoWhileStmt:
    T_DO Stmt T_WHILE T_LPAREN Expr T_RPAREN T_SEMICOLON
    { 
        do_while_count++;
        printf("Line %d: Do-while loop\n-------------------------------------\n", line_num);
    }
    ;

ForStmt:
    T_FOR T_LPAREN ExprOpt T_SEMICOLON ExprOpt T_SEMICOLON ExprOpt T_RPAREN Stmt
    { 
        for_stmt_count++;
        printf("Line %d: For loop\n-------------------------------------\n", line_num);
    }
    ;

ExprOpt: Expr | ;

ReturnStmt:
    T_RETURN Expr T_SEMICOLON
    | T_RETURN T_SEMICOLON
    ;

BreakStmt:
    T_BREAK T_SEMICOLON
    ;

Expr:
    LValue T_ASSIGN Expr
    { expr_count++; }
    | Expr T_OR Expr
    { expr_count++; }
    | Expr T_AND Expr
    { expr_count++; }
    | Expr T_EQUAL Expr
    { expr_count++; }
    | Expr T_NOT_EQUAL Expr
    { expr_count++; }
    | Expr T_LESS Expr
    { expr_count++; }
    | Expr T_LESS_EQ Expr
    { expr_count++; }
    | Expr T_GREATER Expr
    { expr_count++; }
    | Expr T_GREATER_EQ Expr
    { expr_count++; }
    | Expr T_PLUS Expr
    { expr_count++; }
    | Expr T_MINUS Expr
    { expr_count++; }
    | Expr T_MULTIPLY Expr
    { expr_count++; }
    | Expr T_DIVIDE Expr
    { expr_count++; }
    | Expr T_MODULO Expr
    { expr_count++; }
    | T_NOT Expr
    { expr_count++; }
    | T_MINUS Expr %prec UMINUS
    { expr_count++; }
    | T_IDENTIFIER T_LPAREN ActualList T_RPAREN
    { func_call_count++; }
    | T_IDENTIFIER T_LPAREN T_RPAREN
    { func_call_count++; }
    | LValue T_DOT T_IDENTIFIER T_LPAREN ActualList T_RPAREN
    { func_call_count++; }
    | LValue T_DOT T_IDENTIFIER T_LPAREN T_RPAREN
    { func_call_count++; }
    | T_NEW T_IDENTIFIER T_LPAREN T_RPAREN
    { expr_count++; }
    | T_LPAREN Expr T_RPAREN
    | LValue
    | Constant
    | T_THIS
    ;

LValue:
    T_IDENTIFIER
    | LValue T_DOT T_IDENTIFIER
    | LValue T_LBRACKET Expr T_RBRACKET
    ;

ActualList:
    ActualList T_COMMA Expr
    | Expr
    ;

Constant:
    T_INTEGER_CONST
    | T_DOUBLE_CONST
    | T_BOOL_CONST
    | T_STRING_CONST
    | T_NULL
    ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Syntax Error at line %d, column %d: %s\n", 
            line_num, col_num, s);
}

int main(int argc, char **argv) {
    if (argc > 1) {
        FILE *input = fopen(argv[1], "r");
        if (!input) {
            fprintf(stderr, "Cannot open file: %s\n", argv[1]);
            return 1;
        }
        yyin = input;
    }

    printf("=====================================\n");
    printf("     SYNTAX ANALYSIS STARTED\n");
    printf("=====================================\n-------------------------------------\n");

    int result = yyparse();

    printf("\n=====================================\n");
    if (result == 0) {
        if (main_found) {
            printf("Syntax analysis completed successfully!\n");
        } else {
            printf("Error: No 'main' function defined in program.\n");
        }
    } else {
        printf("Syntax analysis failed with errors.\n");
    }
    printf("=====================================\n");

    if (argc > 1) {
        fclose(yyin);
    }

    return result;
}
