#include <stdio.h>
#include <stdlib.h>
#include <locale.h>
#define max 20
int main ()
{
    int Y[max], x, i=0, aux=0;
    setlocale (LC_ALL, "portuguese");

    for (i=0;i<max;i++)
    {
        printf ("Digite o valor de Y[%d]: ", i+1);
        scanf ("%d", &Y[i]);
    }

    printf ("Digite o valor de X: ");
    scanf ("%d", &x);

    for (i=0;i<max;i++)
    {
        if (Y[i] == x)
        {
            printf ("\nO valor %d foi encontrado na posição %d", x, i+1);
            aux++;
        }
    }

    if (aux == 0)
    {
        printf ("O valor de x não foi encontrado!!!!!!");
    }


    printf ("\n");
    system ("pause");
    return 0;
}
