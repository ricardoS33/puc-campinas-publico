#include <stdio.h>
#include <stdlib.h>
#include <locale.h>
#include <string.h>
#include "arvore.h"
#include "lista.h"
#include "hash.h"

void limpa_buffer()
{
    int c;
    while ((c = getchar()) != '\n' && c != EOF);
}

void CadastrarEquipamento(NoEquip *h[])
{
    system("cls");
    int codigo;
    char nome[15];
    int resultado;
    int continuar = 1;

    printf("\t============================================================\n");
    printf("\t                  CADASTRAR EQUIPAMENTO                     \n");
    printf("\t============================================================\n\n");

    do
    {
        printf("Digite o codigo do equipamento (exatos 4 digitos numericos) ou (0) para retornar ao menu: ");

        if (scanf("%d", &codigo) == 0)
        {
            limpa_buffer();
            codigo = -1;
        }

        if (codigo == 0)
        {
            continuar = 0;
        }

        if (continuar == 1 && (codigo < 1000 || codigo > 9999))
        {
            system("cls");
            printf("\t[!] Erro: O codigo deve conter exatamente 4 digitos (1000 a 9999). Tente novamente.\n\n");
        }

        if (codigo >= 1000 && codigo <= 9999 && buscar_equipamento(h, codigo) != NULL)
        {
            system("cls");
            printf("\t[!] Erro: O codigo de equipamento %d ja esta cadastrado!\n\n", codigo);
            codigo = -1;
        }
    } while (continuar == 1 && (codigo < 1000 || codigo > 9999));

    if (continuar == 1)
    {
        limpa_buffer();

        do
        {
            printf("\nDigite o nome (apelido) do equipamento (maximo 10 caracteres): ");

            fgets(nome, sizeof(nome), stdin);

            if (strchr(nome, '\n') == NULL)
            {
                limpa_buffer();
            }
            nome[strcspn(nome, "\n")] = '\0';

            if (strlen(nome) == 0)
            {
                system("cls");
                printf("\t[!] Erro: Digite um nome valido.\n");
            }
            if (strlen(nome) > 10)
            {
                system("cls");
                printf("\t[!] Erro: O nome deve ter no maximo 10 caracteres.\n");
            }
        } while (strlen(nome) == 0 || strlen(nome) > 10);
        strupr(nome);

        resultado = inserir_equipamento(h, codigo, nome);

        printf("\n");
        if (resultado == 1)
        {
            printf("\t-> Equipamento %d (%s) cadastrado com sucesso!\n", codigo, nome);
        }
        else
        {
            printf("\t[!] Erro: Nao foi possivel cadastrar o equipamento %d.\n", codigo);
        }
    }
}

void RegistrarIncidente(NoEquip *h[], Arv* a)
{
    int id_incidente;
    int flag;
    int continuar = 1;
    system("cls");

    if (hash_vazia(h))
    {
        printf("\n\t[!] Nenhum equipamento cadastrado. Cadastre um equipamento primeiro (opcao 1).");
        continuar = 0;
    }

    if (continuar == 1)
    {


     if (arvore_vazia(a) == 1)
    {
        printf("\t EQUIPAMENTOS CADASTRADOS \n\n");
        listar_equipamentos(h);
    }
    else
    {
        printf("\t INCIDENTES CADASTRADOS \n\n");
        listar_incidentes(a);
    }
    printf("\n");

        do
        {
            flag = 1;
            printf("\n\nDigite o ID do incidente (2 digitos) ou (0) para retornar ao menu: ");

            if (scanf("%d", &id_incidente) != 1)
            {
                printf("Digite somente numeros!\n\n");
                limpa_buffer();
                flag = 0;
                continue;
            }

            if (id_incidente == 0)
            {
                continuar = 0;
                continue;
            }

            if (id_incidente < 10 || id_incidente > 99)
            {
                printf("O numero deve ter somente 2 digitos!\n\n");
                flag = 0;
                continue;
            }

            if (buscar_incidente(a, id_incidente) != NULL)
            {
                printf("Este ID de incidente ja esta cadastrado! Tente outro.\n\n");
                flag = 0;
                continue;
            }
        } while (flag == 0);
    }

    if (continuar == 1)
    {
        int codigo_equip;

        do
        {
            printf("Digite o codigo do equipamento relacionado ao incidente: ");
            flag = 1;

            if (scanf("%d", &codigo_equip) != 1)
            {
                printf("Digite somente numeros!\n\n");
                limpa_buffer();
                flag = 0;
                continue;
            }

            if (codigo_equip < 1000 || codigo_equip > 9999)
            {
                printf("O codigo deve conter 4 digitos!\n\n");
                flag = 0;
                continue;
            }

            if (buscar_equipamento(h, codigo_equip) == NULL)
            {
                printf("Codigo nao cadastrado. Tente novamente!\n\n");
                flag = 0;
                continue;
            }
        } while (flag == 0);

        int gravidade;
        do
        {
            flag = 1;
            printf("Selecione o nivel de gravidade do incidente: ");
            printf("\n\n 1 - Baixa \n 2 - Media \n 3 - Alta \n\n");

            if (scanf("%d", &gravidade) != 1)
            {
                printf("Digite somente numeros! \n\n");
                limpa_buffer();
                flag = 0;
                continue;
            }

            if (gravidade < 1 || gravidade > 3)
            {
                printf("Selecione uma opcao valida (1 a 3). \n\n");
                flag = 0;
                continue;
            }
            flag = 1;
        } while (flag == 0);

        int resultado = inserir_incidente(a, id_incidente, codigo_equip, gravidade);
        if (resultado == 1)
        {
            int assoc = associar_incidente(h, codigo_equip, id_incidente);

            if (assoc == 1)
            {
                printf("\nIncidente %02d cadastrado e associado ao equipamento %d com sucesso!\n", id_incidente, codigo_equip);
            }
            else
            {
                remover_incidente(a, id_incidente);
                printf("\nErro ao associar o incidente ao equipamento. Cadastro cancelado.\n");
            }
        }
        else
        {
            printf("\nErro ao cadastrar incidente.\n");
        }
    }
}

void ConsultarEquipamento(NoEquip *h[], Arv *a)
{
    system("cls");

    int codigo_equip, flag = 1;
    int continuar = 1;

    if (hash_vazia(h))
    {
        printf("\n\t[!] Nenhum equipamento cadastrado para consultar.");
        continuar = 0;
    }

    if (continuar == 1)
    {
        printf("\t EQUIPAMENTOS CADASTRADOS \n\n");
        listar_equipamentos(h);
        printf("\n");

        do
        {
            flag = 1;
            printf("Digite o codigo do equipamento para consulta ou (0) para retornar ao menu: ");

            if (scanf("%d", &codigo_equip) != 1)
            {
                printf("Digite somente numeros!\n\n");
                limpa_buffer();
                flag = 0;
                continue;
            }

            if (codigo_equip == 0)
            {
                continuar = 0;
                continue;
            }

            if (codigo_equip < 1000 || codigo_equip > 9999)
            {
                printf("O codigo deve conter 4 digitos!\n\n");
                flag = 0;
                continue;
            }

            if (buscar_equipamento(h, codigo_equip) == NULL)
            {
                printf("Codigo nao cadastrado. Tente novamente!\n\n");
                flag = 0;
                continue;
            }
        } while (flag == 0);
    }

    if (continuar == 1)
    {
        NoEquip *equipamento = buscar_equipamento(h, codigo_equip);
        if (equipamento == NULL)
        {
            printf("Equipamento nao cadastrado!");
        }
        else
        {
            printf("\n============================================================\n");
            printf("  Equipamento %d | Nome: %s\n", equipamento->codigo, equipamento->nome);
            printf("============================================================\n");
            printf("  Incidentes vinculados:\n");

            NoLista *atual = equipamento->lista_incidentes;
            if (atual == NULL)
            {
                printf("  -> Nenhum incidente vinculado a este equipamento.\n");
            }
            else
            {
                while (atual != NULL)
                {
                    NoArv *incidente = buscar_incidente(a, atual->id_incidente);
                    if (incidente != NULL)
                    {
                        imprimir_incidente(incidente);
                    }
                    atual = atual->prox;
                }
            }
        }
    }
}

void ListarTodosIncidentes(Arv *a)
{
    system("cls");

    if (arvore_vazia(a))
    {
        printf("\n\t[!] Nenhum incidente cadastrado para listar.");
    }
    else
    {
        printf("\t LISTA DE TODOS OS INCIDENTES \n\n");
        listar_incidentes(a);
    }
}

void ExcluirIncidente(NoEquip *h[], Arv *a)
{
    system("cls");

    int flag, id_incidente;
    int continuar = 1;

    if (arvore_vazia(a))
    {
        printf("\n\t[!] Nenhum incidente cadastrado para excluir.");
        continuar = 0;
    }

    if (continuar == 1)
    {
        printf("\t INCIDENTES CADASTRADOS \n\n");
        listar_incidentes(a);
        printf("\n");

        do
        {
            flag = 1;
            printf("Digite o ID do incidente que deseja excluir ou (0) para retornar ao menu: ");

            if (scanf("%d", &id_incidente) != 1)
            {
                printf("Digite somente numeros!\n\n");
                limpa_buffer();
                flag = 0;
                continue;
            }

            if (id_incidente == 0)
            {
                continuar = 0;
                continue;
            }

            if (id_incidente < 10 || id_incidente > 99)
            {
                printf("O numero deve ter somente 2 digitos!\n\n");
                flag = 0;
            }
        } while (flag == 0);
    }

    if (continuar == 1)
    {
        NoArv *incidente = buscar_incidente(a, id_incidente);
        int codigo_equip = (incidente != NULL) ? incidente->codigo_equip : -1;

        int resultado = remover_incidente(a, id_incidente);

        if (resultado == -1)
        {
            printf("A arvore esta vazia, nao ha incidentes cadastrados!");
        }
        if (resultado == 0)
        {
            printf("Nao ha incidente com esse ID cadastrado!");
        }
        if (resultado == 1)
        {
            desassociar_incidente(h, codigo_equip, id_incidente);
            printf("Incidente removido com sucesso!");
        }
    }
}

void ExcluirEquipamento(NoEquip *h[], Arv *a)
{
    system("cls");

    int codigo_equip, flag;
    int continuar = 1;

    if (hash_vazia(h))
    {
        printf("\n\t[!] Nenhum equipamento cadastrado para excluir.");
        continuar = 0;
    }

    if (continuar == 1)
    {
        printf("\t EQUIPAMENTOS CADASTRADOS \n\n");
        listar_equipamentos(h);
        printf("\n\t[!] Atencao: os incidentes do equipamento escolhido tambem serao excluidos.\n\n");

        do
        {
            flag = 1;
            printf("Digite o codigo do equipamento que deseja excluir ou (0) para retornar ao menu: ");

            if (scanf("%d", &codigo_equip) != 1)
            {
                printf("Digite somente numeros!\n\n");
                limpa_buffer();
                flag = 0;
                continue;
            }

            if (codigo_equip == 0)
            {
                continuar = 0;
                continue;
            }

            if (codigo_equip < 1000 || codigo_equip > 9999)
            {
                printf("O codigo deve conter 4 digitos!\n\n");
                flag = 0;
                continue;
            }
        } while (flag == 0);
    }

    if (continuar == 1)
    {
        NoEquip *equipamento = buscar_equipamento(h, codigo_equip);
        if (equipamento == NULL)
        {
            printf("Nao ha equipamento com esse codigo cadastrado!");
        }
        else
        {
            int qtd_removidos = 0;
            NoLista *atual = equipamento->lista_incidentes;
            while (atual != NULL)
            {
                if (remover_incidente(a, atual->id_incidente) == 1)
                {
                    qtd_removidos++;
                }
                atual = atual->prox;
            }

            remover_equipamento(h, codigo_equip);

            printf("Equipamento %d excluido com sucesso! (%d incidente(s) removido(s) junto)", codigo_equip, qtd_removidos);
        }
    }
}

int main()
{
    NoEquip *tabela_hash[TAM_HASH];
    inicializar_hash(tabela_hash);

    Arv *arvore = criar_arvore();

    setlocale(LC_ALL, "portuguese");
    int opcao;

    if (arvore == NULL)
    {
        printf("\n\t[!] Erro: Memoria insuficiente para iniciar o sistema.\n");
        liberar_hash(tabela_hash);
        return 1;
    }

    do
    {
        system("cls");
        printf("\n\t============================================================\n");
        printf("\t     GERENCIADOR DE FALHAS EM EQUIPAMENTOS COMPUTACIONAIS   \n");
        printf("\t============================================================\n\n");
        printf("\t\t(1) ->\tCadastrar Equipamento\n\n");
        printf("\t\t(2) ->\tRegistrar Incidente\n\n");
        printf("\t\t(3) ->\tConsultar Equipamento e Incidentes\n\n");
        printf("\t\t(4) ->\tListar todos os Incidentes\n\n");
        printf("\t\t(5) ->\tExcluir um Incidente\n\n");
        printf("\t\t(6) ->\tExcluir um Equipamento\n\n");
        printf("\t\t(7) ->\tEncerrar Programa\n");
        printf("\n\t============================================================\n");
        printf("\n\tQual opcao (1-7): ");

        if (scanf("%d", &opcao) == 0)
        {
            printf("\n\t[!] Caractere invalido digitado, tente novamente.\n\n");
            system("pause");
            limpa_buffer();
            opcao = -1;
            continue;
        }

        if (opcao > 7 || opcao < 1)
        {
            printf("\t[!] Erro, insira um valor entre 1 e 7! ");
            system("pause");
            continue;
        }

        switch (opcao)
        {
        case 1:
            CadastrarEquipamento(tabela_hash);
            break;

        case 2:
            RegistrarIncidente(tabela_hash, arvore);
            break;

        case 3:
            ConsultarEquipamento(tabela_hash, arvore);
            break;

        case 4:
            ListarTodosIncidentes(arvore);
            break;

        case 5:
            ExcluirIncidente(tabela_hash, arvore);
            break;

        case 6:
            ExcluirEquipamento(tabela_hash, arvore);
            break;

        case 7:
            system("cls");
            printf("\n\tLiberando a memoria e encerrando o programa...\n");

            liberar_arvore(arvore);
            liberar_hash(tabela_hash);
            break;
        }

        if (opcao != 7)
        {
            printf("\n\n");
            system("pause");
            system("cls");
        }
    } while (opcao != 7);

    return 0;
}
