#include <stdio.h>
#include <stdlib.h>
#include <locale.h>
#include <string.h>
#include <ctype.h>
#include "lista.h"

void limpa_buffer()
{
    int c;
    while ((c = getchar()) != '\n' && c != EOF);
}

int ValidaPrioridade(int prioridade, int periodo)
{
    if (prioridade == 1 && (periodo >= 1 && periodo <= 7))
    {
        return 1;
    }
    if (prioridade == 2 && (periodo >= 1 && periodo <= 15))
    {
        return 1;
    }
    if (prioridade == 3 && (periodo >= 1 && periodo <= 20))
    {
        return 1;
    }

    return 0;
}

void Insercao(Lista* l)
{
    system("cls");
    Informacoes nova;

    printf("\t============================================================\n");
    printf("\t              INSERIR SOLICITAÇÃO DE MANUTENÇÃO             \n");
    printf("\t============================================================\n\n");

    do
    {
        printf("Digite o código da solicitação (exatos 4 dígitos numéricos) ou (0) para retornar ao menu: ");
        if (scanf("%d", &nova.cod_solicita) == 0)
        {
            limpa_buffer();
            nova.cod_solicita = -1;
        }

        if (nova.cod_solicita == 0)
        {
            return;
        }

         if (Busca_Solicitacao(l, nova.cod_solicita) != NULL)
        {
            system("cls");
            printf("\t[!] Erro: O código de solicitação %d já está cadastrado!\n\n", nova.cod_solicita);
            nova.cod_solicita = -1;
            continue;
        }

        if (nova.cod_solicita < 1000 || nova.cod_solicita > 9999)
        {
            system ("cls");
            printf("\t[!] Erro: O código deve conter exatamente 4 dígitos (1000 a 9999). Tente novamente.\n\n");
        }
    } while (nova.cod_solicita < 1000 || nova.cod_solicita > 9999);

    int flag;
    limpa_buffer();

    do
    {
        printf("\nDigite o código do equipamento (3 letras e 3 números): ");
        fgets(nova.cod_equip, sizeof(nova.cod_equip), stdin);
        nova.cod_equip[strcspn(nova.cod_equip, "\n")] = '\0';
        flag = 1;

        if (strlen(nova.cod_equip) != 6)
        {
            flag = 0;
            system ("cls");
            printf("\t[!] Erro: O código deve ter exatamente 6 caracteres!\n");
        }
        else
        {
            for (int i = 0; i < 3; i++)
            {
                if (isalpha(nova.cod_equip[i]) == 0)
                {
                    flag = 0;
                    system ("cls");
                    printf("\t[!] Erro: As três primeiras posições devem ser letras!\n");
                    break;
                }
            }
            for (int i = 3; i < 6; i++)
            {
                if (isdigit(nova.cod_equip[i]) == 0)
                {
                    flag = 0;
                    system ("cls");
                    printf("\t[!] Erro: As três últimas posições devem ser números!\n");
                    break;
                }
            }
        }
    } while (flag == 0);

    strupr(nova.cod_equip);

    do
    {
        printf("\nDigite o nome do produto: ");
        fgets(nova.nome, sizeof(nova.nome), stdin);
        nova.nome[strcspn(nova.nome, "\n")] = '\0';

        if (strlen(nova.nome) == 0)
        {
            limpa_buffer();
            system ("cls");
            printf("\t[!] Erro: Digite um nome válido.\n");
        }
        if (strlen(nova.nome) > 20)
        {
            limpa_buffer();
            system ("cls");
            printf("\t[!] Erro: O nome deve ter no máximo 20 caracteres.\n");
        }
    } while (strlen(nova.nome) == 0 || strlen(nova.nome) > 20);

    do
    {
        printf("\nDigite o período (em dias, de 1 a 20): ");
        if (scanf("%d", &nova.periodo) == 0)
        {
            system ("cls");
            printf("\t[!] Caractere inválido digitado, tente novamente.\n");
            limpa_buffer();
            nova.periodo = -1;
            continue;
        }

        if (nova.periodo < 1 || nova.periodo > 20)
        {
            system ("cls");
            printf("\t[!] Erro: O período deve ser entre 1 e 20 dias.\n");
        }
    } while (nova.periodo < 1 || nova.periodo > 20);

    do
    {
        printf("\n\t------------------------------------------------------------\n");
        printf("\t\t[1] Prioridade 1 ->\tSomente entre 1 e 7 dias\n");
        printf("\t\t[2] Prioridade 2 ->\tSomente entre 1 e 15 dias\n");
        printf("\t\t[3] Prioridade 3 ->\tSomente entre 1 e 20 dias\n");
        printf("\t------------------------------------------------------------\n");
        printf("Digite a Prioridade (entre 1 e 3): ");

        if (scanf("%d", &nova.prioridade) == 0)
        {
            limpa_buffer();
            nova.prioridade = 0;
        }

        if (ValidaPrioridade(nova.prioridade, nova.periodo) == 1)
        {
            break;
        }
        else
        {
            nova.prioridade = 0;
        }

        if (nova.prioridade < 1 || nova.prioridade > 3)
        {
            system ("cls");
            printf("\t[!] Erro: Prioridade inválida para o período escolhido. Tente novamente.\n");
        }
    } while (nova.prioridade < 1 || nova.prioridade > 3);

    printf("\n");
    Insere_Ordenado(l, nova);
}

void Remocao(Lista* l)
{
    system("cls");
    int cod_remover;
    No* remover = NULL;

    printf("\t============================================================\n");
    printf("\t              REMOVER SOLICITAÇÃO DE MANUTENÇÃO             \n");
    printf("\t============================================================\n\n");
    printf("Digite o código que deseja remover ou (0) para retornar ao menu:\n");

    do
    {
        ImprimeSolicitacoes(l);
        if (l->inicio == NULL)
        {
            return;
        }
        printf("\nCódigo: ");
        if (scanf("%d", &cod_remover) == 0)
        {
            limpa_buffer();
            cod_remover = -1;
        }
        if (cod_remover == 0)
        {
            return;
        }
        remover = Busca_Solicitacao(l, cod_remover);
        if (remover == NULL)
        {
            printf("\n\t[!] Erro: Solicitação não encontrada para remoção. Tente novamente.\n");
        }
    } while (remover == NULL);

    printf("\n");
    Remove_Solicitacao(l, cod_remover);
}

void Consultar(Lista* l)
{
    int cod_consultar;
    No* consulta = NULL;

    do
    {
        system("cls");
        printf("\t============================================================\n");
        printf("\t             CONSULTAR SOLICITAÇÃO DE MANUTENÇÃO            \n");
        printf("\t============================================================\n\n");
        printf("Digite o código que deseja consultar ou (0) para retornar ao menu:\n");
        ImprimeSolicitacoes(l);
        if (l->inicio == NULL)
        {
            return;
        }
        printf("\nDigite aqui: ");


        if (scanf("%d", &cod_consultar) == 0)
        {
            limpa_buffer();
            cod_consultar = -1;
        }

        if (cod_consultar == 0)
        {
            return;
        }
        consulta = Busca_Solicitacao(l, cod_consultar);

        if (consulta == NULL)
        {
            printf("\n\t[!] Erro: Solicitação não encontrada para consulta. Tente novamente.\n\n");
            system("pause");
        }
    } while (consulta == NULL);

    system("cls");
    ImprimeConsulta(l,consulta);
}

void Alterar(Lista* l)
{
    system("cls");
    int cod_alterar;
    int periodo_alterar;
    int prioridade_alterar;
    int opcao;
    No* altera = NULL;

    printf("\t============================================================\n");
    printf("\t              ALTERAR PRIORIDADE OU PERÍODO                 \n");
    printf("\t============================================================\n\n");
    printf("Qual código da solicitação deseja alterar ou (0) para retornar ao menu:\n");

    do
    {
        ImprimeSolicitacoes(l);
        if (l->inicio == NULL)
        {
            return;
        }
        printf("\nCódigo: ");

        if (scanf("%d", &cod_alterar) == 0)
        {
            limpa_buffer();
            cod_alterar = -1;
        }
        if (cod_alterar == 0)
        {
            return;
        }
        altera = Busca_Solicitacao(l, cod_alterar);

        if (altera == NULL)
        {
            printf("\n\t[!] Erro: Solicitação não encontrada para alteração. Tente novamente.\n");
        }
    } while (altera == NULL);

    printf("\n\t-> Solicitação encontrada!\n\tPeríodo atual: %d dias | Prioridade atual: %d\n", altera->info.periodo, altera->info.prioridade);

    do
    {
        printf("\n\tO que deseja alterar?\n");
        printf("\t[1] Alterar apenas o Período\n");
        printf("\t[2] Alterar apenas a Prioridade\n");
        printf("\t[3] Alterar Período e Prioridade\n");
        printf("\t[0] Cancelar e voltar ao menu\n");
        printf("\tOpção: ");

        if (scanf("%d", &opcao) == 0)
        {
            limpa_buffer();
            opcao = -1;
        }

        if (opcao == 0)
        {
            return;
        }

        if (opcao < 1 || opcao > 3)
        {
            printf("\t[!] Erro: Escolha uma opção válida (1, 2, 3 ou 0).\n");
        }
    } while (opcao < 1 || opcao > 3);

    if (opcao == 1)
    {
        prioridade_alterar = altera->info.prioridade;

        do
        {
            printf("\n\t------------------------------------------------------------\n");
            printf("\t\t[1] Prioridade 1 ->\tSomente entre 1 e 7 dias\n");
            printf("\t\t[2] Prioridade 2 ->\tSomente entre 1 e 15 dias\n");
            printf("\t\t[3] Prioridade 3 ->\tSomente entre 1 e 20 dias\n");
            printf("\t------------------------------------------------------------\n");
            printf("\nDigite o novo período compatível com a Prioridade atual (%d): ", prioridade_alterar);

            if (scanf("%d", &periodo_alterar) == 0)
            {
                printf("\t[!] Caractere inválido digitado, tente novamente.\n");
                limpa_buffer();
                periodo_alterar = -1;
                continue;
            }

            if (ValidaPrioridade(prioridade_alterar, periodo_alterar) == 1)
            {
                break;
            }
            else
            {
                periodo_alterar = -1;
                printf("\t[!] Erro: Período inválido para a Prioridade %d atual! Tente novamente.\n", prioridade_alterar);
            }
        } while (periodo_alterar < 1 || periodo_alterar > 20);

        altera->info.periodo = periodo_alterar;
    }

    if (opcao == 2)
    {
        periodo_alterar = altera->info.periodo;

        do
        {
            printf("\n\t------------------------------------------------------------\n");
            printf("\t\t[1] Prioridade 1 ->\tSomente entre 1 e 7 dias\n");
            printf("\t\t[2] Prioridade 2 ->\tSomente entre 1 e 15 dias\n");
            printf("\t\t[3] Prioridade 3 ->\tSomente entre 1 e 20 dias\n");
            printf("\t------------------------------------------------------------\n");
            printf("\nDigite a nova Prioridade (compatível com o período atual de %d dias): ", periodo_alterar);

            if (scanf("%d", &prioridade_alterar) == 0)
            {
                limpa_buffer();
                prioridade_alterar = 0;
            }

            if (ValidaPrioridade(prioridade_alterar, periodo_alterar) == 1)
            {
                break;
            }
            else
            {
                prioridade_alterar = 0;
            }

            if (prioridade_alterar < 1 || prioridade_alterar > 3)
            {
                printf("\t[!] Erro: Prioridade inválida para o período atual (%d dias). Tente novamente.\n", periodo_alterar);
            }
        } while (prioridade_alterar < 1 || prioridade_alterar > 3);

        altera->info.prioridade = prioridade_alterar;
    }

    if (opcao == 3)
    {
        do
        {
            printf("\nDigite o novo período (1 a 20 dias): ");

            if (scanf("%d", &periodo_alterar) == 0)
            {
                printf("\t[!] Caractere inválido digitado, tente novamente.\n");
                limpa_buffer();
                periodo_alterar = -1;
                continue;
            }

            if (periodo_alterar < 1 || periodo_alterar > 20)
            {
                printf("\t[!] Erro: O período deve ser entre 1 e 20 dias.\n");
            }
        } while (periodo_alterar < 1 || periodo_alterar > 20);

        do
        {
            printf("\n\t------------------------------------------------------------\n");
            printf("\t\t[1] Prioridade 1 ->\tSomente entre 1 e 7 dias\n");
            printf("\t\t[2] Prioridade 2 ->\tSomente entre 1 e 15 dias\n");
            printf("\t\t[3] Prioridade 3 ->\tSomente entre 1 e 20 dias\n");
            printf("\t------------------------------------------------------------\n");
            printf("\nDigite a Prioridade (entre 1 e 3): ");

            if (scanf("%d", &prioridade_alterar) == 0)
            {
                limpa_buffer();
                prioridade_alterar = 0;
            }

            if (ValidaPrioridade(prioridade_alterar, periodo_alterar) == 1)
            {
                break;
            }
            else
            {
                prioridade_alterar = 0;
            }

            if (prioridade_alterar < 1 || prioridade_alterar > 3)
            {
                printf("\t[!] Erro: Prioridade inválida para o período escolhido. Tente novamente.\n");
            }
        } while (prioridade_alterar < 1 || prioridade_alterar > 3);

        altera->info.periodo = periodo_alterar;
        altera->info.prioridade = prioridade_alterar;
    }

    printf("\n\n\t----------------- Resultado da Alteração -----------------\n");
    printf("\t\tNovo Período:\t\t%d dias\n", altera->info.periodo);
    printf("\t\tNova Prioridade:\t%d\n", altera->info.prioridade);
    printf("\t\tStatus:\t\t\tAlteração efetuada com sucesso!\n");
    printf("\t----------------------------------------------------------\n");
}

void Manutencao(Lista* l)
{
    Lista* L2 = CriaLista();
    No* aux = l->inicio;

    while (aux != NULL)
    {
        Insere_Ordenado_Manutencao(L2, aux->info);
        aux = aux->prox;
    }

    system("cls");
    ImprimeLista(L2);
    LiberaLista(L2);
}

int main()
{
    Lista* L = CriaLista();
    setlocale(LC_ALL, "portuguese");
    int opcao;

    do
    {
        system("cls");
        printf("\n\t============================================================\n");
        printf("\t       GERENCIADOR DE MANUTENÇÃO DE EQUIPAMENTOS            \n");
        printf("\t============================================================\n");
        printf("\t\t(1) ->\tInserir Solicitação\n\n");
        printf("\t\t(2) ->\tRemover Solicitação\n\n");
        printf("\t\t(3) ->\tConsultar Solicitação\n\n");
        printf("\t\t(4) ->\tAlterar Prioridade ou Período\n\n");
        printf("\t\t(5) ->\tExibir em Ordem para Manutenção\n\n");
        printf("\t\t(6) ->\tImprimir Todas as Solicitações\n\n");
        printf("\t\t(0) ->\tSair do Programa\n");
        printf("\t============================================================\n");
        printf("\n\tQual opção (0-6): ");

        if (scanf("%d", &opcao) == 0)
        {
            printf("\n\t[!] Caractere inválido digitado, tente novamente.\n\n");
            system("pause");
            limpa_buffer();
            opcao = -1;
            continue;
        }

        if (opcao > 6 || opcao < 0)
        {
            printf("\t[!] Erro, insira um valor entre 0 e 6! ");
            system("pause");
            continue;
        }

        switch (opcao)
        {
            case 1:
                Insercao(L);
                break;

            case 2:
                Remocao(L);
                break;

            case 3:
                Consultar(L);
                break;

            case 4:
                Alterar(L);
                break;

            case 5:
                Manutencao(L);
                break;

            case 6:
                system("cls");
                ImprimeLista(L);
                break;

            case 0:
                system("cls");
                printf("\n\tLiberando a memória e encerrando o programa...\n");
                LiberaLista(L);
                break;
        }

        if (opcao != 0)
        {
            printf("\n\n");
            system("pause");
            system("cls");
        }

    } while (opcao != 0);

    return 0;
}
