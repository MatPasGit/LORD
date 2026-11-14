function has_satellites = check_side_peaks(acf)

    % Normalize and denoise
    acf_n = (acf - min(acf)) / (max(acf) - min(acf));
    acf_smooth = smooth(acf_n); 

    % Detect peaks
    [pks, ~] = findpeaks(acf_smooth, 'MinPeakProminence', 0.02);

    if length(pks) < 2
        has_satellites = false;
        return;
    end
    
    has_satellites = true;
end