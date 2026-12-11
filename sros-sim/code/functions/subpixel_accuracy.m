% subpixel_accuracy.m
%
% Shifts an image in Fourier space with subpixel accuracy 
% via real space phase gradients and correlates it (see e.g. Gustafsson).
%
% @param: vector [kx, ky],      shift vector
% @param: zero_fft 2D-array,    zero order component in Fourier space
% @param: first_real 2D-array,  first order component in real space
% @result result double,        xcorr value of tau = 0;
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 08/05/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function result = subpixel_accuracy(vector,zero_fft,first_real)

% create coordinate grid
[HEIGHT, WIDTH] = size(zero_fft);
[Y,X] = ndgrid(1:HEIGHT,1:WIDTH);

% shift and Fourier transform first order component
first_fft = fft2(edge_mixing(first_real .* ... 
    exp(1i*2*pi*(X*vector(1)/WIDTH + Y*vector(2)/HEIGHT))));

% cross-correlation without shift (tau = 0)
result = -abs(sum(sum((zero_fft) .* (first_fft))));

end