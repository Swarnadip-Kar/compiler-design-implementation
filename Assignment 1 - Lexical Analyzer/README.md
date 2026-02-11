# CSL302: Compiler Design — Assignment 1  

## Lexical Analyzer

This lexical analyzer is implemented using Flex for a variant of an object-oriented programming language. It tokenizes source code according to the specified language rules and outputs detailed token information.

---

## Team Members:

- Swarnadip Kar (12342210)
- Snehal Suhane (12342100)

---

## Project Structure

12342210_12342100/
│── lexer.l           # lexical analyzer
│── sample_input.txt  # example input program
│── README.md         # this file

---

## How to Build and Run

1. Requirements

- Flex
- GCC or any C compiler

2. Compilation

Run the following commands in the project directory:

```
flex lexer.l
gcc lex.yy.c -o lexer

```

3. Execution

Run the analyzer with an input program:

```
./lexer sample_input.txt

```

---

## Features Implemented:

- Keywords: void, int, double, bool, string, extends, implements, for, while, ReadInteger, ReadLine, class, interface, if, else, return, null, this, break, New, NewArray, Print

- Identifiers: case-sensitive, max length 31, starting with a letter.

- Constants:
    - Boolean: true, false
    - Integer: decimal & hexadecimal (e.g., 42, 0x12aE)
    - Double: standard + scientific notation (e.g., 0.12, 12.E+2)
    - Strings: enclosed in " ", no multiline strings.

- Operators & Symbols: + - * / % \ < <= > >= = == != && || ! ; , . [] ()

- Comments:
    - Single-line: // ...
    - Multi-line: /* ... */ (non-nested).

- Whitespace: ignored except as a separator.

---
