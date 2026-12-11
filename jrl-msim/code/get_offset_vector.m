% get_offset_vector.m
% 
% This function extracts the offset-vector that defines the illumination
% pattern position in real space using a gradient descent approach.
%
% @param:   raw_data 2D-array,      first MSIM image (y,x,1)
% @param:   base_vectors 2D-array,  base-vectors ([x1;y1],[x2;y2])
% @result:  offset_vector [x,y],    offset-vector
%
% Author: Florian Stroehl, flo.stroehl@googlemail.com, 29/05/2014
% Copyright 2014. Refer to 00_license.txt for details.
%
% v1.0

function [offset_vector] = get_offset_vector(raw_data,base_vectors)

[HEIGHT,WIDTH] = size(raw_data);

raw_data = medfilt2(raw_data);

%% build illumination pattern
WINDOWSIZE = round(mean([sqrt(base_vectors(1,1)^2 + base_vectors(2,1)^2),...
                         sqrt(base_vectors(1,2)^2 + base_vectors(2,2)^2)]));
MULTIPLES = 2*ceil(sqrt(HEIGHT^2 + WIDTH^2)/WINDOWSIZE);
SPOTS = 0;
SPOT_VISITED = zeros(HEIGHT,WIDTH);
for m = -MULTIPLES:MULTIPLES
    for n = -MULTIPLES:MULTIPLES
        
        vec = m*base_vectors(:,1) + n*base_vectors(:,2);
        
        if (round(vec(1)) > 0) && (round(vec(1)) <= WIDTH) && ... 
           (round(vec(2)) > 0) && (round(vec(2)) < HEIGHT)
            if SPOT_VISITED(round(vec(2)),round(vec(1))) == false
                SPOT_VISITED(round(vec(2)),round(vec(1))) = true;
                SPOTS = SPOTS + 1;
                spots(1,SPOTS) = vec(1);
                spots(2,SPOTS) = vec(2);
            end             
        end
        
    end
end

%% extract sub-images centered at peaks
sub_image = zeros(WINDOWSIZE,WINDOWSIZE,SPOTS);
[X,Y] = meshgrid(1:WIDTH,1:HEIGHT);
no_DC = erase_DC(raw_data);
h = waitbar(0,'Calculating offset-vector ...');
for p = 1:SPOTS

   [Xq,Yq] = meshgrid(linspace(spots(1,p),spots(1,p)+WINDOWSIZE,WINDOWSIZE),...
                       linspace(spots(2,p),spots(2,p)+WINDOWSIZE,WINDOWSIZE));
    sub_image(:,:,p) = interp2(X,Y,no_DC,Xq,Yq,'linear',0);
    
    waitbar(p/SPOTS,h)
    
end
close(h)

%% use the maximum value to estimate the offset-vector
[X,Y] = meshgrid(1:WINDOWSIZE,1:WINDOWSIZE);
SUBPIXEL = 100;
[Xq,Yq] = meshgrid(linspace(1,WINDOWSIZE,SUBPIXEL*WINDOWSIZE),...
                   linspace(1,WINDOWSIZE,SUBPIXEL*WINDOWSIZE));
mean_sub_image = interp2(X,Y,mean(sub_image,3),Xq,Yq,'cubic');
[~, MAXIMUM_POSITION] = max(mean_sub_image(:));
[max_y, max_x] = ind2sub(size(mean_sub_image),MAXIMUM_POSITION);

offset_vector(1,1) = (max_x)/SUBPIXEL;
offset_vector(2,1) = (max_y)/SUBPIXEL;

%% show
% figure()
% imagesc(raw_data)
% title(['offset-vector: (' num2str(offset_vector(1)) ',' num2str(offset_vector(2)) ')'])
% axis image
% axis off
% colormap gray
% hold on
% quiver(spots(1,1),spots(2,1),offset_vector(1),offset_vector(2),'g','autoscale','off')
% for p = 1:SPOTS
%     plot(spots(1,p),spots(2,p),'b+');
%     plot(spots(1,p)+offset_vector(1),spots(2,p)+offset_vector(2),'r+');
% end
% pause(0.01)

end