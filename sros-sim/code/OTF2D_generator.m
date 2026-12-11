% OTF2D.m
% author: Kevin O'Holleran
% modified by Florian Stroehl
%
% Description: creates a 2D OTF for an incoherent imaging system with an
% incoherent cutoff given by r0. This equation is taken from Fourier Optics
% by Goodman.
% 
% param r0 double, incoherent cutoff as ratio of matrix width
% paran n integer, for creating (n x n) matrix

n = 1024;
r0 = 0.5;

kx = linspace(-2,2,n);
[kY, kX] = ndgrid(kx,kx);
[ang,mag] = cart2pol(kX,kY);

idx = mag <= 2*r0;
OTF = zeros(n,n);
dum =  2/pi*(acos(mag/(2*r0)) - (mag/(2*r0)).*sqrt(1-(mag/(2*r0)).^2));
OTF(idx) = dum(idx);

OTF = OTF./max(OTF(:));

figure()
surf(OTF*n)
shading interp
axis image

imwrite(OTF,'OTF.tif')