function mask = mask_range(mask)

    mask = floor(mask);
    mask(mask<0) = mask(mask<0)+1023;
    mask = mod(mask,1023);

end