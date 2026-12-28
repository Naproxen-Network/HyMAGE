function located = diagnose_path(filename)
    if nargin < 1 || isempty(filename)
        filename = 'LLM_Hyperedges-CS.txt';
    end
    filename = char(filename);
    folders = {pwd, fullfile(pwd, 'Hypergraph-Datasets'), ...
        fullfile(pwd, '..', 'Hypergraph-Datasets'), ...
        fullfile(pwd, '..', '..', 'Hypergraph-Datasets')};
    candidates = [{filename}, cellfun(@(d) fullfile(d, filename), folders, 'UniformOutput', false)];
    located = '';
    fprintf('Working directory: %s\n', pwd);
    for i = 1:numel(candidates)
        file = candidates{i};
        if exist(file, 'file') ~= 2
            continue;
        end
        fid = fopen(file, 'rt');
        if fid == -1
            fprintf('Cannot read %s.\n', file);
            continue;
        end
        guard = onCleanup(@() fclose(fid));
        first = fgetl(fid);
        clear guard
        located = file;
        fprintf('Found %s\n', file);
        if ischar(first)
            fprintf('First line: %s\n', first);
        end
        return;
    end
    fprintf('No readable match for %s. Specify an absolute path.\n', filename);
end
