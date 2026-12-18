/* Caixa: precisa de troco ou não? */

#include <stdlib.h>
#include <stdio.h>
#include <locale.h>


int main ()
{
    int x, y, z, um, dez, vinte, cinco;

    setlocale (LC_ALL, "portuguese");
    printf ("\nInsira o valor que o cliente terá que pagar: ");
    scanf ("%i", &x);
    printf ("\nAgora insira a quantia que ele entregou: ");
    scanf ("%i", &y);
    z = y - x;

    if (z <= 0)
    {
    printf ("\n\n\nEntão, sem troco para essa compra...\n\n\n");

    system ("pause");
    return 0;
    }
    printf ("\nO valor foi de %i e o cliente pagou %i, portanto o troco será de: %i, ok?", x, y, z);
    vinte = z / 20;
    z = z - vinte * 20;
    dez = z / 10;
    z = z - dez * 10;
    cinco = z / 5;
    z = z - cinco * 5;
    um = z;
    printf ("\n\t------------------------------------------------------- \n\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t");
    printf ("\n\tO número de notas de 20 reais será de : %i \n\tO número de notas de 10 reais será de : %i \n\tO número de notas de 5 reais será de : %i \n\tO número de notas de 1 real será de : %i \n\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t", vinte, dez, cinco, um);
    printf ("\n\t------------------------------------------------------- \n\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t\t");
    system ("pause");
    return 0;

}
