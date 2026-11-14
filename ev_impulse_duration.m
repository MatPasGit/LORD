function duration_ps = ev_impulse_duration(acf, time_ps)
    % Normalization
    acf_min = min(acf);
    acf_max = max(acf);
    acf_n = (acf - acf_min) / (acf_max - acf_min);

    [~, peak_idx] = max(acf_n);
    N = length(acf_n);

    t_start = NaN;
    for i = peak_idx-1 : -1 : 1
        if (acf_n(i) <= 0.5 && acf_n(i+1) >= 0.5) || (acf_n(i) >= 0.5 && acf_n(i+1) <= 0.5)
            t_start = time_ps(i) + (0.5 - acf_n(i)) * (time_ps(i+1) - time_ps(i)) / (acf_n(i+1) - acf_n(i));
            break;
        end
    end

    t_end = NaN;
    for i = peak_idx : N-1
        if (acf_n(i) >= 0.5 && acf_n(i+1) <= 0.5) || (acf_n(i) <= 0.5 && acf_n(i+1) >= 0.5)
            t_end = time_ps(i) + (0.5 - acf_n(i)) * (time_ps(i+1) - time_ps(i)) / (acf_n(i+1) - acf_n(i));
            break;
        end
    end

    if isnan(t_start) || isnan(t_end)
        duration_ps = 0; t_start = 0; t_end = 0;
        warning('Error calculating impulse time');
        return;
    end


    fwhm_acf = abs(t_end - t_start);
    k_factor = 0.648; %sech2 factor
    duration_ps = fwhm_acf * k_factor;
end