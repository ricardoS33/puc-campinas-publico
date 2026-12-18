%-- Configuração Inicial do Ambiente
clear;       % Apaga variáveis existentes.
close all;   % Fecha todas as figuras.
clc;         % Limpa o terminal.

%-- Carga de Pacote para Cálculo Simbólico
pkg load symbolic;

%-- Declaração de Variáveis Simbólicas
syms s_dx s_dy s_dz len_L1 len_L2 len_L3 s_d s_th s_a s_alpha real; % Parâmetros D-H genéricos.
syms p_d1 p_d2 p_d3 p_d4 j_t1 j_t2 j_t3 p_a1 p_alpha1 p_alpha2 real; % Variáveis das juntas.

one = sym(1); zero = sym(0); % Define 1 e 0 como entidades simbólicas.
deg_rad_h = @(d) sym(d) * sym(pi) / sym(180);  % Handler para conversão angular.

%-- Matrizes de Transformação Fundamentais
Tx = [ one zero zero s_a;
       zero one zero zero;
       zero zero one zero;
       zero zero zero one];
       % Matriz de translação homogênea em X.
Tz = [ one zero zero zero;
       zero one zero zero;
       zero zero one s_d;
       zero zero zero one];
       % Matriz de translação homogênea em Z.
Rx = [ one zero zero zero;
       zero cos(s_alpha) -sin(s_alpha) zero;
       zero sin(s_alpha) cos(s_alpha) zero;
       zero zero zero one];
       % Matriz de rotação homogênea em X.
Rz = [ cos(s_th) -sin(s_th) zero zero;
       sin(s_th) cos(s_th) zero zero;
       zero zero one zero;
       zero zero zero one];
       % Matriz de rotação homogênea em Z.
A = simplify(Tz * Rz * Tx * Rx); % Implementação da convenção de Denavit-Hartenberg.

% Cinemática de um robô Esférico (RRP).
% Tabela D-H:
%| link i | d  | th | a | alpha |
%|--------|----|----|---|-------|
%|   1    | d1 | th1*| 0 | -90  |
%|   2    | 0  | 90 | 0 |  90  |
%|   3    | d3 | th3*| 0 |  0   |
%|   4    | d4*| 0  | 0 |  0   |

%-- Cálculo das Transformações por Segmento
A1 = subs(A , [s_d s_th s_a s_alpha] , [p_d1 j_t1 zero p_alpha1]);
A2 = subs(A , [s_d s_th s_a s_alpha] , [zero j_t2 zero p_alpha2]); % Elo corretivo de orientação.
A3 = subs(A , [s_d s_th s_a s_alpha] , [p_d3 j_t3 zero zero]);
A4 = subs(A , [s_d s_th s_a s_alpha] , [p_d4 zero zero zero]);

%-- Matriz de Transformação Composta
T = simplify(A1 * A2 * A3 * A4);
pretty(T)

%-- Atribuição de Valores Numéricos
num_d1 = sym('1');
num_t1 = deg_rad_h(0);
num_alpha1 = deg_rad_h(-90);
num_t2 = deg_rad_h(90);
num_alpha2 = deg_rad_h(90);
num_d3 = sym('1');
num_t3 = deg_rad_h(0);
num_d4 = sym('1');

%-- Substituição Simbólica e Conversão Numérica
% A função 'double' converte a matriz simbólica para uma matriz numérica de dupla precisão,
% essencial para plotagem e cálculos numéricos.
A1_val = double(subs(A1, [p_d1 j_t1 p_alpha1], [num_d1 num_t1 num_alpha1]));
A2_val = double(subs(A2, [j_t2 p_alpha2], [num_t2 num_alpha2]));
A3_val = double(subs(A3, [p_d3 j_t3], [num_d3 num_t3]));
A4_val = double(subs(A4, [p_d4], [num_d4]));

%-- Cálculo das Poses dos Referenciais
F0 = eye(4);
F1 = F0 * A1_val;
F2 = F1 * A2_val;
F3 = F2 * A3_val;
F4 = F3 * A4_val;

%-- Configuração da Plotagem
figure(1); clf;
axis equal; grid on; view(3);
xlabel('x'); ylabel('y'); zlabel('z'); hold on;

%-- Parâmetros Visuais
viz_scale = 0.17;
viz_marker = 5;

%-- Plot do Referencial {0}
plot3(F0(1,4), F0(2,4), F0(3,4), 'om', 'linewidth', 2, 'markersize', viz_marker);
plot3([F0(1,4) F0(1,4)+viz_scale*F0(1,1)], [F0(2,4) F0(2,4)+viz_scale*F0(2,1)], [F0(3,4) F0(3,4)+viz_scale*F0(3,1)], 'b', 'linewidth', 2);
text( F0(1,4)+viz_scale*F0(1,1), F0(2,4)+viz_scale*F0(2,1), F0(3,4)+viz_scale*F0(3,1), 'x_{0}');
plot3([F0(1,4) F0(1,4)+viz_scale*F0(1,2)], [F0(2,4) F0(2,4)+viz_scale*F0(2,2)], [F0(3,4) F0(3,4)+viz_scale*F0(3,2)], 'g', 'linewidth', 2);
text( F0(1,4)+viz_scale*F0(1,2), F0(2,4)+viz_scale*F0(2,2), F0(3,4)+viz_scale*F0(3,2), 'y_{0}');
plot3([F0(1,4) F0(1,4)+viz_scale*F0(1,3)], [F0(2,4) F0(2,4)+viz_scale*F0(2,3)], [F0(3,4) F0(3,4)+viz_scale*F0(3,3)], 'r', 'linewidth', 2);
text( F0(1,4)+viz_scale*F0(1,3), F0(2,4)+viz_scale*F0(2,3), F0(3,4)+viz_scale*F0(3,3), 'z_{0}');
plot3([F0(1,4) F1(1,4)], [F0(2,4) F1(2,4)], [F0(3,4) F1(3,4)], 'k');

%-- Plot do Referencial {1}
plot3(F1(1,4), F1(2,4), F1(3,4), 'om','linewidth',2,'markersize',viz_marker);
text(F1(1,4), F1(2,4), F1(3,4)-0.2, '{1}')
plot3([F1(1,4) F1(1,4)+viz_scale*F1(1,1)], [F1(2,4) F1(2,4)+viz_scale*F1(2,1)], [F1(3,4) F1(3,4)+viz_scale*F1(3,1)], 'b','linewidth',2)
text(F1(1,4)+viz_scale*F1(1,1), F1(2,4)+viz_scale*F1(2,1), F1(3,4)+viz_scale*F1(3,1), 'x_{1}')
plot3([F1(1,4) F1(1,4)+viz_scale*F1(1,2)], [F1(2,4) F1(2,4)+viz_scale*F1(2,2)], [F1(3,4) F1(3,4)+viz_scale*F1(3,2)], 'g','linewidth',2)
text(F1(1,4)+viz_scale*F1(1,2), F1(2,4)+viz_scale*F1(2,2), F1(3,4)+viz_scale*F1(3,2), 'y_{1}')
plot3([F1(1,4) F1(1,4)+viz_scale*F1(1,3)], [F1(2,4) F1(2,4)+viz_scale*F1(2,3)], [F1(3,4) F1(3,4)+viz_scale*F1(3,3)], 'r','linewidth',2)
text(F1(1,4)+viz_scale*F1(1,3), F1(2,4)+viz_scale*F1(2,3), F1(3,4)+viz_scale*F1(3,3), 'z_{1}')
plot3([F1(1,4) F2(1,4)], [F1(2,4) F2(2,4)], [F1(3,4) F2(3,4)], 'k')

%-- Plot do Elo 2-3
plot3([F2(1,4) F3(1,4)], [F2(2,4) F3(2,4)], [F2(3,4) F3(3,4)], 'k');

%-- Plot do Referencial {3}
plot3(F3(1,4), F3(2,4), F3(3,4), 'om','linewidth',2,'markersize',viz_marker);
text(F3(1,4), F3(2,4), F3(3,4)-0.2, '{2}')
plot3([F3(1,4) F3(1,4)+viz_scale*F3(1,1)], [F3(2,4) F3(2,4)+viz_scale*F3(2,1)], [F3(3,4) F3(3,4)+viz_scale*F3(3,1)], 'b','linewidth',2)
text(F3(1,4)+viz_scale*F3(1,1), F3(2,4)+viz_scale*F3(2,1), F3(3,4)+viz_scale*F3(3,1), 'x_{2}')
plot3([F3(1,4) F3(1,4)+viz_scale*F3(1,2)], [F3(2,4) F3(2,4)+viz_scale*F3(2,2)], [F3(3,4) F3(3,4)+viz_scale*F3(3,2)], 'g','linewidth',2)
text(F3(1,4)+viz_scale*F3(1,2), F3(2,4)+viz_scale*F3(2,2), F3(3,4)+viz_scale*F3(3,2), 'y_{2}')
plot3([F3(1,4) F3(1,4)+viz_scale*F3(1,3)], [F3(2,4) F3(2,4)+viz_scale*F3(2,3)], [F3(3,4) F3(3,4)+viz_scale*F3(3,3)], 'r','linewidth',2)
text(F3(1,4)+viz_scale*F3(1,3), F3(2,4)+viz_scale*F3(2,3), F3(3,4)+viz_scale*F3(3,3), 'z_{2}')
plot3([F3(1,4) F4(1,4)], [F3(2,4) F4(2,4)], [F3(3,4) F4(3,4)], 'k');

%-- Plot do Referencial {4} (Efetuador)
plot3(F4(1,4), F4(2,4), F4(3,4), 'om','linewidth',2,'markersize',viz_marker);
text(F4(1,4), F4(2,4), F4(3,4)-0.2, '{3}')
plot3([F4(1,4) F4(1,4)+viz_scale*F4(1,1)], [F4(2,4) F4(2,4)+viz_scale*F4(2,1)], [F4(3,4) F4(3,4)+viz_scale*F4(3,1)], 'b','linewidth',2);
text(F4(1,4)+viz_scale*F4(1,1), F4(2,4)+viz_scale*F4(2,1), F4(3,4)+viz_scale*F4(3,1), 'x_{3}');
plot3([F4(1,4) F4(1,4)+viz_scale*F4(1,2)], [F4(2,4) F4(2,4)+viz_scale*F4(2,2)], [F4(3,4) F4(3,4)+viz_scale*F4(3,2)], 'g','linewidth',2);
text(F4(1,4)+viz_scale*F4(1,2), F4(2,4)+viz_scale*F4(2,2), F4(3,4)+viz_scale*F4(3,2), 'y_{3}');
plot3([F4(1,4) F4(1,4)+viz_scale*F4(1,3)], [F4(2,4) F4(2,4)+viz_scale*F4(2,3)], [F4(3,4) F4(3,4)+viz_scale*F4(3,3)], 'r','linewidth',2);
text(F4(1,4)+viz_scale*F4(1,3), F4(2,4)+viz_scale*F4(2,3), F4(3,4)+viz_scale*F4(3,3), 'z_{3}');
