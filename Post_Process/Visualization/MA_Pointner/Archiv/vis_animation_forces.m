clc; clear; close all;

Single_Calculation
Longitudinal_init
out=sim('Longitudinal_sim.slx');
filter=100;
F_w_f_kN=out.F_w_f_kN(1:filter:end);
F_w_r_kN=out.F_w_r_kN(1:filter:end);
s_m=out.s_COG_m(1:filter:end);
t_s=out.time_s(1:filter:end);
F_RearDraft_N=out.F_RearDraft_N(1:filter:end);
% Bild laden
img = imread('/Users/markuspointner/Documents/Traktor.jpg'); % Falls der Dateiname anders ist, bitte anpassen
videoName = '/Users/markuspointner/Documents/traktor_animation_transport.mp4'; % Alternativ: 'traktor_animation.avi'
video = VideoWriter(videoName, 'MPEG-4'); % MP4-Format
video.FrameRate = 10; % Bildrate in FPS (anpassbar)
open(video);
% Weiß als transparent setzen
%whiteMask = img(:,:,1) > 200 & img(:,:,2) > 200 & img(:,:,3) > 200; 
%alphaData = 1 - double(whiteMask); % Alles außer Weiß sichtbar

% Simulationsparameter
L = 2;  % Fahrzeuglänge (m)
W = 2;  % Fahrzeugbreite (m)
dt = 0.1; % Zeitinkrement für Animation
T = t_s(end); % Gesamtdauer der Animation
t = 0:dt:T; % Zeitschritte

% Maximale Radaufstandskraft in N
Fz_max = 5000; 
% Maximale Zugkraft (schwankend)
Fzug_max = 5000; 

% Strecke definieren (Sinusform)
x_ground = linspace(-10, 10, 500);
y_ground = linspace(-10, 10, 500);% 0.5 * sin(2*pi*x_ground/5); % Sinusförmige Steigung

figure;
hold on;
axis equal;
h=0;
for i= 11:length(t)-11
    %i=k*10;
    clf; % Löscht alte Zeichnung
    
    % Traktorposition entlang der Strecke (bewegt sich nach rechts)
    %x_traktor = -4 + t(i);
    %y_traktor = interp1(x_ground, y_ground, x_traktor, 'linear', 'extrap');
    
    % Lokale Steigung berechnen (Ableitung der Sinusfunktion)
    %dx = 0.01;
    %dy_dx = (interp1(x_ground, y_ground, x_traktor + dx, 'linear', 'extrap') - y_traktor) / dx;
    %alpha = atan(dy_dx); % Steigungswinkel in Rad
    
    % Rotationsmatrix für den Winkel α
    R = [cos(alpha(i)), -sin(alpha(i)); sin(alpha(i)), cos(alpha(i))];
    h=h+tan(alpha(i)).*diff(s_m(i-1:i));
    % Traktorbild plotten (mit Rotation)
    corners = [-L/2, L/2; W/2, -W/2]';
    corners_rot = R * corners;
    rotated_img = imrotate(img, rad2deg(alpha(i)));
    image('XData',0 + corners(1,:), 'YData', 0 + corners(2,:)+h+1,'CData', rotated_img); %, 'AlphaData', alphaData
    hold on;

    % Strecke zeichnen (fixiert, sodass die Straße sich „bewegt“)
    plot( -5:1/1.9: 5,tan(alpha(i-10:i+9)).*diff(s_m(i-10:i+10))+h, 'k', 'LineWidth', 2); %tan(alpha(i:i+9)).*diff(s_m(i:i+10))*100
    
    % Berechnung der Kräfte (Sinusvariation)
    % Fz = Fz_max * (0.5 + 0.5 * sin(2*pi*t(i)/T));
    Fz_f=F_w_f_kN(i);
    Fz_r=F_w_r_kN(i);
    Fzug = F_RearDraft_N(i);%Fzug_max * (0.5 + 0.5 * sin(2*pi*t(i)/T)); 

    % Radaufstandskraft-Pfeile (mit Rotation)
    wheel_pos = [-L/2, -W/2; L/2, -W/2]';

    pos_rot = R * wheel_pos(:,1);
    quiver(pos_rot(1)+0.5, 0 + pos_rot(2)+h+1, 0, -(Fz_r/20), 'r', ...
           'LineWidth', 2, 'MaxHeadSize', 0.5, 'AutoScale', 'off');
    pos_rot = R * wheel_pos(:,2);
    quiver(pos_rot(1)-0.25, 0 + pos_rot(2)+h+1, 0, -(Fz_f/20), 'r', ...
           'LineWidth', 2, 'MaxHeadSize', 0.5, 'AutoScale', 'off');


    % Zugkraft (horizontal zum Traktor ausgerichtet)
    quiver(0 - L/2* cos(alpha(i)), 2 *sin(alpha(i))+h+1, -Fzug/max(F_RearDraft_N*0.5) * cos(alpha(i)), -Fzug/max(F_RearDraft_N*0.5) * sin(alpha(i)), ...
           'g', 'LineWidth', 2, 'MaxHeadSize', 0.5, 'AutoScale', 'off');

    % Achsen und Titel
    xlim([-5 5]);
    ylim([-5 5]);
    xlabel('x [m]');
    ylabel('y [m]');
    title(sprintf('Zeit: %.1f s, Steigung: %.1f°', t(i), rad2deg(alpha(i))));
    
    drawnow;

    frame = getframe(gcf);
    writeVideo(video, frame);
    % pause(0.01);
end

close(video);
disp('Video gespeichert als traktor_animation.mp4');