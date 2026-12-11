% split_components.m
%
% Splits the SIM frequency components via MATRIX inversion using the 
% weighed phases of the sine illumination. (e.g. described in Wicker (2009))
%           D = M * S   ->    S = inv(M) * D
% or via FOURIER transform along the phase direction (e.g. described in 
% Gustafsson (2008))
%
% @param: illumination struct,    illumination.phase contains sine phases
% @param: raw_ftt 3D-array,       raw fourier sim data (kx,ky,m)
% @param: a double,               weight
% @param: mode string,            'matrix' or 'fourier'
% @result components 3D-array,    split components (kx,ky,m)
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 08/05/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function components = split_components(illumination,raw_fft,a,mode)

[HEIGHT,WIDTH,PHASES] = size(raw_fft);

if nargin < 4
    mode = 'matrix';
end

switch mode
    
    % via matrix inversion [only for PHASES = 3 & ORIENTATIONS = 3]
    case 'matrix'
        % prepare matrix components
        phase = zeros(PHASES,1);
        for m = 1:PHASES % order is [0 1 -1]
            phase(m) = exp(1i * (illumination.phase(m)));
        end
        
        if nargin < 3
            a = 2; % [2, if contrast is perfect]
        end
        
        % set up phase matrix (zero-order has double weight)
        M = 1/a*[a phase(1) 1./phase(1) ;
                 a phase(2) 1./phase(2) ;
                 a phase(3) 1./phase(3)];

        % invert matrix
        Mi = pinv(M);

        % multiply matrix with measurement vector
        components = zeros(HEIGHT,WIDTH,PHASES);
        for m = 1:PHASES % order is [0 1 -1]
            for mm = 1:PHASES % order is [0 1 -1]
                components(:,:,m) = components(:,:,m) + ...
                    Mi(m,mm) * raw_fft(:,:,mm);
            end
        end
        
    % via fft along phase direction
    case 'fourier'
        components = fft(raw_fft,[],3);
        
    % default is via Fourier transform
    otherwise
        components = fft(raw_fft,[],3);
        
end

%% show split components
% figure()
% ind = 0;
% for m = 1:PHASES
% 
%     ind = ind + 1;
%     subplot(1,3,ind)
%     imagesc(log(1 + abs(components(:,:,m))))
%     colormap gray
%     axis image
%     axis off
%     
% end

end