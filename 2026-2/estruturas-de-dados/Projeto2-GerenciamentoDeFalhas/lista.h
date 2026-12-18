#ifndef LISTA_H
#define LISTA_H

#include <stdio.h>
#include <stdlib.h>

typedef struct NoLista
{
    int id_incidente;
    struct NoLista *prox;
} NoLista;

int lista_buscar(NoLista *inicio, int id_incidente)
{
    NoLista *atual = inicio;

    while (atual != NULL)
    {
        if (atual->id_incidente == id_incidente)
        {
            return 1;
        }
        atual = atual->prox;
    }
    return 0;
}

NoLista* lista_inserir(NoLista *inicio, int id_incidente)
{
    NoLista *novo = (NoLista*) malloc(sizeof(NoLista));
    if (novo == NULL)
    {
        return inicio;
    }
    novo->id_incidente = id_incidente;
    novo->prox = NULL;

    if (inicio == NULL)
    {
        return novo;
    }

    NoLista *ultimo = inicio;
    while (ultimo->prox != NULL)
    {
        ultimo = ultimo->prox;
    }
    ultimo->prox = novo;
    return inicio;
}

NoLista* lista_remover(NoLista *inicio, int id_incidente, int *removido)
{
    NoLista *atual = inicio;
    NoLista *anterior = NULL;

    while (atual != NULL && atual->id_incidente != id_incidente)
    {
        anterior = atual;
        atual = atual->prox;
    }

    if (atual == NULL)
    {
        *removido = 0;
        return inicio;
    }

    if (anterior == NULL)
    {
        inicio = atual->prox;
    }
    else
    {
        anterior->prox = atual->prox;
    }
    free(atual);
    *removido = 1;
    return inicio;
}

void lista_imprimir_ids(NoLista *inicio)
{
    int flag = 1;
    if (inicio == NULL)
    {
        printf("(nenhum)");
        flag = 0;
    }
    if (flag == 1)
    {
        NoLista *atual = inicio;
        while (atual != NULL)
        {
            printf("%02d ", atual->id_incidente);
            atual = atual->prox;
        }
    }
}

void lista_liberar(NoLista *inicio)
{
    NoLista *atual = inicio;
    while (atual != NULL)
    {
        NoLista *proximo = atual->prox;
        free(atual);
        atual = proximo;
    }
}

#endif
