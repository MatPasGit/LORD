function [time, acf, impulse_duration] = get_acf(BASE_URL,preprocess)
    %preprocess options: raw|smoothed

    time = [];
    acf = [];
    try
        response = webread(BASE_URL + "/generate_sample");
        disp("ACF impulse captured successfully.");
    catch ME
        disp("Error:");
        disp(ME.message);
        return
    end

    acf  = response.acf'; % y - autocorrelation value
    time = response.time'; % x - time

    if isfield(response, "impulse_duration")
        impulse_duration = response.impulse_duration;
    else
        impulse_duration = [];
    end
    switch preprocess
        case 'raw'           
    end
end

