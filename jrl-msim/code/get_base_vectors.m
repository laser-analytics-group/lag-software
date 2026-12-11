% get_base_vectors.m
% 
% This function extracts the base-vectors that span the 
% illumination pattern in MSIM from raw data using a linear equation 
% system of estimated peak positions in Fourier space.
%
% @param:   raw_data 3D-array,          raw MSIM data (y,x,s)
% @result:  base_vectors 2D-array,      base-vectors ([x1;y1],[x2;y2])
% @result:  fourier_vectors 2D-array,   base-vectors ([kx1;ky1],[kx2;ky2])
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 29/05/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function [base_vectors, fourier_vectors] = get_base_vectors(raw_data)

[HEIGHT,WIDTH,SHIFTS] = size(raw_data);

raw_fft = zeros(HEIGHT,WIDTH);
h = waitbar(0,'Calculating base-vectors ...');
for s = 1:SHIFTS
    raw_fft = raw_fft + abs(fftshift(fft2(edge_mixing(erase_DC(raw_data(:,:,s))))));
%     raw_fft = raw_fft + abs(fftshift(fft2(edge_mixing(raw_data(:,:,s)))));
    waitbar(s/SHIFTS,h)
end
close(h)
raw_fft = raw_fft/SHIFTS;

%% Find estimates
% find estimate of first base-vector
[~, MAXIMUM_POSITION] = max(raw_fft(:));
[max_y, max_x] = ind2sub(size(raw_fft),MAXIMUM_POSITION);

RADIUS = sqrt((max_x-WIDTH/2-1)^2 + (max_y-HEIGHT/2-1)^2);
ANGLE_1 = atan2((max_y-HEIGHT/2-1),(max_x-WIDTH/2-1));

vec1_estimate = [RADIUS * cos(ANGLE_1),RADIUS * sin(ANGLE_1)];

% find estimate of second base-vector
ANGLES = 100;
PHI_VALUES = linspace(pi/6,pi/2,ANGLES);
circle = zeros(ANGLES,1);
INDEX = 0;
for PHI = PHI_VALUES
    INDEX = INDEX + 1;
    circle(INDEX) = raw_fft(HEIGHT/2 + round(RADIUS * sin(ANGLE_1 + PHI)), ... 
                            WIDTH/2 + round(RADIUS * cos(ANGLE_1 + PHI)));
end
[~, MAXIMUM_POSITION] = max(circle);
ANGLE_2 = ANGLE_1 + PHI_VALUES(MAXIMUM_POSITION);

vec2_estimate = [RADIUS * cos(ANGLE_2),RADIUS * sin(ANGLE_2)];

WINDOWSIZE = 3;
ZOOM = raw_fft((round(HEIGHT/2+1+vec2_estimate(2)) - WINDOWSIZE): ...
               (round(HEIGHT/2+1+vec2_estimate(2)) + WINDOWSIZE), ...
               (round(WIDTH/2+1+vec2_estimate(1)) - WINDOWSIZE): ...
               (round(WIDTH/2+1+vec2_estimate(1)) + WINDOWSIZE));
[~, MAXIMUM_POSITION] = max(ZOOM(:));
[max_y, max_x] = ind2sub(size(ZOOM),MAXIMUM_POSITION);

vec2_estimate(1) = vec2_estimate(1) - (WINDOWSIZE+1-max_x);
vec2_estimate(2) = vec2_estimate(2) - (WINDOWSIZE+1-max_y);

% find estimate of third base-vector
ANGLES = 100;
PHI_VALUES = linspace(pi/6,pi/2,ANGLES);
circle = zeros(ANGLES,1);
INDEX = 0;
for PHI = PHI_VALUES
    INDEX = INDEX + 1;
    circle(INDEX) = raw_fft(HEIGHT/2 + round(RADIUS * sin(ANGLE_2 + PHI)), ... 
                            WIDTH/2 + round(RADIUS * cos(ANGLE_2 + PHI)));
end
[~, MAXIMUM_POSITION] = max(circle);
ANGLE_3 = ANGLE_2 + PHI_VALUES(MAXIMUM_POSITION);

vec3_estimate = [RADIUS * cos(ANGLE_3),RADIUS * sin(ANGLE_3)];

WINDOWSIZE = 3;
ZOOM = raw_fft((round(HEIGHT/2+1+vec3_estimate(2)) - WINDOWSIZE): ...
               (round(HEIGHT/2+1+vec3_estimate(2)) + WINDOWSIZE), ...
               (round(WIDTH/2+1+vec3_estimate(1)) - WINDOWSIZE): ...
               (round(WIDTH/2+1+vec3_estimate(1)) + WINDOWSIZE));
[~, MAXIMUM_POSITION] = max(ZOOM(:));
[max_y, max_x] = ind2sub(size(ZOOM),MAXIMUM_POSITION);

vec3_estimate(1) = vec3_estimate(1) - (WINDOWSIZE+1-max_x);
vec3_estimate(2) = vec3_estimate(2) - (WINDOWSIZE+1-max_y);

disp(['Estimate base-vectors (Fourier): ' ...
    '(' num2str(round(RADIUS * cos(ANGLE_1))) ','...
          num2str(round(RADIUS * sin(ANGLE_1))) ') & ' ... 
    '(' num2str(round(RADIUS * cos(ANGLE_2))) ','...
          num2str(round(RADIUS * sin(ANGLE_2))) ') & ' ...
    '(' num2str(round(RADIUS * cos(ANGLE_3))) ','...
          num2str(round(RADIUS * sin(ANGLE_3))) ')'])

% manual check
h_fig = figure('units','normalized','outerposition',[0 0 1 1]);

imagesc(raw_fft)
axis image
colormap gray
zoom(3)
title('Please mark three low frequency spots for base-vector estimation')
pause(0.5)
[x_loc,y_loc] = ginput(1);
vec1_estimate(1) = x_loc - WIDTH/2-1;
vec1_estimate(2) = y_loc - HEIGHT/2-1;
hold on
plot(x_loc,y_loc,'redx')
[x_loc,y_loc] = ginput(1);
vec2_estimate(1) = x_loc - WIDTH/2-1;
vec2_estimate(2) = y_loc - HEIGHT/2-1;
hold on
plot(x_loc,y_loc,'redx')
[x_loc,y_loc] = ginput(1);
vec3_estimate(1) = x_loc - WIDTH/2-1;
vec3_estimate(2) = y_loc - HEIGHT/2-1;
hold off

close(h_fig)
      
%% use the estimates to detect all Fourier peaks [Shroff's way]
% RADIUS_0 = mean([sqrt(vec1_estimate(1)^2 + vec1_estimate(2)^2),...
%                  sqrt(vec2_estimate(1)^2 + vec2_estimate(2)^2),...
%                  sqrt(vec3_estimate(1)^2 + vec3_estimate(2)^2)]);
% CUT_OFF = 3 * RADIUS_0;
% WINDOWSIZE = 10;
% HARMONICS = 10;
% COLUMN_INDEX = 0;
% m1 = zeros(1,HARMONICS*6 + 3);
% m2 = zeros(1,HARMONICS*6 + 3);
% n1 = zeros(1,HARMONICS*6 + 3);
% n2 = zeros(1,HARMONICS*6 + 3);
% o1 = zeros(1,HARMONICS*6 + 3); 
% o2 = zeros(1,HARMONICS*6 + 3);
% spots = zeros(1,HARMONICS*6 + 3);
% for m = -HARMONICS:HARMONICS
%     for n = -HARMONICS:HARMONICS
%         for o = -HARMONICS:HARMONICS
%             vec = m*vec1_estimate + n*vec2_estimate + o*vec3_estimate;
%             RADIUS = sqrt((vec(1))^2 + (vec(2))^2);
%             
%             if RADIUS < CUT_OFF && RADIUS > RADIUS_0
%                 
%                 ZOOM = raw_fft((round(HEIGHT/2+1+vec(2)) - WINDOWSIZE): ...
%                                (round(HEIGHT/2+1+vec(2)) + WINDOWSIZE), ...
%                                (round(WIDTH/2+1+vec(1)) - WINDOWSIZE): ...
%                                (round(WIDTH/2+1+vec(1)) + WINDOWSIZE));
%                 [~, MAXIMUM_POSITION] = max(ZOOM(:));
%                 [max_y, max_x] = ind2sub(size(ZOOM),MAXIMUM_POSITION);
%                 
%                 vec(1) = vec(1) - (WINDOWSIZE+1-max_x);
%                 vec(2) = vec(2) - (WINDOWSIZE+1-max_y);
%                 pos_x = round(WIDTH/2+1 + vec(1));
%                 pos_y = round(HEIGHT/2+1 + vec(2));
%                 
%                 % save all detected peaks to create linear equation system S = M V
%                 COLUMN_INDEX = COLUMN_INDEX + 1;
%                 spots(COLUMN_INDEX) = pos_x;
%                 m1(COLUMN_INDEX) = m;
%                 m2(COLUMN_INDEX) = 0;
%                 n1(COLUMN_INDEX) = n;
%                 n2(COLUMN_INDEX) = 0;
%                 o1(COLUMN_INDEX) = o;
%                 o2(COLUMN_INDEX) = 0;
%                 
%                 COLUMN_INDEX = COLUMN_INDEX + 1;
%                 spots(COLUMN_INDEX) = pos_y;
%                 m1(COLUMN_INDEX) = 0;
%                 m2(COLUMN_INDEX) = m;
%                 n1(COLUMN_INDEX) = 0;
%                 n2(COLUMN_INDEX) = n;
%                 o1(COLUMN_INDEX) = 0;
%                 o2(COLUMN_INDEX) = o;
%                 
%             end
%         end
%     end
% end
% 
% % calculate precise vectors by solving the linear equation system S = M V
% S = spots';
% M = [m1' m2' n1' n2' o1' o2'];
% 
% V = linsolve(M,S);
% 
% % use error-vector to further refine base-vectors
% error_vec = V(1:2) - V(3:4) + V(5:6);
% V(1:2) = V(1:2) - error_vec/3;
% V(3:4) = V(3:4) - error_vec/3;
% V(5:6) = V(5:6) - error_vec/3;
% 
% fourier_vectors = [V(1:2), V(3:4)];
% 
% disp(['Refined base-vectors (Fourier):  ' ... 
%     '(' num2str(V(1)) ',' num2str(V(2)) ') & ' ...
%     '(' num2str(V(3)) ',' num2str(V(4)) ') & ' ...
%     '(' num2str(V(5)) ',' num2str(V(6)) ')'])

%% use the estimates to detect all Fourier peaks [Stroehl's way]
RADIUS_0 = mean([sqrt(vec1_estimate(1)^2 + vec1_estimate(2)^2),...
                 sqrt(vec2_estimate(1)^2 + vec2_estimate(2)^2),...
                 sqrt(vec3_estimate(1)^2 + vec3_estimate(2)^2)]);
CUT_OFF = 4 * RADIUS_0;
WINDOWSIZE = 4;
HARMONICS = 10;
COLUMN_INDEX = 0;
SPOT_VISITED = zeros(HEIGHT,WIDTH);
for m = -HARMONICS:HARMONICS
    for n = -HARMONICS:HARMONICS
        vec = m*vec1_estimate + n*vec2_estimate;
        RADIUS = sqrt((vec(1))^2 + (vec(2))^2);

        if RADIUS < CUT_OFF && RADIUS > RADIUS_0/2

            ZOOM = raw_fft((round(HEIGHT/2+1+vec(2)) - WINDOWSIZE): ...
                           (round(HEIGHT/2+1+vec(2)) + WINDOWSIZE), ...
                           (round(WIDTH/2+1+vec(1)) - WINDOWSIZE): ...
                           (round(WIDTH/2+1+vec(1)) + WINDOWSIZE));
            [~, MAXIMUM_POSITION] = max(ZOOM(:));
            [max_y, max_x] = ind2sub(size(ZOOM),MAXIMUM_POSITION);

            vec(1) = vec(1) - (WINDOWSIZE+1-max_x);
            vec(2) = vec(2) - (WINDOWSIZE+1-max_y);
            pos_x = round(WIDTH/2+1 + vec(1));
            pos_y = round(HEIGHT/2+1 + vec(2));

            % save all detected peaks to create linear equation system S = M V
            if SPOT_VISITED(pos_y,pos_x) == false
                SPOT_VISITED(pos_y,pos_x) = true;
                
            COLUMN_INDEX = COLUMN_INDEX + 1;
            spots(COLUMN_INDEX) = pos_x;
            m1(COLUMN_INDEX) = m;
            m2(COLUMN_INDEX) = 0;
            n1(COLUMN_INDEX) = n;
            n2(COLUMN_INDEX) = 0;

            COLUMN_INDEX = COLUMN_INDEX + 1;
            spots(COLUMN_INDEX) = pos_y;
            m1(COLUMN_INDEX) = 0;
            m2(COLUMN_INDEX) = m;
            n1(COLUMN_INDEX) = 0;
            n2(COLUMN_INDEX) = n;
            
            end
        end
    end
end

%% calculate precise vectors by solving the linear equation system S = M V
S = spots';
M = [m1' m2' n1' n2'];

V = linsolve(M,S);

fourier_vectors = [V(1:2), V(3:4)];

disp(['Refined base-vectors (Fourier):  ' ... 
    '(' num2str(V(1)) ',' num2str(V(2)) ') & ' ...
    '(' num2str(V(3)) ',' num2str(V(4)) ')'])

%% rotate and weigh with size/area to go to real space
R = [0 1; -1 0]; % [rotation matrix]
area = abs(V(1)*V(4) - V(2)*V(3)); % [cross-product of Fourier base-vectors]

vec1 = R*V(1:2) .* ((size(raw_data(:,:,1))') / area);
vec2 = R*V(3:4) .* ((size(raw_data(:,:,1))') / area);

base_vectors = [vec1, vec2];

disp(['Refined base-vectors (real):     ' ... 
    '(' num2str(vec1(1)) ',' num2str(vec1(2)) ') & ' ...
    '(' num2str(vec2(1)) ',' num2str(vec2(2)) ')'])

%% show
% figure()
% imagesc(log(1+raw_fft(round(HEIGHT/2+1 - CUT_OFF):round(HEIGHT/2+1 + CUT_OFF),...
%                       round(WIDTH/2+1 - CUT_OFF):round(WIDTH/2+1 + CUT_OFF))))
% axis image
% axis off
% title(['base-vectors in Fourier space : (' num2str(V(1)) ',' num2str(V(2)) ... 
%                                    ') & (' num2str(V(3)) ',' num2str(V(4)) ')'])
% colormap gray
% hold on
% quiver(CUT_OFF + 1,CUT_OFF + 1,V(1),V(2),'g','autoscale','off')
% quiver(CUT_OFF + 1,CUT_OFF + 1,V(3),V(4),'g','autoscale','off')
% plot(spots(1:2:end) - (WIDTH - 1)/2 + CUT_OFF,spots(2:2:end) - (HEIGHT - 1)/2 + CUT_OFF,'r+')
% pause(0.1)

end