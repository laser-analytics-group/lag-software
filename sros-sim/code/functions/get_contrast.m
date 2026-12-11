% get_contrast.m
%
% Estimates the SIM illumination pattern contrast s in one orientation by
% comparing separated frequency bands.
%
% @param: illumination struct,    illumination k-vectors (kx,ky,phi)
% @param: raw_fft 3D-array,       filtered fft sim data (Y,X,PHASES)
% @param: OTF_sectioned 2D-array, sectionend OTF (same size as a raw image)
% @param: method,                 method of comparison
% @result illumination struct,    illumination parameters (kx,ky,phi,s)
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 10/02/2016
% Copyright 2016. Refer to 00_license.txt for details.
%
% v1.1

function illumination = get_contrast(illumination,raw_fft,OTF_sectioned,method)

% estimate proportionality constant s between frequency bands
% using method 1,2, or 3;            

switch method
    case 1
        % Gustaffson method
        A = circshift(OTF_sectioned,[-round(illumination.vector(2)) ...
            round(-illumination.vector(1))]).*raw_fft(:,:,1);
        B = circshift(raw_fft(:,:,2),[-round(illumination.vector(2)) ...
            round(-illumination.vector(1))]).*OTF_sectioned;

        s = (0.5./(sum(sum(conj(A).*B))./sum(sum(abs(A).^2))));
    case 2
        % additional sectioning of zero order
        A = circshift(OTF_sectioned,[-round(illumination.vector(2)) ...
            round(-illumination.vector(1))]).*raw_fft(:,:,1).*OTF_sectioned;
        B = circshift(raw_fft(:,:,2).*OTF_sectioned,[-round(illumination.vector(2)) ...
            round(-illumination.vector(1))]).*OTF_sectioned;

        s = (0.5./(sum(sum(conj(A).*B))./sum(sum(abs(A).^2))));
    case 3
        % direct inversion approach
        A = circshift(OTF_sectioned,[-round(illumination.vector(2)) ...
            round(-illumination.vector(1))]).*raw_fft(:,:,1).*OTF_sectioned;
        B = circshift(raw_fft(:,:,2).*OTF_sectioned,[-round(illumination.vector(2)) ...
            round(-illumination.vector(1))]).*OTF_sectioned;

        C = A./B;

        C(abs(C)>10) = NaN;

        C = 1./C;

        s = nanmean(C(:));
    otherwise
        s = 1;
end

illumination.s = s;

end