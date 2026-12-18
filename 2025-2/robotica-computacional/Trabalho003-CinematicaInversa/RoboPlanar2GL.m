% ===============
% Robo Planar 2GL (Octave)
% ===============
clc; clear all; close all;

while true
  opcao = input('Escolha o caminho: (1) para reta, (2) para o semi-círculo, (3) para cúbico e (4) para o coração: ');

  switch opcao
    case 1
      % Caminho 1: reta
      Caminho.x = -1:0.01:1;
      Caminho.y = tand(30) * Caminho.x + 0.5;

    case 2
      % Caminho 2: semi-círculo
      Caminho.x = 0.5 + 1.2 * cosd(0:2:180);
      Caminho.y = 1.2 * sind(0:2:180);

    case 3
      % Caminho 3: cúbica
      Caminho.x = -1:0.05:1;
      Caminho.y = Caminho.x.^3 + 0.5;

    case 4
      %Caminho 4: coração
      t = linspace(0 , 2*pi , 80);
      Caminho.x = (16*sin(t).^3) / 16;
      Caminho.y = (13*cos(t) - 5*cos(2*t) - 2*cos(3*t) - cos(4*t)) / 13;

    otherwise
      disp('Opção inválida. Tente novamente.');
      continue; % volta ao início do while
  endswitch

  break; % sai do while quando opção for válida
endwhile

%Exemplo de visualização rápida
figure; plot(Caminho.x, Caminho.y, 'LineWidth', 2); axis equal; grid on;
title(sprintf('Caminho %d', opcao));

% Comprimentos dos elos (links)
L1 = 1; % escolha como quiser
L2 = 1; % escolha como quiser

theta1=[]; theta2=[];
theta1c=[]; theta2c=[];

% Robo em acao:
for k = 1:length(Caminho.x)

 x = Caminho.x(k);
 y = Caminho.y(k);
 c_th2 = (x.^2 + y.^2 - (L1^2 + L2^2))/(2*L1*L2);
 if(abs(c_th2)>1) % fora workspace
    continue
 else
    % cotovelo para cima
    s_th2 = sqrt(1 - (c_th2).^2);
    th2 = atan2(s_th2, c_th2);
    k1 = L1 + L2*c_th2;
    k2 = L2*s_th2;
    r = sqrt(k1.^2 + k2.^2);
    th1 = atan2(y./r, x./r) - atan2(k2, k1);

    % cotovelo para baixo
    s_th2 = -sqrt(1 - (c_th2).^2);
    th2c = atan2(s_th2, c_th2);
    k1 = L1 + L2*c_th2;
    k2 = L2*s_th2;
    r = sqrt(k1.^2 + k2.^2);
    th1c = atan2(y./r, x./r) - atan2(k2, k1);
 end

 th1=rad2deg(th1); th2=rad2deg(th2);
 th1c=rad2deg(th1c); th2c=rad2deg(th2c);

 % -------------
 % Robo completo
 % -------------
 % Link 1: da base (0,0) ate o final do link 1 (x1,y1)
 x1(k) = L1 * cosd(th1);
 y1(k) = L1 * sind(th1);
 % Link 2: do link 1 (x1,y1) ate o final do link 2 (x2,y2)
 x2(k) = L1 * cosd(th1) + L2 * cosd(th1 + th2);
 y2(k) = L1 * sind(th1) + L2 * sind(th1 + th2);

 theta1=[theta1,th1];
 theta2=[theta2,th2];
 theta1c=[theta1c,th1c];
 theta2c=[theta2c,th2c];

 % ----- PLOTS -----
 subplot(2,6,[3,4])
 axis([0 k -360 360])
 hold on
 plot( theta1, 'b')
 title('Junta 1 ')
 grid on
 hold off

 subplot(2,6,[5,6])
 axis([0 k -360 360])
 hold on
 plot(theta2 , 'b' )
 title('Junta 2 / Cotovelo para Cima')
 ylabel('Angulo da junta 2 [graus]')
 set(gca,'yaxislocation','right');
 grid on
 hold off

 subplot(2,6,[9,10])
 axis([0 k -360 360])
 hold on
 plot( theta1c, 'r')
 title('Junta 1 ')
 grid on
 hold off

 subplot(2,6,[11,12])
 axis([0 k -360 360])
 hold on
 plot(theta2c , 'r' )
 title('Junta 2 / Cotovelo para Cima')
 ylabel('Angulo da junta 2 [graus]')
 set(gca,'yaxislocation','right');
 grid on
 hold off

 subplot(2,6,[1,2,7,8])
 % Link1: da base (0,0) ate o final do primeiro link (x1,y1)
 plot([0 x1(k)] , [0 y1(k)] , 'k' , 'linewidth' , 2)
 hold on
 % Link2: do link1 (x1,y2) ate o final do segundo link (x2,y2)
 plot([x1(k) x2(k)] , [y1(k) y2(k)] , 'k' , 'linewidth' , 2)
 % Primeira junta rotacional: esta na base
 plot(0 , 0 , 'og' , 'linewidth' , 2 , 'markersize' , 10)
 plot(0 , 0 , 'og' , 'linewidth' , 2 , 'markersize' , 15)
 % Segunda junta rotacional
 plot(x1(k) , y1(k) , 'or' , 'linewidth' , 2 , 'markersize' , 10)
 plot(x1(k) , y1(k) , 'or' , 'linewidth' , 2 , 'markersize' , 15)
 % Punho
 plot(x2(k) , y2(k) , 'sb' , 'linewidth' , 2 , 'markersize' , 10)
 plot(x2(k) , y2(k) , 'sb' , 'linewidth' , 2 , 'markersize' , 15)
 % Caminho do punho
 plot(x2 , y2 , 'b')
 % Textos
 text(0 , 0.2 , 'junta1')
 text(x1(k) , y1(k)+0.2 , 'junta2')
 text(x2(k) , y2(k)+0.2 , 'punho')

 % ---- Cotovelo para baixo ----
 x1(k) = L1 * cosd(th1c);
 y1(k) = L1 * sind(th1c);
 x2(k) = L1 * cosd(th1c) + L2 * cosd(th1c + th2c);
 y2(k) = L1 * sind(th1c) + L2 * sind(th1c + th2c);

 plot([0 x1(k)] , [0 y1(k)] , 'k' , 'linewidth' , 2)
 plot([x1(k) x2(k)] , [y1(k) y2(k)] , 'k' , 'linewidth' , 2)
 plot(0 , 0 , 'og' , 'linewidth' , 2 , 'markersize' , 10)
 plot(0 , 0 , 'og' , 'linewidth' , 2 , 'markersize' , 15)
 plot(x1(k) , y1(k) , 'or' , 'linewidth' , 2 , 'markersize' , 10)
 plot(x1(k) , y1(k) , 'or' , 'linewidth' , 2 , 'markersize' , 15)
 plot(x2(k) , y2(k) , 'sb' , 'linewidth' , 2 , 'markersize' , 10)
 plot(x2(k) , y2(k) , 'sb' , 'linewidth' , 2 , 'markersize' , 15)
 plot(x2 , y2 , 'b')
 text(0 , 0.2 , 'junta1')
 text(x1(k) , y1(k)+0.2 , 'junta2')
 text(x2(k) , y2(k)+0.2 , 'punho')

 hold off
 xlabel('x')
 ylabel('y')
 axis equal
 grid on
 drawnow
end
