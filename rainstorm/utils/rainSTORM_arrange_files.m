%%
% Arrange rainSTORM output files into subdirectories.
movefile(['.',filesep,'*hists.png'],['.',filesep,'Reviewer_images',filesep,'hists'])
movefile(['.',filesep,'*info.txt'],['.',filesep,'Reviewer_images',filesep,'info']);
movefile(['.',filesep,'*onScreenImage.png'],['.',filesep,'Reviewer_images',filesep,'onScreenImage'])
movefile(['.',filesep,'*STORMdataImage.png'],['.',filesep,'Reviewer_images',filesep,'STORMdataImage'])
movefile(['.',filesep,'*sum.png'],['.',filesep,'Reviewer_images',filesep,'sum'])