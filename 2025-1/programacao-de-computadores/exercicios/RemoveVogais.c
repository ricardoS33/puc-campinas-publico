#include <stdio.h>
#include <stdlib.h>
#include <locale.h>
#include <ctype.h>


int main ()
{
    char texto[11], vogais[6]={'a', 'e', 'i', 'o', 'u'}, novo[11];
    int aux=0, flag;
    setlocale (LC_ALL, "portuguese");

    printf ("Digite o texto: ");
    fflush (stdin);
    gets (texto);

    for (int i=0;texto[i]!= '\0';i++)
    {
        flag=0; //O flag é reiniciado aqui
        for (int j=0; vogais[j]!='\0';j++)
        {
            if (tolower(texto[i]) == vogais [j])
            {
                flag = 1; //Achou uma vogal, logo marca com o break; para sair do 2o for
                break;
            }
        }
        if (flag != 1)
        {
            novo[aux]=texto[i];
            aux++;
        }
    }

    novo[aux] = '\0'; //termina de montar com o último aux, é importante...

    printf ("A nova frase sem vogais é %s\n", novo);


    system ("pause");
    return 0;
}
