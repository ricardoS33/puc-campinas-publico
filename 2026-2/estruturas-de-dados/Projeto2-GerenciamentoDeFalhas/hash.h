#ifndef HASH_H
#define HASH_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "lista.h"

#define TAM_HASH 53

typedef struct NoEquip
{
    int codigo;
    char nome[11];
    NoLista *lista_incidentes;
    struct NoEquip *prox;
} NoEquip;

int hash_funcao(int codigo)
{
    return codigo % TAM_HASH;
}

void inicializar_hash(NoEquip *h[])
{
    int i;
    for (i = 0; i < TAM_HASH; i++)
    {
        h[i] = NULL;
    }
}

int hash_vazia(NoEquip *h[])
{
    int i;
    for (i = 0; i < TAM_HASH; i++)
    {
        if (h[i] != NULL)
        {
            return 0;
        }
    }
    return 1;
}

NoEquip* buscar_equipamento(NoEquip *h[], int codigo)
{
    NoEquip *atual = h[hash_funcao(codigo)];

    while (atual != NULL)
    {
        if (atual->codigo == codigo)
        {
            return atual;
        }
        atual = atual->prox;
    }
    return NULL;
}

int inserir_equipamento(NoEquip *h[], int codigo, char *nome)
{
    int pos = hash_funcao(codigo);
    NoEquip *atual = h[pos];
    NoEquip *ultimo = NULL;

    while (atual != NULL)
    {
        if (atual->codigo == codigo)
        {
            return 0;
        }
        ultimo = atual;
        atual = atual->prox;
    }

    NoEquip *novo = (NoEquip*) malloc(sizeof(NoEquip));
    if (novo == NULL)
    {
        return -1;
    }

    novo->codigo = codigo;

    strncpy(novo->nome, nome, 10);
    novo->nome[10] = '\0';
    novo->lista_incidentes = NULL;
    novo->prox = NULL;

    if (ultimo == NULL)
    {
        h[pos] = novo;
    }
    else
    {
        ultimo->prox = novo;
    }
    return 1;
}

int remover_equipamento(NoEquip *h[], int codigo)
{
    int pos = hash_funcao(codigo);
    NoEquip *atual = h[pos];
    NoEquip *anterior = NULL;

    while (atual != NULL && atual->codigo != codigo)
    {
        anterior = atual;
        atual = atual->prox;
    }
    if (atual == NULL)
    {
        return 0;
    }

    if (anterior == NULL)
    {
        h[pos] = atual->prox;
    }
    else
    {
        anterior->prox = atual->prox;
    }

    lista_liberar(atual->lista_incidentes);
    free(atual);
    return 1;
}

int associar_incidente(NoEquip *h[], int codigo, int id_incidente)
{
    NoEquip *equip = buscar_equipamento(h, codigo);
    if (equip == NULL)
    {
        return 0;
    }

    if (lista_buscar(equip->lista_incidentes, id_incidente) == 1)
    {
        return 0;
    }

    equip->lista_incidentes = lista_inserir(equip->lista_incidentes, id_incidente);

    return 1;
}

int desassociar_incidente(NoEquip *h[], int codigo, int id_incidente)
{
    NoEquip *equip = buscar_equipamento(h, codigo);
    if (equip == NULL)
    {
        return 0;
    }
    int removido = 0;
    equip->lista_incidentes = lista_remover(equip->lista_incidentes, id_incidente, &removido);
    return removido;
}

void imprimir_equipamento(NoEquip *equip)
{
    int flag = 1;
    if (equip == NULL)
    {
        flag = 0;
    }
    if (flag == 1)
    {
        printf("  Equipamento %d | Nome: %s | Incidentes: ", equip->codigo, equip->nome);
        lista_imprimir_ids(equip->lista_incidentes);
        printf("\n");
    }
}

void listar_equipamentos(NoEquip *h[])
{
    int i;
    for (i = 0; i < TAM_HASH; i++)
    {
        NoEquip *atual = h[i];
        while (atual != NULL)
        {
            printf("  Codigo: %d | Nome: %s\n", atual->codigo, atual->nome);
            atual = atual->prox;
        }
    }
}

void liberar_hash(NoEquip *h[])
{
    int i;
    for (i = 0; i < TAM_HASH; i++)
    {
        NoEquip *atual = h[i];
        while (atual != NULL)
        {
            NoEquip *proximo = atual->prox;

            lista_liberar(atual->lista_incidentes);
            free(atual);
            atual = proximo;
        }
        h[i] = NULL;
    }
}

#endif
