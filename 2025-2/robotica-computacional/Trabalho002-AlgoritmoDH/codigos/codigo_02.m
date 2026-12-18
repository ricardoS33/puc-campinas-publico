% ============================ % Denavit-Hartenberg em MATLAB % ============================

% Variáveis simbólicas D-H:
clear; clc; close all
syms d th a alpha

% Matriz de translação em x
Tx = [1 0 0 a
     0 1 0 0
     0 0 1 0
     0 0 0 1];

% Matriz de translação em z
Tz = [1 0 0 0
     0 1 0 0
     0 0 1 d
     0 0 0 1];

% Matriz de rotação em x
Rx =  [1	0	0	0
        0	cos(alpha) -sin(alpha) 0
        0	sin(alpha) cos(alpha) 0
        0	0	0	1];

% Matriz de rotação em z
Rz = [cos(th) -sin(th) 0 0
     sin(th) cos(th) 0 0
	0	0	1 0
	0	0	0 1];

% Matriz D-H:
A = simplify(Tz * Rz * Tx * Rx);

% Robô Planar 2DoF com junta prismática no punho.

%Tabela D-H:
% |=============================================|
%  | link i |    D   |  th   |    a    | alpha |
%  |        |        |       |         |       |
%  |    0   |   D1*  |   0   |    0    |  -90  |
%  |    1   |   D2*  |   0   |    0    |  -90  |
%  |    2   |   D3*  |   0   |    0    |  -90  |
%  |    3   |   D4*  |   0   |    0    |   0   |
% |=============================================|

% Variáveis simbólicas do robô
syms d1 d2 d3 d4 L1 L2 L3 real

% Primeira transformação D-H
A1 = subs(A , [d th a alpha] , [d1 0 0 -90]); % OS ASTERISTICOS NAO FORAM ACEITOS NA DECLARAÇÃO DAS VARIÁVEIS, ENTÃO FIZ SEM!

% Segunda transformação D-H
A2 = subs(A , [d th a alpha] , [d2 0 0 -90]);

% Terceira transformação D-H
A3 = subs(A , [d th a alpha] , [d3 0 0 -90]);

% Quarta transformação D-H
A4 = subs(A , [d th a alpha] , [d4 0 0 0]);

% Transformação D-H do frame {0} para o frame final:
T = simplify(A1 * A2 * A3 * A4);
pretty(T)
