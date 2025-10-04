function sync_imaging(neuron,scope,camera1,camera2,scan_rate,mouse,condition,week,genotype,date_time)
% Sync neural data with camera
neuron.time = neuron.time';
neuron.values = neuron.values';

%% Determine which vector has camera TTLs
threshold = 0.5;
if sum(camera1>threshold) ~= length(camera1) && sum(camera1>threshold) > 0
    camera = camera1;
else
    camera = camera2;
end

%% Make sure scope starts before camera and ends after
time = 0:1/scan_rate:length(scope)/scan_rate;
time = time(1:end-1);

% Find scope start and stop 
temp = find(scope>threshold);
scope_start = temp(1)-1;
scope_stop = temp(end)+1;

% % Verify start and end points are correct
% plot(time,scope);
% hold on
% plot(time(scope_start),scope(scope_start),'ro')
% plot(time(scope_stop),scope(scope_stop),'ro')

% Find camera start and stop
temp = find(camera>threshold);
camera_start = temp(1)-1;
camera_stop = temp(end)+1;

% % Verify start and end points are correct
% plot(time,camera);
% hold on
% plot(time(camera_start),camera(camera_start),'ro')
% plot(time(camera_stop),camera(camera_stop),'ro')

if camera_start<scope_start
    error('Camera starts before scope!')
elseif camera_stop>scope_stop
    error('Camera stops after scope!')
end

%% Find start of each scope TTL
[val,scope_idx] = findpeaks(scope,'MinPeakHeight',threshold);

% % plot
% figure
% plot(time,scope)
% hold on
% plot(time(scope_idx),val,'ro')

[val,camera_idx] = findpeaks(camera,'MinPeakHeight',threshold);
% 
% % plot
% figure
% plot(time,camera)
% hold on
% plot(time(camera_idx),val,'ro')

% crop scope to the camera
scope_idx(scope_idx<camera_start) = [];
scope_idx(scope_idx>camera_stop) = [];

closest = interp1(camera_idx, camera_idx, scope_idx, 'nearest', 'extrap');

% % Check nearerst camera TTLs look reasonable
% figure
% plot(time,camera)
% hold on
% plot(time,scope)
% plot(time(closest),camera(closest),'ro')

% Interpolate downsampled neural data
fs_old = 10; 
t_old = 0:1/fs_old:length(neuron.time)/fs_old;  
fs_new = scan_rate;
t_new = 0:1/fs_new:length(scope(scope_start+1:scope_stop-1))/fs_new;

upsampled = (interp1(t_old(1:end-1), neuron.values.', t_new(1:end-1), 'linear'))';

% Sync neural data to nearest camera frames
neuron.synced = upsampled(:,closest-scope_start);

%% save
save(strcat(mouse,'_',condition,'_','week',string(week),'_neural_synced.mat'),'neuron','mouse','condition','week','genotype','date_time','-v7.3')