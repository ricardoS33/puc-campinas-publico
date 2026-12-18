#include <stdio.h>
#include <stdlib.h>
#include <locale.h>
#include <string.h>

int main ()
{
    char nome[101], ini[50], aux=1;
    setlocale (LC_ALL, "portuguese");

    printf ("Digite o nome que será analisado: ");
    fflush (stdin);
    gets (nome);

    for (int i=0;nome[i]!='\0';i++)
    {
        if (nome[i-1]==' ')
        {
            ini [aux] = nome[i];
            aux++;
        }
    }
    ini [0] = nome [0];
    strupr (ini);

    printf ("As iniciais de %s é %s\n", nome, ini);




    system ("pause");
    return 0;
}
