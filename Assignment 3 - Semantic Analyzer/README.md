# CSL302: Compiler Design — Assignment 3

## Intermediate Code Generation (Three-Address Code)

This project extends the syntax analyzer from Assignment 2 into a **TAC (three-address code) generator**.
It still uses the Flex-based lexical analyzer and the Yacc (Bison) grammar from the previous assignment, but augments them with:

- A symbol table with basic semantic checks.
- Intermediate representation generation in the form of three-address code.
- Error reporting that distinguishes lexical, syntax, and semantic errors.

The tool takes a source program in the given object-oriented language and:

- If the program is valid, prints the generated three-address code for all statements inside the `main` function.
- If the program is invalid, reports meaningful error messages (with line and column numbers) and does **not** emit TAC.

---

## Team Members

- Swarnadip Kar (12342210)
- Snehal Suhane (12342100)

---

## Project Structure

12342210_12342100/
│── lexer.l                   # Lexical analyzer 
│── parser.y                  # Syntax analyzer
│── symbol.c                  # Symbol table implementation
│── symbol.h                  # Syntax table definitions
│── sample_input.txt          # Example input program
│── sample_error_input.txt    # Example input program to check error handling
│── Makefile                  # Makefile to build the project
│── README.md                 # This file

---

## How to Build and Run

0. Fast Compilation (using Makefile) - (Check requirements below)
  1. To compile and test on correct input file (sample_input.txt), run:
    ```
    make test
    ```
  2. 1. To compile and test on incorrect input file to test error handling(sample_error_input.txt), run:
    ```
    make testerror
    ```
  3. To clean generated files, run:
    ```
    make clean
    ```

### Manual Compilation

1. Requirements

- Flex
- Bison (Yacc)
- GCC or any C compiler

2. Compilation

Run the following commands in the project directory:

```
flex lexer.l
yacc -d parser.y
gcc lex.yy.c y.tab.c symbol.c -o tac_generator

```

3. Execution

Run the TAC generator on an input program:

```
./tac_generator sample_input.txt

```
If no file is specified, it will read from standard input.

The program prints the generated TAC for valid programs, else prints error messages with descriptions for invalid programs.

---

## Features Implemented:

The implementation supports all semantic and intermediate code generation requirements specified in the assignment.

1. Lexical Analysis

- Reuses the Flex-based lexer from Assignment 1.
- Correctly tokenizes identifiers, keywords, operators, literals, and array brackets.
- Tracks line numbers for accurate error reporting.

2. Syntax Analysis

- Reuses the grammar from Assignment 2 with extensions for TAC actions.
- Parses declarations, assignments, expressions, arrays, and control structures.
- Ensures that else is always matched with the nearest preceding if.

3. Symbol Table

- Implemented in symbol.c / symbol.h.
- Stores identifiers with their type, size, and scope.
- Supports array declarations and size tracking.
- Detects:
  - Use-before-declaration
  - Redeclaration errors
- Ensures correct type usage and array referencing.

4. Semantic Analysis

- Ensures all identifiers are declared before use.
- Prevents duplicate declarations within the same scope.
- Validates array indexing and expression operand types.
- Restricts the program to a single supported function (main).
- Follows the operator precedence rules of the C language.

5. Three Address Code (TAC) Generation

TAC is generated for all executable statements inside the main function.

The compiler produces TAC for:

- Arithmetic Expressions
  - Handles + - * / %
  - Generates temporary variables (t1, t2, …)
  - Respects operator precedence and associativity.

-  Relational & Logical Expressions
  - Supports <, <=, >, >=, ==, !=
  - Logical operators && and || are fully evaluated
    (i.e., no short-circuit evaluation).

- Assignments
  - Simple assignments: a = b + c
  - Array assignments: A[i] = x
  - TAC involving temporaries and computed indices.

- Array Operations
  - Array declarations with size.
  - TAC for array indexing using offset computation.
  - Generates correct address calculation for both A[i] reads and writes.

- Control Flow
Generates TAC using labels and jumps:
  - if
  - if-else (nearest-else rule respected)

Structure follows standard TAC patterns.

6. Error Reporting

The compiler reports and handles:
- Lexical errors (invalid tokens)
- Syntax errors with line numbers
- Semantic errors:
  - Undeclared identifiers
  - Redeclaration
  - Invalid array access
  - Unsupported constructs outside main

All errors include meaningful descriptions.

---
