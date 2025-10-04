function timelock_all_neural_cell_ITI_struct(allmice_behavior,neuron,fps,camera_fps,mouse,condition,genotype,week,session,mouseID)
% Create matrix of timelocked neural data

%% Concatenate short sessions (< 5s)
% Create vectors in scope FR
for sub = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject,2)
    for b = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(sub).behavior,2)
        starts_scope = allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts/camera_fps*fps;
        stops_scope = allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops/camera_fps*fps;
        
        % start
        if ~isempty(starts_scope)            
            allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_merge(1,:) = starts_scope(1,:);
            k = 1;
            for j = 2:size(starts_scope,1)
                if starts_scope(j) - starts_scope(k) < fps*4
                    allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_merge(k,1) = starts_scope(j);
                else
                    k = k + 1;
                    allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_merge(k,1) = starts_scope(j);
                end
            end
        else
            allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_merge = [];
        end

        % stop
        if ~isempty(stops_scope)  
            allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_merge(1,:) = stops_scope(1,:);
            k = 1;
            for j = 2:size(stops_scope,1)
                if stops_scope(j) - stops_scope(k) < fps*10
                    allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_merge(k,1) = stops_scope(j);
                else
                    k = k + 1;
                    allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_merge(k,1) = stops_scope(j);
                end
            end
        else
            allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_merge = [];
        end
    end
end

%% Get rid of trials that start too early or end too late to avoid errors
for sub = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject,2)
    err_check = struct;
    err_check.behaviors = allmice_behavior.mouse(mouseID).week(week).session(session).behaviors;
    err_check.start_frame_errors = cell(size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior));
    err_check.stop_frame_errors = cell(size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior));

    val = 2; % 2sec before/after behavior
    
    % start
    for b = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(sub).behavior,2)
        allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot = [round(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_merge - fps*val),round(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_merge + fps*val)];
        for trial = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot,1)
            if allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot(trial,1) <= 0
                err_check.start_frame_errors{b,1} = [err_check.start_frame_errors{b,1}; trial];
            elseif allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot(trial,1) > size(neuron.synced,2)
                err_check.start_frame_errors{b,1} = [err_check.start_frame_errors{b,1}; trial];
            elseif allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot(trial,2) > size(neuron.synced,2)
                err_check.start_frame_errors{b,1} = [err_check.start_frame_errors{b,1}; trial];
            end
        end
    end

    % stop
    for b = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(sub).behavior,2)
        allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot = [round(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_merge - fps*val),round(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_merge + fps*val)];
        for trial = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot,1)
            if allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot(trial,1) <= 0
                err_check.stop_frame_errors{b,1} = [err_check.stop_frame_errors{b,1}; trial];
            elseif allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot(trial,1) > size(neuron.synced,2)
                err_check.stop_frame_errors{b,1} = [err_check.stop_frame_errors{b,1}; trial];
            elseif allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot(trial,2) > size(neuron.synced,2)
                err_check.stop_frame_errors{b,1} = [err_check.stop_frame_errors{b,1}; trial];
            end
        end
    end

    % Remove error trials
    for b = 1:size(err_check.behaviors,1)
        % start trials
        allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot(err_check.start_frame_errors{b},:) = [];
        
        % stop trials
        allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot(err_check.stop_frame_errors{b},:) = [];
    end
end

%% Create time-locked matrices for plotting
for sub = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject,2)
    for b = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior,2)
        % onsets
        if ~isempty(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot)
            for trial = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot,1)
                allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).onsets(trial,:,:) = neuron.synced(:,allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot(trial,1):allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).starts_frames_plot(trial,2));
            end
        else
            allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).onsets = nan(1,size(neuron.synced,1),fps*val*2+1);
        end
        % Calculate mean across trials
        allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).onsets_raw_avg = squeeze(mean(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).onsets,1,"omitnan"));

        % z-score
        F_mean = mean(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).onsets_raw_avg(:,1:val*fps),2,"omitnan");
        F_std = std(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).onsets_raw_avg(:,1:val*fps),0,2,"omitnan");

        allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).onsets_avg = (allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).onsets_raw_avg-F_mean)./F_std;

        % offsets
        if ~isempty(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot)
            for trial = 1:size(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot,1)
                allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).offsets(trial,:,:) = neuron.synced(:,allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot(trial,1):allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).stops_frames_plot(trial,2));
            end
        else
            allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).offsets = nan(1,size(neuron.synced,1),fps*val*2+1);
        end
        % Calculate mean across trials
        allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).offsets_raw_avg = squeeze(mean(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).offsets,1,"omitnan"));

        % z-score
        F_mean = mean(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).offsets_raw_avg(:,1:val*fps),2,"omitnan");
        F_std = std(allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).offsets_raw_avg(:,1:val*fps),0,2,"omitnan");

        allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).offsets_avg = (allmice_behavior.mouse(mouseID).week(week).session(session).subject(:,sub).behavior(b).offsets_raw_avg-F_mean)./F_std;
    end
end

%% Save into renamed matrix
mating_neural = allmice_behavior;

%% save
save(strcat('week',string(week),'_',mouse,'_',condition,'_timelocked_ITI.mat'),'mating_neural','mouse',"genotype","week","condition","session")