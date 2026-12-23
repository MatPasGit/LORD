function slm_updated = set_slm(mask, BASE_URL) % size(mask) = (1, 1920)
    MAX_TRIES = 5;
    payload.mask = mask;
    options = weboptions('MediaType', 'application/json', 'Timeout', 10);
    slm_updated = false;
    for attempt = 1:MAX_TRIES
        try
            webwrite(BASE_URL + "/setup_slm", payload, options);
            disp("SLM mask set successfully.");
            slm_updated = true;
            break
        catch ME
            fprintf('Error setting SLM mask (attempt %d of %d): %s\n', attempt, MAX_TRIES, ME.message);
            if attempt == MAX_TRIES
                error('LORD:slmWriteFailed', 'SLM mask could not be set after %d attempts (%s).', MAX_TRIES, ME.message);
            end
            pause(1);
        end
    end
end
