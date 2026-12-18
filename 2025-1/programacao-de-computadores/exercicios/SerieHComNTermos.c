/*Calcule o valor de H com N termos*/

#include <stdio.h>
#include <stdlib.h>
#include <locale.h>

int main ()
{
    int n, cont;
    float H;
    setlocale (LC_ALL, "portuguese");
    do
    {
      printf ("Selecione o valor de N: ");
      scanf ("%i", &n);
    }
    while (n <= 0);

   H = 0;

    for (cont = 1; cont <= n; cont++)
    {
        H = H + 1.0/cont;
    }
    printf ("%.2f", H);

    return 0;



}
