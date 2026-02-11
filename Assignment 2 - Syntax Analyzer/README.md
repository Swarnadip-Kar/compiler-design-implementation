# CSL302: Compiler Design — Assignment 2 

## Syntax Analyzer

This syntax analyzer is implemented using Yacc (Bison) and reuses the Flex-based lexical analyzer from Assignment 1. It parses the same object-oriented language defined earlier, validating the syntactic structure of programs according to the given grammar.

The analyzer reports parsing progress, counts various constructs (like variable, function, and class declarations), and prints summary statistics after successful parsing.

---

## Team Members:

- Swarnadip Kar (12342210)
- Snehal Suhane (12342100)

---

## Project Structure

12342210_12342100/
│── lexer.l           # Lexical analyzer 
│── parser.y          # Syntax analyzer
│── sample_input.txt  # Example input program
│── README.md         # This file

---

## How to Build and Run

1. Requirements

- Flex
- Bison (Yacc)
- GCC or any C compiler

2. Compilation

Run the following commands in the project directory:

```
flex lexer.l
yacc -d parser.y
gcc lex.yy.c y.tab.c -o parser

```

3. Execution

Run the syntax analyzer on an input program:

```
./parser sample_input.txt

```
If no file is specified, it will read from standard input.

The program prints parsing statistics and a success message if the program is syntactically correct, else prints an error message with line and column number of error.

---

## Features Implemented:

The parser successfully recognizes all syntactic constructs defined in the language specification.

- Program Structure: The parser correctly handles programs consisting of a sequence of zero or more declarations.

- Lexical Analysis: All keywords, identifiers, constants, operators, and comments are correctly tokenized by the integrated Flex lexer as per the language specification.

- Variable Declarations: Supports both simple variable declarations (Type Identifier;) and the specified array declaration syntax (Identifier NewArray(N, Type);).

- Function Declarations: Correctly parses function definitions, including those with formal parameter lists and those with no parameters.

- Class Declarations: Parses class definitions containing zero or more fields, where each field can be a variable or function declaration.

- Operators and Precedence: All arithmetic (+, -, *, /, %), relational (<, <=, >, >=), equality (==, !=), and logical (&&, ||, !) operators are supported. The parser enforces the specified operator precedence hierarchy.

- Assignments: Recognizes assignment expressions with the structure Lvalue = EXP.

- Function & Method Calls: Parses both standard function calls (Identifier(...)) and method calls on objects (EXP.Identifier(...)).

- main Function: Enforces the presence of a main function with the signature void main() and no parameters.

- Object Creation: Supports object instantiation using the New(Identifier) syntax.

- Member & Array Access: Correctly parses member access (.) and array access ([...]).

- Statement Blocks: Enforces the rule that within a block ({...}), all variable declarations must appear before any other statements ({ VariableDecl* Stmt* }).

- Conditional Statements: Implements if and if-else statements.

- Looping Constructs: All specified loop types (while, do-while, for) are supported, including support for optional expressions.

- Other Statements: Correctly parses return statements and break statements.

---
