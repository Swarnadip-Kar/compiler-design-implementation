#ifndef SYMBOL_H
#define SYMBOL_H

#define MAX_SYMBOLS 1024

#define SCOPE_GLOBAL 0
#define SCOPE_MAIN   1

typedef struct {
    char *name;  
    char *type;  
    int  isArray; 
    int  arraySize;
    int  scope;
} Symbol;

void initSymbolTable(void);

/* Insert symbol; returns index on success, -1 on error (and prints message) */
int insertSymbol(const char *name,
                 const char *type,
                 int isArray,
                 int arraySize,
                 int scope,
                 int line,
                 int col);

/* Lookup symbol in a given scope; returns index or -1 */
int lookupSymbol(const char *name, int scope);

/* Get pointer to symbol by index; NULL if invalid index */
Symbol *getSymbol(int index);

#endif 
