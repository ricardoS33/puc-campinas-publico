/* Ano bissexto ou não*/

#include <stdlib.h>
#include <stdio.h>
#include <locale.h>

int main ()
{
    int ano;
    setlocale (LC_ALL, "portuguese");
    printf ("Insira o ano desejado: ");
    scanf ("%i", &ano);
    if ((ano % 4 == 0 && ano % 100 != 0) || (ano % 400 == 0))
    {
        printf ("O ano de %i é bissexto\n\n\n\t", ano);
    }
    else
    {
        printf ("O ano de %i não é bissexto\n\n\n\t", ano);
    }
    system ("pause");
    return 0;
}
