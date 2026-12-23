function [time, acf, impulse_duration] = get_acf(BASE_URL,preprocess)
    %preprocess options: raw|smoothed
    MAX_TRIES = 5;

    for attempt = 1:MAX_TRIES
        try
            response = webread(BASE_URL + "/generate_sample");
            acf  = response.acf'; % y - autocorrelation value
            time = response.time'; % x - time
            disp("ACF impulse captured successfully.");
            break
        catch ME
            fprintf('Error reading ACF (attempt %d of %d): %s\n', attempt, MAX_TRIES, ME.message);
            if attempt == MAX_TRIES
                error('LORD:acfReadFailed', 'ACF could not be read after %d attempts (%s).', MAX_TRIES, ME.message);
            end
            pause(1);
        end
    end

    if isfield(response, "impulse_duration")
        impulse_duration = response.impulse_duration;
    else
        impulse_duration = [];
    end
    switch preprocess
        case 'raw'           
    end
end

