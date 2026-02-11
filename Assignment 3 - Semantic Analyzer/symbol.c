#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symbol.h"

static Symbol symtab[MAX_SYMBOLS];
static int symCount = 0;

void initSymbolTable(void) {
    symCount = 0;
}

/* Linear search from end so that later entries in same scope are found first. */
int lookupSymbol(const char *name, int scope) {
    int i;
    for (i = symCount - 1; i >= 0; --i) {
        if (symtab[i].scope == scope && strcmp(symtab[i].name, name) == 0) {
            return i;
        }
    }
    return -1;
}

Symbol *getSymbol(int idx) {
    if (idx < 0 || idx >= symCount) return NULL;
    return &symtab[idx];
}

int insertSymbol(const char *name,
                 const char *type,
                 int isArray,
                 int arraySize,
                 int scope,
                 int line,
                 int col) {
    if (symCount >= MAX_SYMBOLS) {
        fprintf(stderr,
                "Semantic Error at line %d, col %d: symbol table overflow\n",
                line, col);
        return -1;
    }

    /* no redeclaration in same scope */
    if (lookupSymbol(name, scope) != -1) {
        fprintf(stderr,
                "Semantic Error at line %d, col %d: redeclaration of '%s'\n",
                line, col, name);
        return -1;
    }

    symtab[symCount].name = strdup(name);
    symtab[symCount].type = strdup(type);
    symtab[symCount].isArray = isArray;
    symtab[symCount].arraySize = arraySize;
    symtab[symCount].scope = scope;

    return symCount++;
}
