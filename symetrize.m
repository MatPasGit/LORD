function acf = symetrize(acf, time_center_pix)
  disp('Forced symmetrization');
  if time_center_pix>128
     acf = fliplr(acf);
     flip_time_center = 256 - time_center_pix;
     acf = perform_symmetr(acf,flip_time_center);
     acf = fliplr(acf);
  else
     acf = perform_symmetr(acf,time_center_pix);
  end
end

function acf = perform_symmetr(acf,time_center)
    acf_L = acf(:,1:time_center);
    acf_R = acf(:,time_center+1:2*time_center);
    acf_L = (acf_L + fliplr(acf_R(:,1:time_center)))/2;
    acf_R = fliplr(acf_L);
    acf(:,1:time_center)=acf_L;
    acf(:,time_center+1:2*time_center)=acf_R;
end