% HT.m
%
% Transpose of H.
%
% @param: raw_data 3D-array,     measurement(y,x,s)
% @param: illumination 3D-array, illumination (y,x,s)
% @param: otf 2D-array,          Optical transfer function(y,x)
% @result: combined 2D-array,    Super-resolution estimate(y,x)
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 20/05/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function combined = HT(raw_data,illumination,otf)

[HEIGHT,WIDTH,SHIFTS] = size(raw_data);
combined = zeros(HEIGHT,WIDTH);
for s = 1:SHIFTS
    TEMP = fftshift(fft2(edge_mixing(raw_data(:,:,s))));
    
    temp = abs(ifft2(TEMP.*otf));
    
    combined = combined + temp.*illumination(:,:,s);
end

end % end 'function'