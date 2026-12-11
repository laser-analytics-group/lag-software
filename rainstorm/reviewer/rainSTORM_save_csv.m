function rainSTORM_save_csv( reviewedSupResParams, locFileName, mode )
% Mode: 0->gui; 1->batch;
    
    [pathstr,name,ext] = fileparts( locFileName );
    if mode>0
        filename = [name, '_reviewedSupResParams.csv'];
        PathName = pathstr;
    else
        [filename, PathName] = uiputfile( [pathstr '/' name '_reviewedSupResParams.csv'] );
    end
    
    fp = fopen( [PathName '/' filename], 'w+t' );
    fprintf( fp, 'idx,frame_idx,x_coord,y_coord,x_std,y_std,I,sig_x,sig_y\n' );
    
    N = length(reviewedSupResParams);
    hWaitBar = waitbar(0, 'Saving loc. data: 0%' );
    for i = 1:N
        if mod(i,1000) == 0
            perc = i / N;
            waitbar( perc, hWaitBar, sprintf('Saving loc. data: %d%%', round(perc*100) ) )
        end
        
        fprintf( fp, '%d,%d,%f,%f,%f,%f,%.2f,%f,%f\n', i, reviewedSupResParams(i).frame_idx, ...
            reviewedSupResParams(i).x_coord, reviewedSupResParams(i).y_coord, ...
            reviewedSupResParams(i).x_std, reviewedSupResParams(i).y_std, ...
            reviewedSupResParams(i).I, ...
            reviewedSupResParams(i).sig_x, reviewedSupResParams(i).sig_y );
    end
    fclose( fp );
    close( hWaitBar );

end

