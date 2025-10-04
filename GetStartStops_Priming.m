function behavior_struct = GetStartStops_Priming(Behavior,Subject,Durations,Starts,Stops,fps,mouse,condition,genotype)
% Organize starts, stops, and durations of each behavior into a struct
behavior_struct = struct;

behavior_struct.behaviors = unique(Behavior);
behavior_struct.subjects = unique(Subject);

for m = 1:size(behavior_struct.subjects,1)
    for b = 1:size(behavior_struct.behaviors,1)
        % Find intersection of subject and behavior
        temp1 = Subject == behavior_struct.subjects(m);
        temp2 = Behavior == behavior_struct.behaviors(b);


        behavior_struct.subject(m).behavior(b).starts = Starts((temp1 + temp2) == 2);
        behavior_struct.subject(m).behavior(b).stops = Stops((temp1 + temp2) == 2);
        behavior_struct.subject(m).behavior(b).durations = Durations((temp1 + temp2) == 2);
    
        % convert to frames
        behavior_struct.subject(m).behavior(b).starts_frames = round(behavior_struct.subject(m).behavior(b).starts*fps);
        behavior_struct.subject(m).behavior(b).stops_frames = round(behavior_struct.subject(m).behavior(b).stops*fps);
        behavior_struct.subject(m).behavior(b).durations_frames = round(behavior_struct.subject(m).behavior(b).durations*fps);
    end
end

% rename subjects to M and F
subs = char(behavior_struct.subjects);
if subs(1,1) == 'm'
    behavior_struct.subjects(1,:) = "male";
    behavior_struct.subjects(2,:) = "female";
elseif subs(2,1) == 'm'
    behavior_struct.subjects(2,:) = "male";
    behavior_struct.subjects(1,:) = "female";
end

%% save
save(strcat(mouse,'_',genotype,'_',condition,'_startsstops.mat'),'behavior_struct')
