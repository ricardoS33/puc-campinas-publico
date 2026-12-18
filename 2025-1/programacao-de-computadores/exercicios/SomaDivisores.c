#include <stdlib.h>
#include <stdio.h>
#include <locale.h>

void somadiv(int x, int *y)
{
    for (int i=1;i<=x;i++)
    {
        if (x%i==0)
        {
            *y = *y + i;
        }
    }
}

int main ()
{
    int x,res=0;
    setlocale (LC_ALL, "portuguese");

    do
    {
        printf ("digite um número inteiro não negativo: ");
        scanf ("%d", &x);
    }while (x<0);

    somadiv (x, &res);

    printf ("A soma dos divisores de %d é igual a %d\n", x, res);



    system ("pause");
    return 0;
}
