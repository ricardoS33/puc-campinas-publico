%-- Inicialização do Ambiente
clear;       % Reseta o ambiente de trabalho.
close all;   % Fecha janelas de plotagem ativas.
clc;         % Limpa a janela de comandos.

%-- Configuração Simbólica
pkg load symbolic; % Habilita o toolbox para manipulação simbólica.

%-- Definição de Parâmetros Simbólicos
syms s_th s_dx s_dy s_dz s_d s_a s_alpha real; % Parâmetros genéricos de D-H.
syms j_q1 j_q2 j_q3 real; % Variáveis angulares das juntas.
syms p_a2 p_a3 p_d1 p_d4 real; % Parâmetros dimensionais do robô.

one = sym(1); zero = sym(0); % Define 1 e 0 como entidades simbólicas.
deg_rad_h = @(d) sym(d) * sym(pi) / sym(180);  % Handler para conversão angular.

%-- Matrizes de Transformação Homogênea Elementares
Tx = [ one zero zero s_a;
      zero one zero zero;
      zero zero one zero;
      zero zero zero one];
      % Matriz de translação no eixo X.
Tz = [ one zero zero zero;
      zero one zero zero;
      zero zero one s_d;
      zero zero zero one];
      % Matriz de translação no eixo Z.
Rx = [ one zero zero zero;
      zero cos(s_alpha) -sin(s_alpha) zero;
      zero sin(s_alpha) cos(s_alpha) zero;
      zero zero zero one];
      % Matriz de rotação no eixo X.
Rz = [ cos(s_th) -sin(s_th) zero zero;
      sin(s_th) cos(s_th) zero zero;
      zero zero one zero;
      zero zero zero one];
      % Matriz de rotação no eixo Z.
A = simplify(Tz * Rz * Tx * Rx); % Fórmula geral de Denavit-Hartenberg.

% Cinemática de um robô SCARA (RRPR).
% Tabela D-H:
%| link i | d | th | a | alpha |
%|      1 | d1 | th1 | 0  | 0 |
%|      2 | 0  | th2 | L2 | 0   |
%|      3 | 0  | th3 | 0  | 0   |

%-- Geração das Matrizes de Transformação por Elo
A1 = subs(A , [s_d s_th s_a s_alpha] , [p_d1 j_q1 zero zero]);
A2 = subs(A , [s_d s_th s_a s_alpha] , [zero zero p_a2 zero]);
A3 = subs(A , [s_d s_th s_a s_alpha] , [zero j_q2 p_a3 zero]);
A4 = subs(A , [s_d s_th s_a s_alpha] , [p_d4 zero zero zero]);

%-- Matriz de Transformação Total
T = simplify(A1 * A2 * A3);
pretty(T)

%-- Definição de Valores Numéricos para Simulação
num_d1 = sym('1');
num_q1 = deg_rad_h(0);
num_a2 = sym('1');
num_q2 = deg_rad_h(0);
num_a3 = sym('1');
num_d4 = sym('-1');

%-- Conversão de Simbólico para Numérico
% A função 'double' converte a matriz simbólica para uma matriz numérica de dupla precisão,
% essencial para plotagem e cálculos numéricos.
A1_val = double(subs(A1, [p_d1 j_q1], [num_d1 num_q1]));
A2_val = double(subs(A2, [p_a2], [num_a2]));
A3_val = double(subs(A3, [j_q2 p_a3], [num_q2 num_a3]));
A4_val = double(subs(A4, [p_d4], [num_d4]));

%-- Cálculo da Pose de cada Sistema de Coordenadas
F0 = eye(4);
F1 = F0*A1_val;
F2 = F1*A2_val;
F3 = F2*A3_val;
F4 = F3*A4_val;

%-- Seção de Plotagem Gráfica
 figure(1); clf;
 axis equal; grid on; view(3);
 xlabel('x'); ylabel('y'); zlabel('z'); hold on;

%-- Parâmetros de Visualização
 viz_scale = 0.3;
 viz_marker = 5;

%-- Plot do Referencial {0} (Base)
 plot3(F0(1,4), F0(2,4), F0(3,4), 'om', 'linewidth', 2, 'markersize', viz_marker);
 plot3([F0(1,4) F0(1,4)+viz_scale*F0(1,1)], [F0(2,4) F0(2,4)+viz_scale*F0(2,1)], [F0(3,4) F0(3,4)+viz_scale*F0(3,1)], 'b', 'linewidth', 2);
 text( F0(1,4)+viz_scale*F0(1,1), F0(2,4)+viz_scale*F0(2,1), F0(3,4)+viz_scale*F0(3,1), 'x_{\{0\}}');
 plot3([F0(1,4) F0(1,4)+viz_scale*F0(1,2)], [F0(2,4) F0(2,4)+viz_scale*F0(2,2)], [F0(3,4) F0(3,4)+viz_scale*F0(3,2)], 'g', 'linewidth', 2);
 text( F0(1,4)+viz_scale*F0(1,2), F0(2,4)+viz_scale*F0(2,2), F0(3,4)+viz_scale*F0(3,2), 'y_{\{0\}}');
 plot3([F0(1,4) F0(1,4)+viz_scale*F0(1,3)], [F0(2,4) F0(2,4)+viz_scale*F0(2,3)], [F0(3,4) F0(3,4)+viz_scale*F0(3,3)], 'r', 'linewidth', 2);
 text( F0(1,4)+viz_scale*F0(1,3), F0(2,4)+viz_scale*F0(2,3), F0(3,4)+viz_scale*F0(3,3), 'z_{\{0\}}');
 plot3([F0(1,4) F1(1,4)], [F0(2,4) F1(2,4)], [F0(3,4) F1(3,4)], 'k');

%-- Plot do Referencial {1}
 plot3(F1(1,4), F1(2,4), F1(3,4), 'om','linewidth',2,'markersize',viz_marker);
 plot3([F1(1,4) F2(1,4)], [F1(2,4) F2(2,4)], [F1(3,4) F2(3,4)], 'k');

%-- Plot do Referencial {2}
 plot3(F2(1,4), F2(2,4), F2(3,4), 'om','linewidth',2,'markersize',viz_marker);
 text(F2(1,4), F2(2,4), F2(3,4)-0.2, '\{1\}')
 plot3([F2(1,4) F2(1,4)+viz_scale*F2(1,1)], [F2(2,4) F2(2,4)+viz_scale*F2(2,1)], [F2(3,4) F2(3,4)+viz_scale*F2(3,1)], 'b','linewidth',2)
 text(F2(1,4)+viz_scale*F2(1,1), F2(2,4)+viz_scale*F2(2,1), F2(3,4)+viz_scale*F2(3,1), 'x_{\{1\}}')
 plot3([F2(1,4) F2(1,4)+viz_scale*F2(1,2)], [F2(2,4) F2(2,4)+viz_scale*F2(2,2)], [F2(3,4) F2(3,4)+viz_scale*F2(3,2)], 'g','linewidth',2)
 text(F2(1,4)+viz_scale*F2(1,2), F2(2,4)+viz_scale*F2(2,2), F2(3,4)+viz_scale*F2(3,2), 'y_{\{1\}}')
 plot3([F2(1,4) F2(1,4)+viz_scale*F2(1,3)], [F2(2,4) F2(2,4)+viz_scale*F2(2,3)], [F2(3,4) F2(3,4)+viz_scale*F2(3,3)], 'r','linewidth',2)
 text(F2(1,4)+viz_scale*F2(1,3), F2(2,4)+viz_scale*F2(2,3), F2(3,4)+viz_scale*F2(3,3), 'z_{\{1\}}')
 plot3([F2(1,4) F3(1,4)], [F2(2,4) F3(2,4)], [F2(3,4) F3(3,4)], 'k')

%-- Plot do Referencial {3}
 plot3(F3(1,4), F3(2,4), F3(3,4), 'om','linewidth',2,'markersize',viz_marker);
 text(F3(1,4), F3(2,4), F3(3,4)-0.2, '\{2\}')
 plot3([F3(1,4) F3(1,4)+viz_scale*F3(1,1)], [F3(2,4) F3(2,4)+viz_scale*F3(2,1)], [F3(3,4) F3(3,4)+viz_scale*F3(3,1)], 'b','linewidth',2)
 text(F3(1,4)+viz_scale*F3(1,1), F3(2,4)+viz_scale*F3(2,1), F3(3,4)+viz_scale*F3(3,1), 'x_{\{2\}}')
 plot3([F3(1,4) F3(1,4)+viz_scale*F3(1,2)], [F3(2,4) F3(2,4)+viz_scale*F3(2,2)], [F3(3,4) F3(3,4)+viz_scale*F3(3,2)], 'g','linewidth',2)
 text(F3(1,4)+viz_scale*F3(1,2), F3(2,4)+viz_scale*F3(2,2), F3(3,4)+viz_scale*F3(3,2), 'y_{\{2\}}')
 plot3([F3(1,4) F3(1,4)+viz_scale*F3(1,3)], [F3(2,4) F3(2,4)+viz_scale*F3(2,3)], [F3(3,4) F3(3,4)+viz_scale*F3(3,3)], 'r','linewidth',2)
 text(F3(1,4)+viz_scale*F3(1,3), F3(2,4)+viz_scale*F3(2,3), F3(3,4)+viz_scale*F3(3,3), 'z_{\{2\}}')
 plot3([F3(1,4) F4(1,4)], [F3(2,4) F4(2,4)], [F3(3,4) F4(3,4)], 'k')

%-- Plot do Referencial {4}
 plot3(F4(1,4), F4(2,4), F4(3,4), 'om','linewidth',2,'markersize',viz_marker);
 text(F4(1,4), F4(2,4), F4(3,4)-0.2, '\{3\}')
 plot3([F4(1,4) F4(1,4)+viz_scale*F4(1,1)], [F4(2,4) F4(2,4)+viz_scale*F4(2,1)], [F4(3,4) F4(3,4)+viz_scale*F4(3,1)], 'b','linewidth',2)
 text(F4(1,4)+viz_scale*F4(1,1), F4(2,4)+viz_scale*F4(2,1), F4(3,4)+viz_scale*F4(3,1), 'x_{3}')
 plot3([F4(1,4) F4(1,4)+viz_scale*F4(1,2)], [F4(2,4) F4(2,4)+viz_scale*F4(2,2)], [F4(3,4) F4(3,4)+viz_scale*F4(3,2)], 'g','linewidth',2)
 text(F4(1,4)+viz_scale*F4(1,2), F4(2,4)+viz_scale*F4(2,2), F4(3,4)+viz_scale*F4(3,2), 'y_{3}')
 plot3([F4(1,4) F4(1,4)+viz_scale*F4(1,3)], [F4(2,4) F4(2,4)+viz_scale*F4(2,3)], [F4(3,4) F4(3,4)+viz_scale*F4(3,3)], 'r','linewidth',2)
 text(F4(1,4)+viz_scale*F4(1,3), F4(2,4)+viz_scale*F4(2,3), F4(3,4)+viz_scale*F4(3,3), 'z_{3}')
