function [acf, time, time_center] = force_uniform_center(acf,time, fill_in_value)
   disp('Forced uniform centering');
   FORCED_CENTER = 128;
   [acf, time_center] = uniform_center(acf,time);
   d_center = time_center - FORCED_CENTER;
   dt = mean(diff(time));
   patch = ones(size(acf,1),abs(d_center))*fill_in_value;
   if d_center>0
      acf = [acf,patch];
      acf(:,1:d_center)=[];
      time = [time,time(end)+((1:d_center))*dt];
      time(1:d_center)=[];
   elseif d_center<0
      acf = [patch,acf];
      acf(:,257:end)=[];
      time = [(d_center:-1)*dt+time(1),time(1:end+d_center)];
   end
   time_center = FORCED_CENTER;
end