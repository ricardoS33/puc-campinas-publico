#include <stdio.h>
#include <stdlib.h>
#include <locale.h>
#define max 5
int main ()
{
    int M[max][max], i=0, j=0,aux=0;
    setlocale (LC_ALL, "portuguese");


    for (i=0;i<max;i++)
    {
        for (j=0;j<max;j++)
        {
            printf ("Digite o valor de M[%d][%d]: ", i+1, j+1);
            scanf ("%d", &M[i][j]);
        }
    }

        for (i=0;i<max;i++)
    {
        for (j=0;j<max;j++)
        {
            if (M[i][j]!=M[j][i])
            {
                aux=1;
                break;
            }
        }
        if (aux==1)
        {
            break;
        }
    }


    if (aux==0)
    {
        printf ("A matriz é simétrica");
    }
    else
    {
        printf ("\nA matriz não é simétrica");
    }

    printf ("\n");
    system ("pause");
    return 0;
}
