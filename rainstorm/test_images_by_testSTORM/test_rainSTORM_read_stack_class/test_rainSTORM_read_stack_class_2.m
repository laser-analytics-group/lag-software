params=rainSTORM_params_struct;
rainSTORM_setDefaults;

params.rawdata_mgr.fullfilename = 'e:\TAMOP\scripts\rainSTORM\temp\test_images_by_testSTORM\test_rainSTORM_read_stack_class\Offset_test01_raw.raw';
params.rawdata_mgr.readmethod = 'raw';

global rainSTORM_raw_stack
tic
my_stack = rainSTORM_read_stack(params.rawdata_mgr,0);
toc
raw_stack_raw=rainSTORM_raw_stack;
clear global rainSTORM_raw_stack

params.rawdata_mgr.fullfilename = 'e:\TAMOP\scripts\rainSTORM\temp\test_images_by_testSTORM\test_rainSTORM_read_stack_class\Offset_test01.tif';
params.rawdata_mgr.readmethod = 'tiff';

global rainSTORM_raw_stack
tic
my_stack2 = rainSTORM_read_stack(params.rawdata_mgr,1);
toc
raw_stack_tif=rainSTORM_raw_stack;

%%
% % % figure
% % % for qwe=1:length(raw_stack1(1,1,:))
% % %     plot(raw_stack_raw(:,:,1)-raw_stack_tif(:,:,1))
% % %     title(num2str(qwe))
% % %     drawnow
% % % end


