#ifndef ARVORE_H
#define ARVORE_H

#include <stdio.h>
#include <stdlib.h>

typedef struct NoArvore
{
    int id;
    int codigo_equip;
    int gravidade;
    struct NoArvore *esq;
    struct NoArvore *dir;
} NoArv;

typedef struct BaseArvore
{
    NoArv *raiz;
} Arv;

Arv *criar_arvore()
{
    Arv *a = (Arv*) malloc(sizeof(Arv));
    if (a == NULL)
    {
        return NULL;
    }
    a->raiz = NULL;
    return a;
}

int arvore_vazia(Arv *a)
{
    if (a == NULL || a->raiz == NULL)
    {
        return 1;
    }
    return 0;
}

void liberar_aux(NoArv *no)
{
    int flag = 1;
    if (no == NULL)
    {
        flag = 0;
    }
    if (flag == 1)
    {
        liberar_aux(no->esq);
        liberar_aux(no->dir);
        free(no);
    }
}

void liberar_arvore(Arv *a)
{
    int flag = 1;
    if (a == NULL)
    {
        flag = 0;
    }
    if (flag == 1)
    {
        liberar_aux(a->raiz);
        a->raiz = NULL;
        free(a);
    }
}

NoArv* criar_no(int id, int codigo_equip, int gravidade)
{
    NoArv *novo = (NoArv*) malloc(sizeof(NoArv));
    if (novo == NULL)
    {
        return NULL;
    }

    novo->id = id;
    novo->codigo_equip = codigo_equip;
    novo->gravidade = gravidade;

    novo->esq = NULL;
    novo->dir = NULL;
    return novo;
}

NoArv* inserir_aux(NoArv *no, int id, int codigo_equip, int gravidade, int *status)
{
    if (no == NULL)
    {
        NoArv *novo = criar_no(id, codigo_equip, gravidade);
        if (novo == NULL)
        {
            *status = -1;
        }
        else
        {
            *status = 1;
        }
        return novo;
    }

    if (id < no->id)
    {
        no->esq = inserir_aux(no->esq, id, codigo_equip, gravidade, status);
    }
    if (id > no->id)
    {
        no->dir = inserir_aux(no->dir, id, codigo_equip, gravidade, status);
    }
    if (id == no->id)
    {
        *status = 0;
    }

    return no;
}

void imprimir_incidente(NoArv *no)
{
    int flag = 1;
    if (no == NULL)
    {
        flag = 0;
    }
    if (flag == 1)
    {
        printf("  Incidente %02d | Equipamento: %d | Gravidade: %d - ",
               no->id,
               no->codigo_equip,
               no->gravidade);

        if (no->gravidade == 1)
        {
            printf("Baixa\n");
        }
        if (no->gravidade == 2)
        {
            printf("Media\n");
        }
        if (no->gravidade == 3)
        {
            printf("Alta\n");
        }
        if (no->gravidade < 1 || no->gravidade > 3)
        {
            printf("Invalida\n");
        }
    }
}

void listar_aux(NoArv *no)
{
    int flag = 1;
    if (no == NULL)
    {
        flag = 0;
    }
    if (flag == 1)
    {
        listar_aux(no->esq);
        imprimir_incidente(no);
        listar_aux(no->dir);
    }
}

NoArv* remover_aux(NoArv *no, int id, int *removido)
{
    if (no == NULL)
    {
        return NULL;
    }

    if (id < no->id)
    {
        no->esq = remover_aux(no->esq, id, removido);
        return no;
    }
    if (id > no->id)
    {
        no->dir = remover_aux(no->dir, id, removido);
        return no;
    }

    *removido = 1;

    if (no->esq == NULL && no->dir == NULL)
    {
        free(no);
        return NULL;
    }

    if (no->esq == NULL)
    {
        NoArv *filho = no->dir;
        free(no);
        return filho;
    }

    if (no->dir == NULL)
    {
        NoArv *filho = no->esq;
        free(no);
        return filho;
    }

    NoArv *sucessor = no->dir;
    while (sucessor->esq != NULL)
    {
        sucessor = sucessor->esq;
    }

    no->id = sucessor->id;
    no->codigo_equip = sucessor->codigo_equip;
    no->gravidade = sucessor->gravidade;

    int ignorado = 0;

    no->dir = remover_aux(no->dir, sucessor->id, &ignorado);

    return no;
}

NoArv* buscar_incidente_aux(NoArv *no, int id)
{
    if (no == NULL)
    {
        return NULL;
    }

    if (id == no->id)
    {
        return no;
    }
    if (id < no->id)
    {
        return buscar_incidente_aux(no->esq, id);
    }
    else
    {
        return buscar_incidente_aux(no->dir, id);
    }
}

NoArv* buscar_incidente(Arv *a, int id)
{
    if (a == NULL || a->raiz == NULL)
    {
        return NULL;
    }
    return buscar_incidente_aux(a->raiz, id);
}

int inserir_incidente(Arv *a, int id, int codigo_equip, int gravidade)
{
    if (a == NULL)
    {
        return -1;
    }
    int status = 0;
    a->raiz = inserir_aux(a->raiz, id, codigo_equip, gravidade, &status);
    return status;
}

void listar_incidentes(Arv *a)
{
    int flag = 1;
    if (arvore_vazia(a))
    {
        printf("\n  Nenhum incidente cadastrado no sistema.\n");
        flag = 0;
    }
    if (flag == 1)
    {
        listar_aux(a->raiz);
    }
}

int remover_incidente(Arv *a, int id)
{
    if (arvore_vazia(a))
    {
        return -1;
    }
    int removido = 0;
    a->raiz = remover_aux(a->raiz, id, &removido);
    return removido;
}

#endif
