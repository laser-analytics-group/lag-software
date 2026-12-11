% erase_DC.m
%
% Subtracts the floating mean to mask out the central part of Fourier space.
%
% @param: image 2D-array,         input image
% @param: WINDOWSIZE int,         filter size
% @result result 2D-array,        processed image
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 22/04/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function result = erase_DC(image,WINDOWSIZE)

if nargin < 2
    WINDOWSIZE = 3;
end

% mirror-padding
temp = [image(WINDOWSIZE:-1:1,WINDOWSIZE:-1:1), ...
        image(WINDOWSIZE:-1:1,:), ... 
        image(WINDOWSIZE:-1:1,end:-1:end-(WINDOWSIZE-1)); ... 
        image(:,WINDOWSIZE:-1:1), image, image(:,end:-1:end-(WINDOWSIZE-1)); ...
        image(end:-1:end-(WINDOWSIZE-1),WINDOWSIZE:-1:1), ...
        image(end:-1:end-(WINDOWSIZE-1),:), ...
        image(end:-1:end-(WINDOWSIZE-1),end:-1:end-(WINDOWSIZE-1))];

% large mean-filter
mean_of_image = filter2(ones(WINDOWSIZE)/WINDOWSIZE^2,temp,'same');

% mean_of_image = mean_of_image./max(mean_of_image(:));

% remove mean
result = image - mean_of_image((WINDOWSIZE+1):end-WINDOWSIZE, ... 
                              (WINDOWSIZE+1):end-WINDOWSIZE);
                          

end