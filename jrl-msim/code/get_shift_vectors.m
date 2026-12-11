% get_shift_vectors.m
% 
% This function extracts the shift-vectors that define the illumination
% pattern sweep in real space using the phase information in Fourier space.
%
% @param:   raw_data 3D-array,              MSIM images (y,x,s)
% @param:   fourier_vectors 2D-array,       fourier-vectors ([kx1;ky1],[kx2;ky2])
% @param:   base_vectors 2D-array,          base-vectors ([x1;y1],[x2;y2])
% @param:   SHIFTS_FAST int,                number of shifts in fast
%                                              direction [optional]
% @param:   manual_shift_initial 2D-array,  manual input of shift-vectors  
%                                              as initial value [optional]
% @result:  shift_vectors 2D-array,         shift-vectors ([xf;yf],[xs;ys])
% @result:  SHIFTS_FAST int,                number of shifts in fast direction
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 20/06/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function [shift_vectors,SHIFTS_FAST] = get_shift_vectors(raw_data,...
    fourier_vectors,base_vectors,SHIFTS_FAST,manual_shift_initial)

[HEIGHT,WIDTH,SHIFTS] = size(raw_data);

%% Fourier transform
raw_fft = zeros(HEIGHT,WIDTH,SHIFTS);
h = waitbar(0,'Calculating shift-vectors ...');
for s = 1:SHIFTS
    raw_fft(:,:,s) = fft2(edge_mixing(raw_data(:,:,s)));
    waitbar(s/SHIFTS,h)
end
close(h)

%% Create Fourier lattice
RADIUS_0 = mean([sqrt(fourier_vectors(1,1)^2 + fourier_vectors(2,1)^2),...
                 sqrt(fourier_vectors(1,2)^2 + fourier_vectors(2,2)^2)]);
CUT_OFF = 4 * RADIUS_0;
MULTIPLES = 5;
SPOTS = 0;
SPOT_VISITED = zeros(HEIGHT,WIDTH);
for m = -MULTIPLES:MULTIPLES
    for n = -MULTIPLES:MULTIPLES
        
        vec = m*fourier_vectors(:,1) + n*fourier_vectors(:,2) + [1;1];

        RADIUS = sqrt((vec(1))^2 + (vec(2))^2);

        if RADIUS < CUT_OFF && round(vec(1)) > 0 && round(vec(2)) > 0 && (n ~= 0 || m ~= 0)
            if SPOT_VISITED(round(vec(2)),round(vec(1))) == false
                
                SPOT_VISITED(round(vec(2)),round(vec(1))) = true;
                SPOTS = SPOTS + 1;
                spots(1,SPOTS) = round(vec(1));
                spots(2,SPOTS) = round(vec(2));
                
            end
        end
        
    end
end

%% determine shift sequence [how many fast shifts and how many slow shifts]
phases = zeros(SHIFTS,SPOTS);
phases_normalised = zeros(SHIFTS,SPOTS);
for p = 1:SPOTS
    for s = 1:SHIFTS
        phases(s,p) = angle(raw_fft(spots(2,p),spots(1,p),s));
    end
    phases(:,p) = unwrap(phases(:,p));
    phases_normalised(:,p) = abs(phases(:,p))/max(abs(phases(:,p)));
end

if SHIFTS_FAST == -1
    [~, phases_maximum] = max(phases_normalised(1,:));
    phases_derivative = phases_normalised(2:end,phases_maximum) - ...
        phases_normalised(1:end-1,phases_maximum);
    phases_derivative = phases_derivative/max(phases_derivative(:));

    [~, peak_locations] = findpeaks(phases_derivative,'THRESHOLD',0.5);

    SHIFTS_FAST = round(mean(peak_locations(2:end) - peak_locations(1:end-1)));
    SHIFTS_SLOW = SHIFTS/SHIFTS_FAST;
else
    SHIFTS_SLOW = SHIFTS/SHIFTS_FAST;
end

disp(['Shifts:                          ' ... 
        num2str(SHIFTS_FAST) ' x ' num2str(SHIFTS_SLOW)])

%% use phases to determine the shift-vectors by solving P = M S
% Erase starting phase and construct vector P of phases
phases_2 = phases(2:end,:) - repmat(phases(1,:),SHIFTS-1,1);
P = phases_2(:);

% Create measurement matrix M
M = zeros(SPOTS*(SHIFTS-1),4);
for p = 1:SPOTS
    slow = 0;
    for fast = 1:SHIFTS-1
        if mod((fast),SHIFTS_FAST) == 0
            slow = slow + 1;
        end
        M((p-1)*(SHIFTS-1) + fast,1) = -2*pi*spots(1,p)/WIDTH*fast;
        M((p-1)*(SHIFTS-1) + fast,2) = -2*pi*spots(1,p)/WIDTH*slow;
        M((p-1)*(SHIFTS-1) + fast,3) = -2*pi*spots(2,p)/HEIGHT*fast;
        M((p-1)*(SHIFTS-1) + fast,4) = -2*pi*spots(2,p)/HEIGHT*slow;
    end   
end

% Solve equation system for shifts S = [fast_x, slow_x, fast_y, slow_y]
S = linsolve(M,P);

shift_vectors(1,1) = S(1);
shift_vectors(2,1) = S(3);
shift_vectors(1,2) = S(2);
shift_vectors(2,2) = S(4);

disp(['Estimate shift-vectors:          ' ... 
    '(' num2str(shift_vectors(1,1)) ',' num2str(shift_vectors(2,1)) ') & ' ...
    '(' num2str(shift_vectors(1,2)) ',' num2str(shift_vectors(2,2)) ')'])

%% manual estimate input
if manual_shift_initial ~= -1;
    shift_vectors = manual_shift_initial;
else
    h_fig = figure('units','normalized','outerposition',[0 0 1 1]);
    imagesc(raw_data(:,:,SHIFTS_FAST))
    axis image
    colormap gray
    zoom(3)
    title('Please mark a prominent spot for shift-vector estimation')
    pause(0.5)
    [x_i12,y_i12] = ginput(1);
    
    imagesc(raw_data(:,:,SHIFTS_FAST-1))
    axis image
    colormap gray
    zoom(3)
    hold on
    plot(x_i12,y_i12,'redx')
    plot(x_i12 - shift_vectors(1,1),y_i12 - shift_vectors(2,1),'greeno')
    plot(x_i12 + shift_vectors(1,2) + shift_vectors(1,1),y_i12 + shift_vectors(2,2) + shift_vectors(2,1),'greeno')
    xlabel('estimated locations are encirceled in green')
    hold off
    title('Please mark that spot again')
    pause(0.5)
    [x_i11,y_i11] = ginput(1);
    shift_vectors(1,1) = x_i12 - x_i11;
    shift_vectors(2,1) = y_i12 - y_i11;
    
    imagesc(raw_data(:,:,SHIFTS_FAST+1))
    axis image
    colormap gray
    zoom(3)
    hold on
    plot(x_i12,y_i12,'redx')
    plot(x_i11,y_i11,'redx')
    plot(x_i12 - shift_vectors(1,1),y_i12 - shift_vectors(2,1),'greeno')
    plot(x_i12 + shift_vectors(1,2) + shift_vectors(1,1),y_i12 + shift_vectors(2,2) + shift_vectors(2,1),'greeno')
    xlabel('estimated locations are encirceled in green')
    hold off
    title('The spot shifted again. Please mark it once more')
    pause(0.5)
    [x_i23,y_i23] = ginput(1);
    shift_vectors(1,2) = x_i23 - x_i12 - shift_vectors(1,1);
    shift_vectors(2,2) = y_i23 - y_i12 - shift_vectors(2,1);
    
    close(h_fig)
end

%% correct shift vectors using base vectors
shift_vec_fast = SHIFTS_FAST*shift_vectors(:,1);
shift_vec_slow = SHIFTS_SLOW*shift_vectors(:,2);

i_max = 0;
for m = -4:4
    for n = -4:4
        i_max = i_max + 1;
        base_vec(:,i_max) = m*base_vectors(:,1)/2 + n*base_vectors(:,2)/2;
    end
end

error_vector_fast = zeros(2,i_max);
modulus_fast = zeros(1,i_max);
error_vector_slow = zeros(2,i_max);
modulus_slow = zeros(1,i_max);

for i = 1:i_max
    error_vector_fast(:,i) = base_vec(:,i) - shift_vec_fast;
    modulus_fast(i) = error_vector_fast(1,i)^2 + error_vector_fast(2,i)^2;
    error_vector_slow(:,i) = base_vec(:,i) - shift_vec_slow;
    modulus_slow(i) = error_vector_slow(1,i)^2 + error_vector_slow(2,i)^2;
end

% figure()
% hold on
% for i = 1:i_max
%     quiver(0,0,base_vec(1,i),base_vec(2,i),'r');
% end
% quiver(0,0,shift_vec_fast(1),shift_vec_fast(2),'b')
% quiver(0,0,shift_vec_slow(1),shift_vec_slow(2),'g')
% axis image

[~, min_pos_fast] = min(modulus_fast);
[~, min_pos_slow] = min(modulus_slow);
shift_vectors(:,1) = base_vec(:,min_pos_fast)/(SHIFTS_FAST);
shift_vectors(:,2) = base_vec(:,min_pos_slow)/(SHIFTS_SLOW);

disp(['Refined shift-vectors:           ' ... 
    '(' num2str(shift_vectors(1,1)) ',' num2str(shift_vectors(2,1)) ') & ' ...
    '(' num2str(shift_vectors(1,2)) ',' num2str(shift_vectors(2,2)) ')'])

%% show
% figure()
% imagesc(round(WIDTH/2 + 1 - CUT_OFF):round(WIDTH/2 + 1 + CUT_OFF), ...
%         round(HEIGHT/2 + 1 - CUT_OFF):round(HEIGHT/2 + 1 + CUT_OFF), log(1+abs(raw_fft( ... 
%         round(HEIGHT/2 + 1 - CUT_OFF):round(HEIGHT/2 + 1 + CUT_OFF), ...
%         round(WIDTH/2 + 1 - CUT_OFF):round(WIDTH/2 + 1 + CUT_OFF),1))))
% axis image
% axis off
% colormap gray
% hold on
% plot(spots(1,:),spots(2,:),'r+')
% plot(spots(1,:),spots(2,:),'b-')
% plot(spots(1,1),spots(2,1),'wo')

% figure()
% quiver(0,0,shift_vectors(1,1),shift_vectors(2,1),'r')
% hold on
% quiver(0,0,shift_vectors(1,2),shift_vectors(2,2),'g')
% axis([-2 2 -2 2])

end