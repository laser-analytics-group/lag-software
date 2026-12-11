function markerAnchor = rainSTORM_setAnchor(reviewer)
% Identifies the mean position of a fiducial marker, 
% So that other marker positions (even in another stack of im data) can be 
% subtracted to give required drift corrections.

markerAnchor = mean(reviewer.settings.box_track.markerPosits,1);

end