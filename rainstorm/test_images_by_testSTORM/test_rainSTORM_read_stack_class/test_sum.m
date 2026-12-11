global rainSTORM_raw_stack
raw_size=size(rainSTORM_raw_stack);
tic
sumFrame = zeros(raw_size(1:2),'uint32');
for lpIm = 1:raw_size(3);
    myFrame = uint32(rainSTORM_raw_stack(:,:,lpIm));
    sumFrame = sumFrame + myFrame;
end
toc

tic
sumFrame2=uint32(sum(rainSTORM_raw_stack,3));
toc

tic
sumFrame3=sum(rainSTORM_raw_stack,3);
toc
