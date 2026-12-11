tic
% FileTif='e:\TAMOP\scripts\rainSTORM\temp\test_images_by_testSTORM\test_myImage_class\Offset_test01.tif';
FileTif='e:\TAMOP\scripts\rainSTORM\test_images\2011_3_18_HeLa_Actin\HeLa_Actin_642ex_halfTirf_area1b.tif';
% InfoImage=imfinfo(FileTif);
% mImage=InfoImage(1).Width;
% nImage=InfoImage(1).Height;
% NumberImages=length(InfoImage);
% FinalImage=zeros(nImage,mImage,NumberImages,'uint16');
warning 'off'
TifLink = Tiff(FileTif, 'r');
imageData = imread(TifLink);
TifLink.close();
warning 'on'
toc
