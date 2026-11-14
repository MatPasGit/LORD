function mask = mask_designer(type)
input('Confirm VPN connection (press Enter)');
switch type
    case 'flat'
       val = input('Initial flat mask value (between 1 and 1023): ');
       mask = ones(1,1920)*val;       
    case 'HI_LO_HI' 
       disp ('HI_LO_HI constant mask (phase cross: 815, 1242, vals: 511,460,511');
       phase_cross_1 = 815;
       phase_cross_2 = 1242;
       mask_A = ones(1,phase_cross_1)*511;
       mask_B = ones(1,phase_cross_2-phase_cross_1)*460;
       mask_C = ones(1,1920-phase_cross_2)*511;
       mask = [mask_A, mask_B, mask_C];
    case 'three regions mask (left random)'
       disp ('Three regions, left random (phase cross: 815, 1242) ');
       phase_cross_1 = 815;
       phase_cross_2 = 1242;
       pts_x = linspace(1,phase_cross_1,20);
       pts_y = 20*randn(length(pts_x),1);
       mask_A = interp1(pts_x,pts_y,1:phase_cross_1,'spline')+511;
       mask_B = ones(1,phase_cross_2-phase_cross_1)*511;
       mask_C = ones(1,1920-phase_cross_2)*511;
       mask = [mask_A, mask_B, mask_C];
    case 'Convex parabola'
       mask = interp1([1,960,1920],[511,490,511],1:1920,'spline');
    case 'Strongly concave parabola'
       mask = interp1([1,960,1920],[411,690,411],1:1920,'spline');
    case 'Strongly convex parabola'
       mask = interp1([1,960,1920],[690,411,690],1:1920,'spline');
    case 'Concave parabola'
       mask = interp1([1,960,1920],[511,532,511],1:1920,'spline');
    case 'Mask from file'
        uiopen('load');
        disp(['Total number of available masks: ', num2str(sum(~cellfun(@isempty, masks)))]);
        ind =input('Select initial mask: ');
        mask = masks{ind};
        disp('Initial mask loaded correctly.')
    case 'Mask_from_txt_file'
        [file, path] = uigetfile({'.txt';'.csv'}, 'Choose a file');
        if isequal(file, 0), error('File not chosen'); end
       
        mask = readmatrix(fullfile(path, file));
        
        mask = mask(~isnan(mask));
        mask = reshape(mask(1:1920), 1, 1920);
        
        disp('Initial mask loaded correctly.');
    otherwise
        error('Mask designer selection error!');
end
end
