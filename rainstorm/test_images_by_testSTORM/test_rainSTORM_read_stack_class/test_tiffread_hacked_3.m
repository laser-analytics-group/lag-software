tic
% FileTif='e:\TAMOP\scripts\rainSTORM\temp\test_images_by_testSTORM\test_myImage_class\Offset_test01.tif';
FileTif='e:\TAMOP\scripts\rainSTORM\test_images\2011_3_18_HeLa_Actin\HeLa_Actin_642ex_halfTirf_area1b.tif ';
warning('off')
FileID = tifflib('open',FileTif,'r');
meta = tifflib('retrieveMetadata',FileID);
config = meta.PlanarConfiguration;
h = meta.ImageLength;
w = meta.ImageWidth;
spp = meta.SamplesPerPixel;
number_of_frames=tifflib('numberOfStrips',FileID);
imageSize=[h w number_of_frames];
imageData=zeros(imageSize,'uint16');
rps = meta.RowsPerStrip;
rps = min(rps,h);

for i=0:number_of_frames-1
    tifflib('setDirectory',FileID,i);
    rps = min(rps,nImage);
    for r = 1:rps:nImage
        row_inds = r:min(nImage,r+rps-1);
        stripNum = tifflib('computeStrip',FileID,r-1);
        imageData(row_inds,:,i+1) = tifflib('readEncodedStrip',FileID,stripNum-1);
    end
end

% tifflib('close',FileID);
warning('on')
toc


%%

for qwe=1:100
    imagesc(imageData(:,:,qwe));
    title(num2str(qwe))
    drawnow
end