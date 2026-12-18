#include <stdlib.h>
#include <stdio.h>
#include <locale.h>
#define tam 4

int main ()
{
    setlocale (LC_ALL, "portuguese");
    int A[tam][tam],B[tam][tam], i, j;

    printf ("\nQual os elementos da matriz:");
    for (i=0;i<tam;i++)
    {
        for(j=0;j<tam;j++)
        {
            printf ("A[%i][%i]:", i, j);
            scanf ("%i", &A[i][j]);
        }
    }

    //Transposta:
    printf("\nA transposta de A é: \n");
        for (i=0;i<tam;i++)
    {
        for (j=0;j<tam;j++)
        {
            B[j][i]=A[i][j];
        }
    }
        for (i=0;i<tam;i++)
        {
            {
             for (j=0;j<tam;j++)
             printf ("\t%i", B[i][j]);
             }
             printf ("\n");
        }

    return 0;


}
