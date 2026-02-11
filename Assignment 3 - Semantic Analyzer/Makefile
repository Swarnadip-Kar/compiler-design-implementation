# Makefile for Three Address Code Generator
# Compiler: Three-Address Code Generator with Short Circuit Evaluation

CC = gcc
CFLAGS = -Wall -g
LEX = lex
YACC = yacc

# Test files
TEST_BASIC = sample_input.txt
TEST_COMPREHENSIVE = comprehensive_test.txt
TEST_ERRORS = error_test.txt
TEST_EDGE_CASES = edge_cases_test.txt

# Target executable
TARGET = tac_generator

# Source files
LEX_FILE = lexer.l
YACC_FILE = parser.y
SYMBOL_C = symbol.c
SYMBOL_H = symbol.h

# Generated files
LEX_OUT = lex.yy.c
YACC_OUT = y.tab.c
YACC_HEADER = y.tab.h

# Object files
OBJS = $(YACC_OUT:.c=.o) $(LEX_OUT:.c=.o) $(SYMBOL_C:.c=.o)

# Default target
all: $(TARGET)

# Build the target executable
$(TARGET): $(YACC_OUT) $(LEX_OUT) $(SYMBOL_C)
	$(CC) $(CFLAGS) -o $@ $(YACC_OUT) $(LEX_OUT) $(SYMBOL_C) -ll

# Generate parser from yacc file
$(YACC_OUT): $(YACC_FILE)
	$(YACC) -d $(YACC_FILE)

# Generate lexer from lex file
$(LEX_OUT): $(LEX_FILE)
	$(LEX) $(LEX_FILE)

# Run with test file
test: $(TARGET)
	@echo "\n=========================================="
	@echo "Running with sample_input.txt"
	@echo "==========================================\n"
	./$(TARGET) sample_input.txt


# Run with test file error
testerror: $(TARGET)
	@echo "\n=========================================="
	@echo "Running with sample_error_input.txt"
	@echo "==========================================\n"
	./$(TARGET) sample_error_input.txt

# Run interactively
run: $(TARGET)
	@echo "\n=========================================="
	@echo "Running in interactive mode"
	@echo "Enter your code (Ctrl+D to finish)"
	@echo "==========================================\n"
	./$(TARGET)

# Clean generated files
clean:
	 rm -f $(TARGET) $(LEX_OUT) $(YACC_OUT) $(YACC_HEADER) $(OBJS)
	 rm -f *.o y.output

# Clean and rebuild
rebuild: clean all

# Help message
help:
	@echo "Three Address Code Generator - Makefile"
	@echo ""
	@echo "Available targets:"
	@echo "  make          - Build the parser"
	@echo "  make test     - Run with test_cases.txt"
	@echo "  make run      - Run in interactive mode"
	@echo "  make clean    - Remove generated files"
	@echo "  make rebuild  - Clean and rebuild"
	@echo "  make help     - Show this message"
	@echo ""
	@echo "Usage:"
	@echo "  ./$(TARGET)                  - Read from stdin"
	@echo "  ./$(TARGET) <input_file>     - Read from file"

.PHONY: all test run clean rebuild help
