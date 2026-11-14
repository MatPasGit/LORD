function slm_updated = set_slm(mask, BASE_URL) % size(mask) = (1, 1920)
    %BASE_URL = "http://1.1.1.1:8000";
    payload.mask = mask;
    options = weboptions('MediaType', 'application/json', 'Timeout', 10);
    try
        response = webwrite(BASE_URL + "/setup_slm", payload, options);
        disp("SLM mask set successfully.");
        % disp(response);
        slm_updated = true;
    catch ME
        disp("Error setting SLM mask:");
        disp(ME.message);
        slm_updated = false;
    end
end
