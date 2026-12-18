/* Struct em aula */

#include <stdlib.h>
#include <stdio.h>
#include <locale.h>
#include <string.h>
#define tam 3


 typedef struct cadastro
{
    int RA;
    char nome[50];
    float nota[2];
}aluno;



void aluno_maior_media (aluno alunos[], char nomeMaior[], int *RAdomaior, float *P1domaior, float *P2domaior)
{
    int i=0;
    float maiorMedia=0,mediaAtual=0;

    for (i=0;i<tam;i++)
    {
        mediaAtual = (alunos[i].nota[0] + alunos[i].nota[1]) / 2;
        if (mediaAtual > maiorMedia)
        {
            maiorMedia = mediaAtual;
            strcpy (nomeMaior, alunos[i].nome);
            *RAdomaior=alunos[i].RA;
            *P1domaior=alunos[i].nota[0];
            *P2domaior=alunos[i].nota[1];

        }
    }
}

void alunos_reprovados (aluno alunos[])
{
    int i=0, quant=0;
    printf ("\nOs reprovados são: \n");
    for (i=0;i<tam;i++)
    {
        if ((alunos[i].nota[0]+alunos[i].nota[1])/2 < 5)
            printf("%s\n", alunos[i].nome);
    }
}


int main ()
{
    setlocale (LC_ALL, "portuguese");
    int i=0,RAdomaior;
    float P1domaior,P2domaior;
    char nomeMaior[50];
    aluno alunos[tam];
    for (i=0;i<tam;i++)
    {
        printf ("Aluno número %d\n", i+1);
        printf ("Qual o aluno: ");
        fflush (stdin);
        gets (alunos[i].nome);
        printf ("Qual o RA do aluno: ");
        scanf ("%d", &alunos[i].RA);
        printf ("Qual a nota da P1 e da P2: ");
        scanf ("%f %f", &alunos[i].nota[0], &alunos[i].nota[1]);
    }

    aluno_maior_media (alunos, nomeMaior, &RAdomaior, &P1domaior, &P2domaior);
    printf("\n\nO aluno com maior média é o(a) %s\n", nomeMaior);
    printf ("O RA dele(a) é %d\n", RAdomaior);
    printf ("A nota da P1 dele(a) foi de %.2f\n", P1domaior);
    printf ("A nota da P2 dele(a) foi de %.2f\n", P2domaior);
    printf ("A média dele(a) foi de %.2f\n", (P1domaior+P2domaior)/2);

    alunos_reprovados (alunos);

    return 0;
}
