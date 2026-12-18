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
%  | link i |    D   |   th    |    a    | alpha |
%  |        |        |         |         |       |
%  |    0   |   D1   |   TH1*  |    0    |   0   |
%  |    1   |   0    |   TH2*  |    A1   |   0   |
%  |    2   |   0    |    0    |    A2   |   0   |
%  |    3   |   D2*  |    0    |    0    |   0   |
% |=============================================|

% Variáveis simbólicas do robô
syms d1 d2 th1 th2 a1 a2 L1 L2 L3 real

% Primeira transformação D-H
A1 = subs(A , [d th a alpha] , [d1 th1 0 0]);

% Segunda transformação D-H
A2 = subs(A , [d th a alpha] , [0 th2 a1 0]);

% Terceira transformação D-H
A3 = subs(A , [d th a alpha] , [0 0 a2 0]);

% Quarta transformação D-H
A4 = subs(A , [d th a alpha] , [d2 0 0 0]); % OS ASTERISTICOS NAO FORAM ACEITOS NA DECLARAÇÃO DAS VARIÁVEIS, ENTÃO FIZ SEM!

% Transformação D-H do frame {0} para o frame final:
T = simplify(A1 * A2 * A3 * A4);
pretty(T)
