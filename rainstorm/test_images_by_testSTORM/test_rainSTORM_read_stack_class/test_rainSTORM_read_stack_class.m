params=rainSTORM_params_struct;
rainSTORM_setDefaults;

% params.rawdata_mgr.filename = 'e:\TAMOP\scripts\rainSTORM\temp\test_images_by_testSTORM\test_myImage_class\Offset_test01_raw.raw';
% params.rawdata_mgr.readmethod = 'raw';

% params.rawdata_mgr.filename = 'e:\TAMOP\scripts\rainSTORM\temp\test_images_by_testSTORM\test_myImage_class\Offset_test01.tif';
params.rawdata_mgr.filename = 'e:\TAMOP\scripts\rainSTORM\test_images\2011_3_18_HeLa_Actin\HeLa_Actin_642ex_halfTirf_area1b.tif';
params.rawdata_mgr.readmethod = 'tiff';

global rainSTORM_raw_stack
tic
my_stack = rainSTORM_read_stack(params.rawdata_mgr,0);
toc
raw_stack1=rainSTORM_raw_stack;

tic
my_stack2 = rainSTORM_read_stack(params.rawdata_mgr,1);
toc
raw_stack2=rainSTORM_raw_stack;



