#ifndef LISTA_H_INCLUDED
#define LISTA_H_INCLUDED

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct
{
    int cod_solicita;
    char cod_equip[10];
    char nome[25];
    int prioridade;
    int periodo;
} Informacoes;

typedef struct no
{
    Informacoes info;
    struct no* prox;
} No;

typedef struct lista
{
    No* inicio;
} Lista;

Lista* CriaLista()
{
    Lista* aux = (Lista*)malloc(sizeof(Lista));
    aux->inicio = NULL;
    return aux;
}

No* Busca_Solicitacao(Lista* l, int codigo_buscado)
{
    No* aux = l->inicio;

    while (aux != NULL)
    {
        if (aux->info.cod_solicita == codigo_buscado)
        {
            return aux;
        }
        aux = aux->prox;
    }

    return NULL;
}

int Insere_Ordenado(Lista* l, Informacoes nova_info)
{
    No* novo = (No*)malloc(sizeof(No));
    novo->info = nova_info;
    novo->prox = NULL;

    No* ant = NULL;
    No* p = l->inicio;

    while (p != NULL && p->info.cod_solicita < nova_info.cod_solicita)
    {
        ant = p;
        p = p->prox;
    }

    if (ant == NULL)
    {
        novo->prox = l->inicio;
        l->inicio = novo;
    }
    else
    {
        novo->prox = p;
        ant->prox = novo;
    }

    printf("\t-> Solicitação %d cadastrada com sucesso!\n", nova_info.cod_solicita);
    return 1;
}

int Insere_Ordenado_Manutencao(Lista* l, Informacoes nova_info)
{
    No* novo = (No*)malloc(sizeof(No));
    novo->info = nova_info;
    novo->prox = NULL;

    No* anterior = NULL;
    No* p = l->inicio;

    while (p != NULL)
    {
        if (nova_info.prioridade < p->info.prioridade)
        {
            break;
        }
        if (nova_info.prioridade == p->info.prioridade)
        {
            if (nova_info.periodo < p->info.periodo)
            {
                break;
            }
            if (nova_info.periodo == p->info.periodo)
            {
                if (nova_info.cod_solicita < p->info.cod_solicita)
                {
                    break;
                }
            }
        }


        anterior = p;
        p = p->prox;
    }

    if (anterior == NULL)
    {
        novo->prox = l->inicio;
        l->inicio = novo;
    }
    else
    {
        novo->prox = p;
        anterior->prox = novo;
    }

    return 1;
}

void Remove_Solicitacao(Lista* l, int codigo_remover)
{
    No* p = l->inicio;
    No* ant = NULL;

    while (p != NULL && p->info.cod_solicita != codigo_remover)
    {
        ant = p;
        p = p->prox;
    }

    if (p == NULL)
    {
        printf("\t[!] Solicitação %d não encontrada para remoção.\n", codigo_remover);
        return;
    }

    if (ant == NULL)
    {
        l->inicio = p->prox;
    }
    else
    {
        ant->prox = p->prox;
    }

    free(p);
    printf("\t-> Solicitação %d removida com sucesso!\n", codigo_remover);
}

void ImprimeLista(Lista* l)
{
    No* aux = l->inicio;

    if (aux == NULL)
    {
        printf("\n\t[!] A lista está vazia.\n");
        return;
    }

    printf("\n\t====================================================================================================\n");
    printf("\t                                EQUIPAMENTOS AGUARDANDO MANUTENÇÃO                                  \n");
    printf("\t====================================================================================================\n");
    while (aux != NULL)
    {
        printf("\tSolicitação: %d | Equipamento: %s | Nome: %s | Prioridade: %d | Período: %d dias\n",
               aux->info.cod_solicita,
               aux->info.cod_equip,
               aux->info.nome,
               aux->info.prioridade,
               aux->info.periodo);

        aux = aux->prox;
    }
    printf("\t----------------------------------------------------------------------------------------------------\n");
}

void ImprimeSolicitacoes(Lista* l)
{
    No* aux = l->inicio;

    if (aux == NULL)
    {
        printf("\n\t[!] A lista está vazia.\n");
        return;
    }

    printf("\n\t------------------------------------------------------------\n");
    printf("\t      SOLICITAÇÕES DE EQUIPAMENTOS AGUARDANDO MANUTENÇÃO    \n");
    printf("\t------------------------------------------------------------\n");
    while (aux != NULL)
    {
        printf("\t\t-> Solicitação: %d\n", aux->info.cod_solicita);

        aux = aux->prox;
    }
    printf("\t------------------------------------------------------------\n");
}

void ImprimeConsulta(Lista* l, No* consulta)
{
    printf("\n\t----------------------------------------------------------------------------------------------------\n");
    printf("\tSolicitação: %d | Equipamento: %s | Nome: %s | Prioridade: %d | Período: %d dias\n",
           consulta->info.cod_solicita,
           consulta->info.cod_equip,
           consulta->info.nome,
           consulta->info.prioridade,
           consulta->info.periodo);
    printf("\t----------------------------------------------------------------------------------------------------\n");
}

void LiberaLista(Lista* l)
{
    No* p = l->inicio;
    while (p != NULL)
    {
        No* temp = p->prox;
        free(p);
        p = temp;
    }
    free(l);
}

#endif // LISTA_H_INCLUDED
