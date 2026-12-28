function result_data = analyze_intersecting_pairs(hypergraph, cumulative)
    if nargin < 2
        [~, cumulative] = analyze_intersection_sizes(hypergraph, false);
    end
    num_edges = size(hypergraph.incidence_matrix, 2);
    cumulative = cumulative(:);
    if numel(cumulative) ~= num_edges || any(diff([0; cumulative]) < 0) || any(diff([0; cumulative]) > (0:num_edges-1).')
        error('HyMAGE:Pairs', 'Invalid cumulative pair counts.');
    end
    step = max(1, floor(num_edges / 20));
    checkpoints = unique([step:step:num_edges, num_edges]).';
    total = checkpoints .* (checkpoints - 1) / 2;
    counts = cumulative(checkpoints);
    valid = total > 0 & counts > 0;
    result_data = [total(valid), counts(valid)];
    if ~exist('results', 'dir')
        mkdir('results');
    end
    path = fullfile('results', [hypergraph.datatype '_intersecting_pairs.txt']);
    fid = fopen(path, 'w');
    if fid < 0
        error('HyMAGE:Output', 'Cannot write %s.', path);
    end
    guard = onCleanup(@() fclose(fid));
    if ~isempty(result_data)
        fprintf(fid, '%.0f\t%.0f\n', result_data.');
    end
    clear guard
    if size(result_data, 1) >= 2
        plot_loglog_analysis(result_data(:, 1), result_data(:, 2), ...
            '# of all pairs', '# of intersecting pairs');
    end
end
