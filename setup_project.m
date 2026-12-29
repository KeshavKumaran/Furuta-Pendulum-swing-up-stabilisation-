function setup_project()
% Call from the repository root before using project functions.
root = fileparts(mfilename('fullpath'));
folders = {'src/dynamics','src/control','src/simulation','scripts/demos', ...
    'scripts/validation','tests','visualization'};
for i = 1:numel(folders)
    addpath(fullfile(root,folders{i}));
end
end
