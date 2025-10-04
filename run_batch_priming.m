clear
clc

%% Save mice IDs into struct
mice.mouse(1,:) = '1L_37166';
mice.mouse(2,:) = '1R_37166';
mice.mouse(3,:) = '2L_37166';
mice.mouse(4,:) = '1L_47155';
mice.mouse(5,:) = '1R_47155';
mice.mouse(6,:) = '2L_47155';
mice.mouse(7,:) = '2R_47155';
mice.mouse(8,:) = '1L_TH';
mice.mouse(9,:) = '1R_TH';
mice.mouse(10,:) = '2L_TH';

mice.mouse = string(mice.mouse);

% save
save('mice.mat','mice')

%% Import Data from all boris files
clear;
folder = '/Volumes/abdus-saboor-locker/Anna/MatingPriming/Videos/Handscored';
filenames = dir(folder);

for ID = 11:size(filenames,1)

    filename = fullfile(folder,filenames(ID).name);

    fparts = find(filenames(ID).name== '_');
    fpart_end = find(filenames(ID).name== '.');

    condition = filenames(ID).name(1:fparts(1)-1);
    mouse = filenames(ID).name(fparts(1)+1:fparts(2)-1);
    
    if length(fparts) > 2
        genotype = string(filenames(ID).name(fparts(2)+1:fparts(3)-1));
        session = string(filenames(ID).name(fparts(3)+1:fpart_end-1));
        condition = strcat(condition,'_',session);
    else
        genotype = string(filenames(ID).name(fparts(2)+1:fpart_end-1));
    end

    [Subject, Behavior, Starts, Stops, Durations] = importfile_borisPriming(filename);

    if char(genotype) == "ChR2" && char(condition) == "wk1"
        fps = 50;
    else
        fps = 100;
    end

    GetStartStops_Priming(Behavior,Subject,Durations,Starts,Stops,fps,mouse,condition,genotype);
end

%% Collect data from all mice into struct
clear;
folder = '/Volumes/abdus-saboor-locker/Anna/MatingPriming/Videos/Handscored/Behavior';
filenames = dir(folder);

%load('/Volumes/abdus-saboor-locker/Anna/MatingPriming/Neural/Analysis/MPOA/mice.mat')

load('/Volumes/abdus-saboor-locker/Anna/MatingPriming/mice.mat')

allmice_behavior = struct;
allmice_behavior.mice = mice.mouse;

for ID = 3:size(filenames,1)

    filename = fullfile(folder,filenames(ID).name);

    load(filename)

    fparts = find(filenames(ID).name== '_');
    fpart_end = find(filenames(ID).name== '.');

    mouse = string(filenames(ID).name(1:fparts(1)-1));
    genotype = string(filenames(ID).name(fparts(1)+1:fparts(2)-1));
    
    condition = char(filenames(ID).name(fparts(2)+1:fparts(3)-1));

    if length(fparts) < 4
        s = 1;
    else
        s = str2double(filenames(ID).name(fparts(end)-1));
    end

    % Find data row
    if genotype == "ChR2"
        mouseID = strcat(mouse,'_37166');
    elseif genotype == "TH"
        mouseID = strcat(mouse,'_TH');
    else
        mouseID = strcat(mouse,'_47155');
    end
    m = find(mouseID == allmice_behavior.mice);

    allmice_behavior.genotype(m,1) = genotype;
    allmice_behavior.mouse(m).week(str2double(condition(3))).session(s).behaviors = behavior_struct.behaviors;
    allmice_behavior.mouse(m).week(str2double(condition(3))).session(s).subjects = behavior_struct.subjects;
    allmice_behavior.mouse(m).week(str2double(condition(3))).session(s).subject = behavior_struct.subject;
end

% Separate into WT and ChR2
ChR2_behavior = struct;
WT_behavior = struct;

expt_th = find(allmice_behavior.genotype == "TH");
expt = find(allmice_behavior.genotype == "ChR2");
ctrl =  find(allmice_behavior.genotype == "WT");
expt_all = [expt;expt_th];

ChR2_behavior.mice = allmice_behavior.mice(expt,:);
ChR2_behavior.genotype = allmice_behavior.genotype(expt,:);
ChR2_behavior.mouse = allmice_behavior.mouse(expt);

WT_behavior.mice = allmice_behavior.mice(ctrl,:);
WT_behavior.genotype = allmice_behavior.genotype(ctrl,:);
WT_behavior.mouse = allmice_behavior.mouse(ctrl);

TH_behavior.mice = allmice_behavior.mice(expt_th,:);
TH_behavior.genotype = allmice_behavior.genotype(expt_th,:);
TH_behavior.mouse = allmice_behavior.mouse(expt_th);

ChR2_behavior_all.mice = allmice_behavior.mice(expt_all,:);
ChR2_behavior_all.genotype = allmice_behavior.genotype(expt_all,:);
ChR2_behavior_all.mouse = allmice_behavior.mouse(expt_all);

% save
save("MPOA_behavior_all.mat",'allmice_behavior','ChR2_behavior','WT_behavior','TH_behavior','ChR2_behavior_all')

%% Get mouse averages for rejections and mount lengths 
clear
clc

load('/Volumes/abdus-saboor-locker/Anna/MatingPriming/MPOA_behavior_all.mat')
fps = 100;

m = 1;
% ChR2
ChR2_rejections = [];
ChR2_mounts = [];
ChR2_successful_mounts = [];
ChR2_rejected_mounts = [];
for w = 1:size(ChR2_behavior.mouse(m).week,2)
    rejections = [];
    successful_mounts = [];
    rejected_mounts = [];
    mount_durations = [];
    mount_durations_sesssions = [];
    approaches = [];
    for m = 1:size(ChR2_behavior.mice,1)
        rejection_sessions = 0;
        successful_mount_sessions = 0;
        rejected_mount_sessions = 0;
        for s = 1:size(ChR2_behavior.mouse(m).week(w).session,2)
            if ~isempty(ChR2_behavior.mouse(m).week(w).session(s).behaviors)
                % find female
                sub = find(ChR2_behavior.mouse(m).week(w).session(s).subjects == "female");
                
                % Get number of rejections
                b = find(ChR2_behavior.mouse(m).week(w).session(s).behaviors == 'rejection');
                if ~isempty(ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b))
                    num_rejection = length(ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts);
                else
                    num_rejection = 0;
                end
                %rejections = [rejections;num_rejection];
                rejection_sessions = rejection_sessions + num_rejection;
    
                % Get mount durations
                b = find(ChR2_behavior.mouse(m).week(w).session(s).behaviors == 'mount');
                mount_durations = ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).durations_frames;

                % Get successful and attempted mounts
                r = find(ChR2_behavior.mouse(m).week(w).session(s).behaviors == 'rejection');
                if ~isempty(r)
                    for x = 1:length(ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames)
                        start_mount = ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames(x);
                        stop_mount = ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).stops_frames(x);
                        possible_rejections = ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(r).starts_frames;

                        if find(possible_rejections>start_mount & possible_rejections<stop_mount)
                            rejected_mount_sessions = rejected_mount_sessions + 1;
                        else
                            successful_mount_sessions = successful_mount_sessions + 1;
                        end

                    end
                else
                    successful_mount_sessions = length(ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames);
                end
    
                % Get female-to-male approaches
                sub = find(ChR2_behavior.mouse(m).week(w).session(s).subjects == "male");
                b = find(ChR2_behavior.mouse(m).week(w).session(s).behaviors == 'approach');
                if ~isempty(ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b))
                    num_approaches = length(ChR2_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts);
                else
                    num_approaches = 0;
                end
            end
        end
        rejections = [rejections;rejection_sessions];
        approaches = [approaches; num_approaches];
        mount_durations_sesssions = [mount_durations_sesssions;mean(mount_durations)];
        successful_mounts = [successful_mounts;successful_mount_sessions];
        rejected_mounts = [rejected_mounts;rejected_mount_sessions];
    end
    ChR2_rejections(:,w) = rejections;
    ChR2_mounts(:,w) = mount_durations_sesssions;
    ChR2_approaches(:,w) = approaches;
    ChR2_successful_mounts(:,w)= successful_mounts;
    ChR2_rejected_mounts(:,w) = rejected_mounts;
end
ChR2_behavior.rejections = ChR2_rejections;
ChR2_behavior.mount_durations = ChR2_mounts/fps;
ChR2_behavior.approaches = ChR2_approaches;
ChR2_behavior.LQ = (ChR2_successful_mounts./(ChR2_rejected_mounts + ChR2_successful_mounts))*100;

% WT
m = 1;
WT_rejections = [];
WT_mounts = [];
WT_successful_mounts = [];
WT_rejected_mounts = [];
for w = 1:size(WT_behavior.mouse(m).week,2)
    rejections = [];
    successful_mounts = [];
    rejected_mounts = [];
    mount_durations = [];
    mount_durations_sesssions = [];
    approaches = [];
    for m = 1:size(WT_behavior.mice,1)
        rejection_sessions = 0;
        successful_mount_sessions = 0;
        rejected_mount_sessions = 0;
        for s = 1:size(WT_behavior.mouse(m).week(w).session,2)
            if ~isempty(WT_behavior.mouse(m).week(w).session(s).behaviors)
                % find female
                sub = find(WT_behavior.mouse(m).week(w).session(s).subjects == "female");
                
                % Get number of rejections
                b = find(WT_behavior.mouse(m).week(w).session(s).behaviors == 'rejection');
                if ~isempty(WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b))
                    num_rejection = length(WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts);
                else
                    num_rejection = 0;
                end
                %rejections = [rejections;num_rejection];
                rejection_sessions = rejection_sessions + num_rejection;
    
                % Get mount durations
                b = find(WT_behavior.mouse(m).week(w).session(s).behaviors == 'mount');
                mount_durations = WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).durations_frames;

                % Get successful and attempted mounts
                r = find(WT_behavior.mouse(m).week(w).session(s).behaviors == 'rejection');
                if ~isempty(r)
                    for x = 1:length(WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames)
                        start_mount = WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames(x);
                        stop_mount = WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).stops_frames(x);
                        possible_rejections = WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(r).starts_frames;

                        if find(possible_rejections>start_mount & possible_rejections<stop_mount)
                            rejected_mount_sessions = rejected_mount_sessions + 1;
                        else
                            successful_mount_sessions = successful_mount_sessions + 1;
                        end

                    end
                else
                    successful_mount_sessions = length(WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames);
                end
    
                % Get female-to-male approaches
                sub = find(WT_behavior.mouse(m).week(w).session(s).subjects == "male");
                b = find(WT_behavior.mouse(m).week(w).session(s).behaviors == 'approach');
                if ~isempty(WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b))
                    num_approaches = length(WT_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts);
                else
                    num_approaches = 0;
                end
            end
        end
        rejections = [rejections;rejection_sessions];
        approaches = [approaches; num_approaches];
        mount_durations_sesssions = [mount_durations_sesssions;mean(mount_durations)];
        successful_mounts = [successful_mounts;successful_mount_sessions];
        rejected_mounts = [rejected_mounts;rejected_mount_sessions];
    end
    WT_rejections(:,w) = rejections;
    WT_mounts(:,w) = mount_durations_sesssions;
    WT_approaches(:,w) = approaches;
    WT_successful_mounts(:,w)= successful_mounts;
    WT_rejected_mounts(:,w) = rejected_mounts;
end
WT_behavior.rejections = WT_rejections;
WT_behavior.mount_durations = WT_mounts/fps;
WT_behavior.approaches = WT_approaches;
WT_behavior.LQ = (WT_successful_mounts./(WT_rejected_mounts + WT_successful_mounts))*100;

% TH
m = 1;
TH_rejections = [];
TH_mounts = [];
TH_successful_mounts = [];
TH_rejected_mounts = [];
for w = 1:size(TH_behavior.mouse(m).week,2)
    rejections = [];
    successful_mounts = [];
    rejected_mounts = [];
    mount_durations = [];
    mount_durations_sesssions = [];
    approaches = [];
    for m = 1:size(TH_behavior.mice,1)
        rejection_sessions = 0;
        successful_mount_sessions = 0;
        rejected_mount_sessions = 0;
        for s = 1:size(TH_behavior.mouse(m).week(w).session,2)
            if ~isempty(TH_behavior.mouse(m).week(w).session(s).behaviors)
                % find female
                sub = find(TH_behavior.mouse(m).week(w).session(s).subjects == "female");
                
                % Get number of rejections
                b = find(TH_behavior.mouse(m).week(w).session(s).behaviors == 'rejection');
                if ~isempty(TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b))
                    num_rejection = length(TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts);
                else
                    num_rejection = 0;
                end
                %rejections = [rejections;num_rejection];
                rejection_sessions = rejection_sessions + num_rejection;
    
                % Get mount durations
                b = find(TH_behavior.mouse(m).week(w).session(s).behaviors == 'mount');
                mount_durations = TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).durations_frames;

                % Get successful and attempted mounts
                r = find(TH_behavior.mouse(m).week(w).session(s).behaviors == 'rejection');
                if ~isempty(r)
                    for x = 1:length(TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames)
                        start_mount = TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames(x);
                        stop_mount = TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).stops_frames(x);
                        possible_rejections = TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(r).starts_frames;

                        if find(possible_rejections>start_mount & possible_rejections<stop_mount)
                            rejected_mount_sessions = rejected_mount_sessions + 1;
                        else
                            successful_mount_sessions = successful_mount_sessions + 1;
                        end

                    end
                else
                    successful_mount_sessions = length(TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames);
                end
    
                % Get female-to-male approaches
                sub = find(TH_behavior.mouse(m).week(w).session(s).subjects == "male");
                b = find(TH_behavior.mouse(m).week(w).session(s).behaviors == 'approach');
                if ~isempty(TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b))
                    num_approaches = length(TH_behavior.mouse(m).week(w).session(s).subject(sub).behavior(b).starts);
                else
                    num_approaches = 0;
                end
            end
        end
        rejections = [rejections;rejection_sessions];
        approaches = [approaches; num_approaches];
        mount_durations_sesssions = [mount_durations_sesssions;mean(mount_durations)];
        successful_mounts = [successful_mounts;successful_mount_sessions];
        rejected_mounts = [rejected_mounts;rejected_mount_sessions];
    end
    TH_rejections(:,w) = rejections;
    TH_mounts(:,w) = mount_durations_sesssions;
    TH_approaches(:,w) = approaches;
    TH_successful_mounts(:,w)= successful_mounts;
    TH_rejected_mounts(:,w) = rejected_mounts;
end
TH_behavior.rejections = TH_rejections;
TH_behavior.mount_durations = TH_mounts/fps;
TH_behavior.approaches = TH_approaches;
TH_behavior.LQ = (TH_successful_mounts./(TH_rejected_mounts + TH_successful_mounts))*100;

m = 1;
% ChR2 all
ChR2_all_rejections = [];
ChR2_all_mounts = [];
ChR2_all_successful_mounts = [];
ChR2_all_rejected_mounts = [];
for w = 1:size(ChR2_behavior_all.mouse(m).week,2)
    rejections = [];
    successful_mounts = [];
    rejected_mounts = [];
    mount_durations = [];
    mount_durations_sesssions = [];
    approaches = [];
    for m = 1:size(ChR2_behavior_all.mice,1)
        rejection_sessions = 0;
        successful_mount_sessions = 0;
        rejected_mount_sessions = 0;
        for s = 1:size(ChR2_behavior_all.mouse(m).week(w).session,2)
            if ~isempty(ChR2_behavior_all.mouse(m).week(w).session(s).behaviors)
                % find female
                sub = find(ChR2_behavior_all.mouse(m).week(w).session(s).subjects == "female");
                
                % Get number of rejections
                b = find(ChR2_behavior_all.mouse(m).week(w).session(s).behaviors == 'rejection');
                if ~isempty(ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(b))
                    num_rejection = length(ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(b).starts);
                else
                    num_rejection = 0;
                end
                %rejections = [rejections;num_rejection];
                rejection_sessions = rejection_sessions + num_rejection;
    
                % Get mount durations
                b = find(ChR2_behavior_all.mouse(m).week(w).session(s).behaviors == 'mount');
                mount_durations = ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(b).durations_frames;

                % Get successful and attempted mounts
                r = find(ChR2_behavior_all.mouse(m).week(w).session(s).behaviors == 'rejection');
                if ~isempty(r)
                    for x = 1:length(ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames)
                        start_mount = ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames(x);
                        stop_mount = ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(b).stops_frames(x);
                        possible_rejections = ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(r).starts_frames;

                        if find(possible_rejections>start_mount & possible_rejections<stop_mount)
                            rejected_mount_sessions = rejected_mount_sessions + 1;
                        else
                            successful_mount_sessions = successful_mount_sessions + 1;
                        end

                    end
                else
                    successful_mount_sessions = length(ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(b).starts_frames);
                end
    
                % Get female-to-male approaches
                sub = find(ChR2_behavior_all.mouse(m).week(w).session(s).subjects == "male");
                b = find(ChR2_behavior_all.mouse(m).week(w).session(s).behaviors == 'approach');
                if ~isempty(ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(b))
                    num_approaches = length(ChR2_behavior_all.mouse(m).week(w).session(s).subject(sub).behavior(b).starts);
                else
                    num_approaches = 0;
                end
            end
        end
        rejections = [rejections;rejection_sessions];
        approaches = [approaches; num_approaches];
        mount_durations_sesssions = [mount_durations_sesssions;mean(mount_durations)];
        successful_mounts = [successful_mounts;successful_mount_sessions];
        rejected_mounts = [rejected_mounts;rejected_mount_sessions];
    end
    ChR2_all_rejections(:,w) = rejections;
    ChR2_all_mounts(:,w) = mount_durations_sesssions;
    ChR2_all_approaches(:,w) = approaches;
    ChR2_all_successful_mounts(:,w)= successful_mounts;
    ChR2_all_rejected_mounts(:,w) = rejected_mounts;
end
ChR2_behavior_all.rejections = ChR2_all_rejections;
ChR2_behavior_all.mount_durations = ChR2_all_mounts/fps;
ChR2_behavior_all.approaches = ChR2_all_approaches;
ChR2_behavior_all.LQ = (ChR2_all_successful_mounts./(ChR2_all_rejected_mounts + ChR2_all_successful_mounts))*100;

% Find avg
% ChR2
ChR2_behavior.approaches_avg = mean(ChR2_behavior.approaches,1);
ChR2_behavior.approaches_std = std(ChR2_behavior.approaches,1)/sqrt(size(ChR2_behavior.approaches,1));
ChR2_behavior.rejections_avg = mean(ChR2_behavior.rejections,1);
ChR2_behavior.rejections_std = std(ChR2_behavior.rejections,1)/sqrt(size(ChR2_behavior.rejections,1));
ChR2_behavior.mount_durations_avg = mean(ChR2_behavior.mount_durations,1);
ChR2_behavior.mount_durations_std = std(ChR2_behavior.mount_durations,1)/sqrt(size(ChR2_behavior.mount_durations,1));
ChR2_behavior.LQ_avg = mean(ChR2_behavior.LQ,1);
ChR2_behavior.LQ_std = std(ChR2_behavior.LQ,1)/sqrt(size(ChR2_behavior.LQ,1));

% WT
WT_behavior.approaches_avg = mean(WT_behavior.approaches,1);
WT_behavior.approaches_std = std(WT_behavior.approaches,1)/sqrt(size(WT_behavior.approaches,1));
WT_behavior.rejections_avg = mean(WT_behavior.rejections,1);
WT_behavior.rejections_std = std(WT_behavior.rejections,1)/sqrt(size(WT_behavior.rejections,1));
WT_behavior.mount_durations_avg = mean(WT_behavior.mount_durations,1);
WT_behavior.mount_durations_std = std(WT_behavior.mount_durations,1)/sqrt(size(WT_behavior.mount_durations,1));
WT_behavior.LQ_avg = mean(WT_behavior.LQ,1);
WT_behavior.LQ_std = std(WT_behavior.LQ,1)/sqrt(size(WT_behavior.LQ,1));

% TH
TH_behavior.approaches_avg = mean(TH_behavior.approaches,1);
TH_behavior.approaches_std = std(TH_behavior.approaches,1)/sqrt(size(TH_behavior.approaches,1));
TH_behavior.rejections_avg = mean(TH_behavior.rejections,1);
TH_behavior.rejections_std = std(TH_behavior.rejections,1)/sqrt(size(TH_behavior.rejections,1));
TH_behavior.mount_durations_avg = mean(TH_behavior.mount_durations,1);
TH_behavior.mount_durations_std = std(TH_behavior.mount_durations,1)/sqrt(size(TH_behavior.mount_durations,1));
TH_behavior.LQ_avg = mean(TH_behavior.LQ,1);
TH_behavior.LQ_std = std(TH_behavior.LQ,1)/sqrt(size(TH_behavior.LQ,1));

% ChR2 all
ChR2_behavior_all.approaches_avg = mean(ChR2_behavior_all.approaches,1);
ChR2_behavior_all.approaches_std = std(ChR2_behavior_all.approaches,1)/sqrt(size(ChR2_behavior_all.approaches,1));
ChR2_behavior_all.rejections_avg = mean(ChR2_behavior_all.rejections,1);
ChR2_behavior_all.rejections_std = std(ChR2_behavior_all.rejections,1)/sqrt(size(ChR2_behavior_all.rejections,1));
ChR2_behavior_all.mount_durations_avg = mean(ChR2_behavior_all.mount_durations,1);
ChR2_behavior_all.mount_durations_std = std(ChR2_behavior_all.mount_durations,1)/sqrt(size(ChR2_behavior_all.mount_durations,1));
ChR2_behavior_all.LQ_avg = mean(ChR2_behavior_all.LQ,1);
ChR2_behavior_all.LQ_std = std(ChR2_behavior_all.LQ,1)/sqrt(size(ChR2_behavior_all.LQ,1));

% save
save("MPOA_behavior_all.mat",'allmice_behavior','ChR2_behavior','WT_behavior','TH_behavior','ChR2_behavior_all')

%% Plot
clear
clc

load('/Volumes/abdus-saboor-locker/Anna/MatingPriming/MPOA_behavior_all.mat')

% Organize data for plotting
approaches_avg = [WT_behavior.approaches_avg',ChR2_behavior.approaches_avg'];
rejections_avg = [WT_behavior.rejections_avg',ChR2_behavior.rejections_avg'];
mount_durations_avg = [WT_behavior.mount_durations_avg',ChR2_behavior.mount_durations_avg'];
LQ_avg = [WT_behavior.LQ_avg',ChR2_behavior.LQ_avg'];

approaches_err = [WT_behavior.approaches_std',ChR2_behavior.approaches_std'];
rejections_err = [WT_behavior.rejections_std',ChR2_behavior.rejections_std'];
mount_durations_err = [WT_behavior.mount_durations_std',ChR2_behavior.mount_durations_std'];
LQ_err = [WT_behavior.LQ_std',ChR2_behavior.LQ_std'];

approaches_all = {WT_behavior.approaches,ChR2_behavior.approaches};
rejections_all = {WT_behavior.rejections,ChR2_behavior.rejections};
mount_durations_all = {WT_behavior.mount_durations,ChR2_behavior.mount_durations};
LQ_all = {WT_behavior.LQ,ChR2_behavior.LQ};

figure('DefaultAxesFontSize',15)

darkblue = [0 .447 .741];
darkgray = [.15 .15 .15];
blue = [.301 .745 .933];
gray = [.7 .7 .7];

colors = {gray,blue};

% Approaches
subplot(2,2,1)
% bar
b = bar(approaches_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(approaches_avg,2);
nconds  = size(approaches_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, approaches_avg(c,g), approaches_err(c,g), 'k', 'linestyle','none','LineWidth',1);

        % Raw data points
        vals = approaches_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'k', 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
xlabel('Week')
ylabel('Total')
title('F-M Approaches')
legend({'Control','B4-ChR2'})
box off

% Rejections    
subplot(2,2,2)
% bar
b = bar(rejections_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(rejections_avg,2);
nconds  = size(rejections_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, rejections_avg(c,g), rejections_err(c,g), 'k', 'linestyle','none','LineWidth',1);

        % Raw data points
        vals = rejections_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'k', 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
xlabel('Week')
ylabel('Total')
title('F-M rejections')
legend({'Control','B4-ChR2'})
box off

% Mount durations    
subplot(2,2,3)
% bar
b = bar(mount_durations_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(mount_durations_avg,2);
nconds  = size(mount_durations_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, mount_durations_avg(c,g), mount_durations_err(c,g), 'k', 'linestyle','none','LineWidth',1);

        % Raw data points
        vals = mount_durations_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'k', 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
xlabel('Week')
ylabel('Time (s)')
title('F-M Mount Durations ')
legend({'Control','B4-ChR2'})
box off

%% Plot excluding sidemounted mouse
clear
clc

load('/Volumes/abdus-saboor-locker/Anna/MatingPriming/MPOA_behavior_all.mat')

darkblue = [0 .447 .741];
darkgray = [.15 .15 .15];
blue = [.301 .745 .933];
gray = [.7 .7 .7];

colors = {darkgray,darkblue};

% Organize data for plotting
approaches_avg = [WT_behavior.approaches_avg',mean(ChR2_behavior.approaches(2:end,:),1)'];
rejections_avg = [WT_behavior.rejections_avg',mean(ChR2_behavior.rejections(2:end,:),1)'];
mount_durations_avg = [WT_behavior.mount_durations_avg',mean(ChR2_behavior.mount_durations(2:end,:),1)'];
LQ_avg = [WT_behavior.LQ_avg',mean(ChR2_behavior.LQ(2:end,:),1)'];

approaches_err = [WT_behavior.approaches_std',(std(ChR2_behavior.approaches(2:end,:),1)/sqrt(2))'];
rejections_err = [WT_behavior.rejections_std',(std(ChR2_behavior.rejections(2:end,:),1)/sqrt(2))'];
mount_durations_err = [WT_behavior.mount_durations_std',(std(ChR2_behavior.mount_durations(2:end,:),1)/sqrt(2))'];
LQ_err = [WT_behavior.LQ_std',(std(ChR2_behavior.LQ(2:end,:),1)/sqrt(2))'];

approaches_all = {WT_behavior.approaches,ChR2_behavior.approaches(2:end,:)};
rejections_all = {WT_behavior.rejections,ChR2_behavior.rejections(2:end,:)};
mount_durations_all = {WT_behavior.mount_durations,ChR2_behavior.mount_durations(2:end,:)};
LQ_all = {WT_behavior.LQ,ChR2_behavior.LQ(2:end,:)};

figure('DefaultAxesFontSize',15)

% Approaches
subplot(2,2,1)
% bar
b = bar(approaches_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(approaches_avg,2);
nconds  = size(approaches_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, approaches_avg(c,g), approaches_err(c,g), 'k', 'linestyle','none','LineWidth',1);

        % Raw data points
        vals = approaches_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
xlabel('Week')
ylabel('Total')
title('F-M Approaches')
legend({'Control','B4-ChR2'})
box off

% Rejections    
subplot(2,2,2)
% bar
b = bar(rejections_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(rejections_avg,2);
nconds  = size(rejections_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, rejections_avg(c,g), rejections_err(c,g), 'k', 'linestyle','none','LineWidth',1);

        % Raw data points
        vals = rejections_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
xlabel('Week')
ylabel('Total')
title('F-M rejections')
legend({'Control','B4-ChR2'})
box off

% Mount durations    
subplot(2,2,3)
% bar
b = bar(mount_durations_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(mount_durations_avg,2);
nconds  = size(mount_durations_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, mount_durations_avg(c,g), mount_durations_err(c,g), 'k','linestyle','none','LineWidth',1);

        % Raw data points
        vals = mount_durations_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
xlabel('Week')
ylabel('Time (s)')
title('F-M Mount Durations ')
legend({'Control','B4-ChR2'})
box off

% LQ
subplot(2,2,4)
% bar
b = bar(LQ_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(LQ_avg,2);
nconds  = size(LQ_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, LQ_avg(c,g), LQ_err(c,g), 'k', 'linestyle','none','LineWidth',1);

        % Raw data points
        vals = LQ_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
ylim([0 120])
xlabel('Week')
ylabel('%')
title('LQ')
legend({'Control','B4-ChR2'})
box off

%% Plot all excluding sidemounted mouse
clear
clc

load('/Volumes/abdus-saboor-locker/Anna/MatingPriming/MPOA_behavior_all.mat')

darkblue = [0 .447 .741];
darkgray = [.15 .15 .15];
blue = [.301 .745 .933];
gray = [.7 .7 .7];

colors = {darkgray,darkblue};

% Organize data for plotting
approaches_avg = [WT_behavior.approaches_avg',mean(ChR2_behavior_all.approaches(2:end,:),1)'];
rejections_avg = [WT_behavior.rejections_avg',mean(ChR2_behavior_all.rejections(2:end,:),1)'];
mount_durations_avg = [WT_behavior.mount_durations_avg',mean(ChR2_behavior_all.mount_durations(2:end,:),1)'];
LQ_avg = [WT_behavior.LQ_avg',mean(ChR2_behavior_all.LQ(2:end,:),1)'];

approaches_err = [WT_behavior.approaches_std',(std(ChR2_behavior_all.approaches(2:end,:),1)/sqrt(2))'];
rejections_err = [WT_behavior.rejections_std',(std(ChR2_behavior_all.rejections(2:end,:),1)/sqrt(2))'];
mount_durations_err = [WT_behavior.mount_durations_std',(std(ChR2_behavior_all.mount_durations(2:end,:),1)/sqrt(2))'];
LQ_err = [WT_behavior.LQ_std',(std(ChR2_behavior_all.LQ(2:end,:),1)/sqrt(2))'];

approaches_all = {WT_behavior.approaches,ChR2_behavior_all.approaches(2:end,:)};
rejections_all = {WT_behavior.rejections,ChR2_behavior_all.rejections(2:end,:)};
mount_durations_all = {WT_behavior.mount_durations,ChR2_behavior_all.mount_durations(2:end,:)};
LQ_all = {WT_behavior.LQ,ChR2_behavior_all.LQ(2:end,:)};

figure('DefaultAxesFontSize',15)

% Approaches
subplot(2,2,1)
% bar
b = bar(approaches_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(approaches_avg,2);
nconds  = size(approaches_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, approaches_avg(c,g), approaches_err(c,g), 'k', 'linestyle','none','LineWidth',1);

        % Raw data points
        vals = approaches_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
xlabel('Week')
ylabel('Total')
title('F-M Approaches')
legend({'Control','B4-ChR2'})
box off

% Rejections    
subplot(2,2,2)
% bar
b = bar(rejections_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(rejections_avg,2);
nconds  = size(rejections_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, rejections_avg(c,g), rejections_err(c,g), 'k', 'linestyle','none','LineWidth',1);

        % Raw data points
        vals = rejections_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
xlabel('Week')
ylabel('Total')
title('F-M rejections')
legend({'Control','B4-ChR2'})
box off

% Mount durations    
subplot(2,2,3)
% bar
b = bar(mount_durations_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(mount_durations_avg,2);
nconds  = size(mount_durations_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, mount_durations_avg(c,g), mount_durations_err(c,g), 'k','linestyle','none','LineWidth',1);

        % Raw data points
        vals = mount_durations_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
xlabel('Week')
ylabel('Time (s)')
title('F-M Mount Durations ')
legend({'Control','B4-ChR2'})
box off

% LQ
subplot(2,2,4)
% bar
b = bar(LQ_avg,'FaceAlpha',0.7);
b(1).FaceColor = gray;
b(2).FaceColor = blue;

hold on

% Number of groups/conditions
ngroups = size(LQ_avg,2);
nconds  = size(LQ_avg,1);

% Error bars + swarm points
groupwidth = min(0.8, ngroups/(ngroups + 1.5));

sz = 100; % dot size

for c = 1:nconds
    for g = 1:ngroups
        % Center of each bar
        x = c - groupwidth/2 + (2*g-1) * groupwidth / (2*ngroups);

        % Error bar
        errorbar(x, LQ_avg(c,g), LQ_err(c,g), 'k', 'linestyle','none','LineWidth',1);

        % Raw data points
        vals = LQ_all{g}(:,c);
        swarm_x = x + 0.05*randn(size(vals)); % jitter
        swarmchart(swarm_x, vals, sz,colors{g}, 'filled', 'MarkerFaceAlpha',0.2,'MarkerEdgeColor','k');
    end
end

xticks(1:3)
xticklabels({'1','2','3'})
ylim([0 120])
xlabel('Week')
ylabel('%')
title('LQ')
legend({'Control','B4-ChR2'})
box off