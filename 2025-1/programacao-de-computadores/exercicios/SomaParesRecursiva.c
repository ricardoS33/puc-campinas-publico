#include <stdio.h>
#include <stdlib.h>
#include <locale.h>

int soma_pares (int x[], int tam)
{
    if (tam<0)
    {
        return 0;
    }
    else
    {
        if (x[tam]%2==0)
        {
            return x[tam]+soma_pares (x, tam-1);
        }
        else
        {
             return soma_pares (x, tam-1);
        }
    }
}



int main ()
{
    int x[5];
    setlocale (LC_ALL, "portuguese");

    printf ("Digite os elementos de X: ");

    for (int i=0; i<5; i++)
    {
        scanf ("%d", &x[i]);
    }

    printf ("A soma dos pares é %d\n", soma_pares (x, 4));

    system ("pause");
    return 0;
}
