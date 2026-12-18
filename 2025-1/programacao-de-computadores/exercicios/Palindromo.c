#include <stdio.h>
#include <stdlib.h>
#include <locale.h>
#include <string.h>
#include <ctype.h>


int main ()
{
    char palavra[21];
    int sup, inf, flag=0, tam;
    setlocale (LC_ALL, "portuguese");

    printf ("Digite a palavra para analisar se ela é palíndroma: ");
    fflush (stdin);
    gets (palavra);

    tam = strlen (palavra); //comando para identificar o tamanho da string
    inf = 0;
    sup = tam - 1; //ignorar o 0 do primeiro

    while (inf < sup) //enquanto inf não chegar em sup, continua, se acontecer, o código par não é palindroma
    {
        if (palavra[inf] != palavra[sup])
        {
            flag = 1; //para pensar o contrário
            break; //para sair do while
        }
        inf++;
        sup--;
    }
    if (flag == 1)
    {
        printf ("Essa palavra não é palíndroma\n");
    }
    else
    {
        printf ("Essa palavra é palíndroma\n");
    }

    system ("pause");
    return 0;
}
