clear;
clc;

%% Split deconvolved traces into stim and males sessions for analysis
% Set folder
basename = '/Volumes/abdus-saboor-locker/Anna/MatingPriming/Analysis/MPOA/Deconvolved/Week';
genotype = {'WT';'ChR2'};
for week = 1:3
    for geno = 1:size(genotype,1)
        folder = strcat(basename,string(week),'/',genotype{geno},'/combined/');
        filenames = dir(folder);
        
        filenames = filenames(~ismember({filenames.name}, {'.', '..'})); % remove '.' and '..'
        filenames = filenames(arrayfun(@(f) f.name(1) ~= '.', filenames)); % remove all other non-data files
        
        for ID = 1:size(filenames,1)
            savefiles = strcat(basename,string(week),'/',genotype{geno});
            cd(savefiles);

            csv_file = fullfile(filenames(1).folder,filenames(ID).name);
            neuron_all = importCellDataMatrix(csv_file);

            fparts = find(filenames(ID).name== '_');
            fpart_end = find(filenames(ID).name== '.');
        
            mouse = filenames(ID).name(1:fparts(2)-1);
            session = filenames(ID).name(fparts(2)+1:fparts(3)-1);
        
            % Find where split between sessions is 
            split = find(diff(neuron_all.time)>1);
       
            % Stim
            neuron.time = neuron_all.time(1:split);
            neuron.values = neuron_all.values(1:split,:);
        
            condition = 'stim';
        
            save(strcat(mouse,'_',condition,'_',session,'_neural.mat'),'neuron','mouse')
        
            % Male
            neuron.time = neuron_all.time(split+1:end)-neuron_all.time(split+1);
            neuron.values = neuron_all.values(split+1:end,:);
            
            condition = 'male';
        
            save(strcat(mouse,'_',condition,'_',session,'_neural.mat'),'neuron','mouse')
        end
    end
end

%% Get camera frames from sync data
clear;
clc;
% Set folder
cd '/Volumes/abdus-saboor-locker/Anna/MatingPriming/Analysis/MPOA';
basename = '/Volumes/abdus-saboor-locker/Anna/MatingPriming/Sync/Week';
genotype = {'WT';'ChR2'};
for geno = 1:size(genotype,1)
    for week = 1:3
        folder = strcat(basename,string(week),'/',genotype{geno});
        filenames = dir(folder);
        
        filenames = filenames(~ismember({filenames.name}, {'.', '..'})); % remove '.' and '..'
        filenames = filenames(arrayfun(@(f) f.name(1) ~= '.', filenames)); % remove all other non-data files
        
        fps = 20; % scope frame rate
        scan_rate = 1017;
        
        for ID = 1:size(filenames,1)
            data_mouse = fullfile(filenames(1).folder,filenames(ID).name);
            
            all_sessions = dir(data_mouse);
            all_sessions = all_sessions(~ismember({all_sessions.name}, {'.', '..'})); % remove '.' and '..'
            all_sessions = all_sessions(arrayfun(@(f) f.name(1) ~= '.', all_sessions)); % remove all other non-data files
            
            % Remove Windows system junk (like desktop.ini, thumbs.db, etc.)
            junkNames = {'desktop.ini', 'Thumbs.db'};
            all_sessions = all_sessions(~ismember(lower({all_sessions.name}), junkNames));
        
            % Get mouse ID
            fparts = find(filenames(ID).name== '-');
            mouse = filenames(ID).name(1:fparts(2)-1);
        
            filestart = '/Volumes/abdus-saboor-locker/Anna/MatingPriming/Analysis/MPOA/Deconvolved/Week';
            for session = 1:size(all_sessions,1)
                data_location = fullfile(all_sessions(1).folder,all_sessions(session).name);
            
                data = TDTbin2mat(data_location);
                disp(filenames(ID).name);
                disp(all_sessions(session).name);
                
                camera1 = data.streams.Wav1.data;
                scope = data.streams.Wav2.data;
                camera2 = data.streams.Wav3.data;
            
                fparts = find(all_sessions(session).name== '_');
                condition = all_sessions(session).name(1:fparts(1)-1);
        
                fparts = find(all_sessions(session).name== '-');
                date_time = all_sessions(session).name(fparts(1)+1:end);

                neural_data = strcat(filestart,string(week),'/',genotype{geno},'/',mouse,'_',condition,'_','week',string(week),'_neural.mat');
                
                if isfile(neural_data)
                    load(neural_data)
                    sync_imaging(neuron,scope,camera1,camera2,scan_rate,mouse,condition,week,genotype{geno},date_time)
                end
            end
        end
    end
end

%% Sync with behavioral events (Male)
clear;
clc;

load('/Volumes/abdus-saboor-locker/Anna/MatingPriming/Analysis/MPOA/MPOA_behavior_all.mat')

folder = '/Volumes/abdus-saboor-locker/Anna/MatingPriming/Analysis/MPOA/Synced/Male/';
filenames = dir(folder);
filenames = filenames(~ismember({filenames.name}, {'.', '..'})); % remove '.' and '..'
filenames = filenames(arrayfun(@(f) f.name(1) ~= '.', filenames)); % remove all other non-data files

fps = 20; % Neural data collected at 20Hz
for ID = 1:size(filenames,1)
    data_mouse = fullfile(filenames(1).folder,filenames(ID).name);

    load(data_mouse)

    fparts = find(mouse== '_');
    fparts2 = find(mouse=='-');

    mouseID = find(allmice_behavior.mice == strcat(mouse(fparts+1:end),mouse(fparts),mouse(1:fparts2-1),mouse(fparts2+1:fparts-1)));

    if ~isnan(str2double(condition(end)))
        session = str2double(condition(end));
    else
        session = 1;
    end

    if genotype == "ChR2" & week == 1
        camera_fps = 2;
    else
        camera_fps = 4;
    end

    timelock_all_neural_cell_ITI_struct(allmice_behavior,neuron,fps,camera_fps,mouse,condition,genotype,week,session,mouseID)
end
