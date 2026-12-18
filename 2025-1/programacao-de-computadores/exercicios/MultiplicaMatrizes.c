/* Multiplicação entre matrizes */

#include <stdlib.h>
#include <stdio.h>
#include <locale.h>
#define tam 3

int main ()
{
    int A[tam][tam], B[tam][tam], C[tam][tam], i = 0, j = 0;
    setlocale(LC_ALL, "portuguese");

    for (i = 0;i<tam;i++)
    {
        for (j = 0;j<tam;j++)
        {
            printf("Qual o valor da Matriz A[%d][%d]: ", i + 1, j + 1);
            scanf("%d", &A[i][j]);
        }
    }

    for (i = 0;i<tam;i++)
    {
        for (j=0;j<tam;j++)
        {
            printf("Qual o valor da Matriz B[%d][%d]: ", i + 1, j + 1);
            scanf("%d", &B[i][j]);
        }
    }

    printf("\nA Matriz A é: \n");
    for (i = 0; i<tam; i++)
    {
        for (j=0;j<tam;j++)
        {
            printf("\t%d", A[i][j]);
        }
        printf("\n");
    }

        printf("\nA Matriz B é: \n");
    for (i=0;i<tam;i++)
    {
        for (j=0;j<tam;j++)
        {
            printf("\t%d", B[i][j]);
        }
        printf("\n");
    }

    printf ("\nA multiplicação entre A e B resulta em C: \n");
       for (i=0;i<tam;i++)
    {
        for (j=0;j<tam;j++)
        {
              C[i][j]=A[i][0]*B[0][j]+A[i][1]*B[1][j]+A[i][2]*B[2][j];
              printf("\t%d", C[i][j]);
        }
        printf("\n");
    }


    return 0;

    }
