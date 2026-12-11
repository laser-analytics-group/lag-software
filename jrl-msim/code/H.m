% H.m
%
% Creates MSIM raw data from a super-resolution estimate image.
%
% @param: estimate 2D-array,     Super-resolution estimate(y,x)
% @param: illumination 3D-array, illumination (y,x,s)
% @param: otf 2D-array,          Optical transfer function(y,x)
% @result: measurement 3D-array, estimated measurement(y,x,s)
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 20/05/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function measurement = H(estimate,illumination,otf)

[HEIGHT,WIDTH,SHIFTS] = size(illumination);
measurement = zeros(HEIGHT,WIDTH,SHIFTS);
for s = 1:SHIFTS
    temp = estimate.*illumination(:,:,s);
    
    TEMP = fftshift(fft2(edge_mixing(temp)));
    
    measurement(:,:,s) = abs(ifft2(TEMP.*otf));
end

end % end 'function'
