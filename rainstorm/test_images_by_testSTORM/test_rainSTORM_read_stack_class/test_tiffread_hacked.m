% http://www.matlabtips.com/how-to-load-tiff-stacks-fast-really-fast/

tic
% FileTif='e:\TAMOP\scripts\rainSTORM\temp\test_images_by_testSTORM\test_myImage_class\Offset_test01.tif';
FileTif='e:\TAMOP\scripts\rainSTORM\test_images\2011_3_18_HeLa_Actin\HeLa_Actin_642ex_halfTirf_area1b.tif';
InfoImage=imfinfo(FileTif);
mImage=InfoImage(1).Width;
nImage=InfoImage(1).Height;
NumberImages=length(InfoImage);
FinalImage=zeros(nImage,mImage,NumberImages,'uint16');
warning 'off'
FileID = tifflib('open',FileTif,'r');
rps = tifflib('getField',FileID,Tiff.TagID.RowsPerStrip);
for i=0:NumberImages-1
    tifflib('setDirectory',FileID,i);
    rps = min(rps,nImage);
    for r = 1:rps:nImage
        row_inds = r:min(nImage,r+rps-1);
        stripNum = tifflib('computeStrip',FileID,r-1);
        FinalImage(row_inds,:,i+1) = tifflib('readEncodedStrip',FileID,stripNum-1);
    end
end
warning 'on'
tifflib('close',FileID);
toc


%%

% % for qwe=1:100
% %     imagesc(FinalImage(:,:,qwe));
% %     title(num2str(qwe))
% %     drawnow
% % end