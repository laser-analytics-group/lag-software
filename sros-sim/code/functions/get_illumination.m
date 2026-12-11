% get_illumination.m
%
% Estimates the SIM illumination pattern in one orientation by peak search
% and cross-correlation of separated Fourier components (via phase Fourier
% transform (Gustafsson method)) and it's sine phase by inverse Fourier 
% transform of the sine's angle value in Fourier space (Shroff method) or 
% by filtered auto-correlation (Wicker method).
% Afterwards these parameters are refined by subpixel cross-correlation 
% maximation (Gustafsson method) for the wave-vector and by filtered 
% auto-correlation for the sine phases (Wicker method).
%
% @param: raw_data 3D-array,      raw sim data (Y,X,PHASES)
% @param: OTF 2D-array,           OTF (same size as a raw image)
% @result illumination struct,    illumination parameters (kx,ky,phi)
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 09/05/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function illumination = get_illumination(raw_data,OTF)

[HEIGHT, WIDTH, PHASES] = size(raw_data);

%% pre-processing
% normalise raw data
raw_data = raw_data./max(raw_data(:));

separated_fft = fftshift(fftn(raw_data));

% mask data
zero_order = separated_fft(:,:,2).*OTF;
first_order = separated_fft(:,:,3).*(1-OTF);

h_fig = figure('units','normalized','outerposition',[0 0 1 1]);
subplot(1,2,1)
imagesc(-WIDTH/2:WIDTH/2-1,-HEIGHT/2:HEIGHT/2-1,log(1+abs(zero_order)))
axis image
zoom(4)
title('Zero-order')
subplot(1,2,2)
imagesc(-WIDTH/2:WIDTH/2-1,-HEIGHT/2:HEIGHT/2-1,log(1+abs(first_order)))
axis image
title('Zoom onto the zero order peak and confirm by pressing ENTER')
zoom on
try waitfor(gcf,'CurrentCharacter',13), catch, waitfor(gcf,'CurrentCharacter',char(13)), end
title('Mark the zero order peak')
[x_pos, y_pos] = ginput(1);
kx = round(x_pos);
ky = round(y_pos);
illumination.vector = [kx, ky];

disp(['initial: wave-vector = (' num2str(illumination.vector(1)) ',' num2str(illumination.vector(2)) ')'])

first_order_masked = circshift(first_order,[-ky -kx]).*OTF;

%% refine the wave-vector using cross-correlations
crosscorrelation = conv2(abs(zero_order),...
    abs(first_order_masked(end:-1:1,end:-1:1)));

[~, max_pos] = max(crosscorrelation(:));
[y_pos, x_pos] = ind2sub(size(crosscorrelation),max_pos);
d_kx = round(x_pos - WIDTH);
d_ky = round(y_pos - HEIGHT);

% refine the illumination parameters
kx = kx-d_kx;
ky = ky-d_ky;

illumination.vector = [kx, ky];

%% find phase to refine component separation
phase = zeros(PHASES,1);
for m = 1:PHASES
    raw_fft = fftshift(fft2(raw_data(:,:,m))).*conj(OTF);
    x_corr = sum(sum(raw_fft.*conj(circshift(raw_fft,[-ky -kx]))));
    phase(m) = -angle(x_corr);
end
illumination.phase = unwrap(phase);

disp(['coarse:  wave-vector = (' num2str(illumination.vector(1)) ',' num2str(illumination.vector(2)) ')  ' ...
      'phases = [' num2str(illumination.phase(1) - illumination.phase(2)) ',' 9 ...
                   num2str(illumination.phase(2) - illumination.phase(2)) ',' 9 ...
                   num2str(illumination.phase(3) - illumination.phase(2)) ']'])

%% determine wave-vector with sub-pixel accuracy using real space shifts
% prepare components
[KY,KX] = ndgrid(1:HEIGHT,1:WIDTH);
components = split_components(illumination,fftshift(fft2(raw_data)));
zero_fft = components(:,:,1);
first_real = ifft2(components(:,:,2)).* ... 
    exp(-1i*2*pi*(KX*illumination.vector(1)/WIDTH + KY*illumination.vector(2)/HEIGHT));

% find maximum
[vector] = fminsearch(@(vector) subpixel_accuracy(vector,zero_fft,first_real),[0,0]);
illumination.vector = illumination.vector - vector;

%% refine phase to optimise component separation
phase = zeros(PHASES,1);
for m = 1:PHASES
    raw_fft = fftshift(fft2(raw_data(:,:,m))).*conj(OTF);
    raw_fft2 = fftshift(fft2(ifft2(ifftshift(raw_fft)).* ... 
        exp(-1i*2*pi*(KX*illumination.vector(1)/WIDTH + ... 
                      KY*illumination.vector(2)/HEIGHT))));
    x_corr = sum(sum(raw_fft.*conj(raw_fft2)));
    phase(m) = -angle(x_corr);
end
illumination.phase = unwrap(phase);

%% visualize
disp(['fine:    wave-vector = (' num2str(illumination.vector(1)) ',' num2str(illumination.vector(2)) ')  ' ...
      'phases = [' num2str(illumination.phase(1) - illumination.phase(2)) ',' 9 ...
                   num2str(illumination.phase(2) - illumination.phase(2)) ',' 9 ...
                   num2str(illumination.phase(3) - illumination.phase(2)) ']'])
disp('----------------------------')
close(h_fig)
end
