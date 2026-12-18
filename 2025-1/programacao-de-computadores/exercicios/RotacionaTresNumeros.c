//Faça uma função que faça a rotação de três números. Tais números precisam ser passados como
//parâmetros, por referência. Por exemplo, se a função receber os valores 5 8 e 9, nesta ordem, os valores de
//saída nessas variáveis serão 8, 9 e 5, respectivamente.

#include <stdlib.h>
#include <stdio.h>
#include <locale.h>

void rota (int *x, int *y, int *z)
{
    int aux;
    aux = *x;
    *x = *y;
    *y = *z;
    *z = aux;

    printf ("%d %d %d", *x, *y, *z);
}

int main ()
{
    int n1,n2,n3;
    setlocale (LC_ALL, "portuguese");

    printf ("digite 1o número: ");
    scanf ("%d", &n1);
    printf ("digite 2o número: ");
    scanf ("%d", &n2);
    printf ("digite 3o número: ");
    scanf ("%d", &n3);

    rota (&n1, &n2, &n3);

    printf ("\n");
    system ("pause");
    return 0;
}
