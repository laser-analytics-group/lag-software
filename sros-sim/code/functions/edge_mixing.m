% edge_mixing.m
% 
% This function blurs and intermixes opposing edges with successive
% apodisation to reduce artifacts in Fourier transformations.
% This works with vectors, matrices, and 3D-arrays.
%
% This procedure is based on an idea by Rainer Heintzmann (IPTH Jena) to
% enhance quality of SIM reconstructions.
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 11/04/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function [array] = edge_mixing(array,apodisation_distance)

% differentiate vectors, matrices, and 3D-arrays
dimensions = size(squeeze(size(array)),2);
if dimensions == 2
    if size(array,1) == 1 || size(array,2) == 1
        dimensions = 1;
    end
end

% size of cosine-apodisation window
if nargin < 2
    apodisation_distance = 10;
end

% mixing
switch dimensions
    case 1
        mean_value = (array(1)+array(end))/2;
        mixing_function1 = (cos(linspace(-pi/2,0,apodisation_distance)));
        mixing_function2 = (cos(linspace(0,pi/2,apodisation_distance)));
        array(1:apodisation_distance) = array(1:apodisation_distance).*(mixing_function1) + ... 
                (ones(1,apodisation_distance)*mean_value).*(1-mixing_function1);
        array(end-apodisation_distance+1:end) = array(end-apodisation_distance+1:end).*(mixing_function2) + ... 
                (ones(1,apodisation_distance)*mean_value).*(1-mixing_function2);
    case 2
        gaussFilter = gausswin(5);
        gaussFilter = gaussFilter / sum(gaussFilter); 
        
        mean_value = conv((array(:,1)+array(:,end))/2, gaussFilter, 'same');
        [mixing_function1, ~] = meshgrid(cos(linspace(-pi/2,0,apodisation_distance)), linspace(1,1,size(array,1)));
        [mixing_function2, ~] = meshgrid(cos(linspace(0,pi/2,apodisation_distance)), linspace(1,1,size(array,1)));
        array(:,1:apodisation_distance) = array(:,1:apodisation_distance).*(mixing_function1) + ... 
                (mean_value*linspace(1,1,apodisation_distance)).*(1-mixing_function1);
        array(:,end-apodisation_distance+1:end) = array(:,end-apodisation_distance+1:end).*(mixing_function2) + ... 
                (mean_value*linspace(1,1,apodisation_distance)).*(1-mixing_function2);
            
        mean_value = conv((array(1,:)+array(end,:))/2, gaussFilter, 'same');
        [mixing_function1, ~] = meshgrid(cos(linspace(-pi/2,0,apodisation_distance)), linspace(1,1,size(array,2)));
        [mixing_function2, ~] = meshgrid(cos(linspace(0,pi/2,apodisation_distance)), linspace(1,1,size(array,2)));
        array(1:apodisation_distance,:) = array(1:apodisation_distance,:).*(mixing_function1') + ... 
                (linspace(1,1,apodisation_distance)'*mean_value).*(1-mixing_function1');
        array(end-apodisation_distance+1:end,:) = array(end-apodisation_distance+1:end,:).*(mixing_function2') + ... 
                (linspace(1,1,apodisation_distance)'*mean_value).*(1-mixing_function2');
    case 3
        gaussFilter = gausswin(5);
        gaussFilter = gaussFilter / sum(gaussFilter); 
        mean_value = conv2((array(:,:,1)+array(:,:,end))/2, gaussFilter, 'same');
        [~, ~, mixing_function1] = meshgrid(linspace(1,1,size(array,2)), linspace(1,1,size(array,1)), cos(linspace(-pi/2,0,apodisation_distance)));
        [~, ~, mixing_function2] = meshgrid(linspace(1,1,size(array,2)), linspace(1,1,size(array,1)), cos(linspace(0,pi/2,apodisation_distance)));        
        array(:,:,1:apodisation_distance) = array(:,:,1:apodisation_distance).*(mixing_function1) + ... 
                (repmat(mean_value,[1,1,apodisation_distance])).*(1-mixing_function1);
        array(:,:,end-apodisation_distance+1:end) = array(:,:,end-apodisation_distance+1:end).*(mixing_function2) + ... 
                (repmat(mean_value,[1,1,apodisation_distance])).*(1-mixing_function2);
            
        mean_value = conv2(squeeze(array(:,1,:)+array(:,end,:))/2, gaussFilter, 'same');
        [mixing_function1, ~, ~] = meshgrid(cos(linspace(-pi/2,0,apodisation_distance)), linspace(1,1,size(array,1)), linspace(1,1,size(array,3)));
        [mixing_function2, ~, ~] = meshgrid(cos(linspace(0,pi/2,apodisation_distance)), linspace(1,1,size(array,1)), linspace(1,1,size(array,3)));
        array(:,1:apodisation_distance,:) = array(:,1:apodisation_distance,:).*(mixing_function1) + ... 
                (permute(repmat(mean_value,[1,1,apodisation_distance]),[1,3,2])).*(1-mixing_function1);
        array(:,end-apodisation_distance+1:end,:) = array(:,end-apodisation_distance+1:end,:).*(mixing_function2) + ... 
                (permute(repmat(mean_value,[1,1,apodisation_distance]),[1,3,2])).*(1-mixing_function2);
            
        mean_value = conv2(squeeze(array(1,:,:)+array(end,:,:))/2, gaussFilter, 'same');
        [~, mixing_function1, ~] = meshgrid(linspace(1,1,size(array,2)),cos(linspace(-pi/2,0,apodisation_distance)), linspace(1,1,size(array,3)));
        [~, mixing_function2, ~] = meshgrid(linspace(1,1,size(array,2)), cos(linspace(0,pi/2,apodisation_distance)), linspace(1,1,size(array,3)));
        array(1:apodisation_distance,:,:) = array(1:apodisation_distance,:,:).*(mixing_function1) + ... 
                (permute(repmat(mean_value,[1,1,apodisation_distance]),[3,1,2])).*(1-mixing_function1);
        array(end-apodisation_distance+1:end,:,:) = array(end-apodisation_distance+1:end,:,:).*(mixing_function2) + ... 
                (permute(repmat(mean_value,[1,1,apodisation_distance]),[3,1,2])).*(1-mixing_function2);
            
end
end