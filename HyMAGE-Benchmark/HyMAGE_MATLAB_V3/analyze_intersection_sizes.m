function [result_data, cumulative] = analyze_intersection_sizes(hypergraph, save_results)
    if nargin < 2
        save_results = true;
    end
    H = spones(hypergraph.incidence_matrix);
    num_edges = size(H, 2);
    sizes = full(sum(H, 1)).';
    histogram = zeros(max(sizes), 1);
    new_pairs = zeros(num_edges, 1);
    block_size = max(1, min(512, floor(4000000 / max(1, num_edges))));
    for first = 1:block_size:num_edges
        last = min(num_edges, first + block_size - 1);
        overlaps = H(:, first:last).' * H(:, 1:last);
        overlaps = tril(overlaps, first - 2);
        [row, col, shared] = find(overlaps);
        shared = shared(:);
        if isempty(shared)
            continue;
        end
        if any(shared > min(sizes(first - 1 + row(:)), sizes(col(:))))
            error('HyMAGE:Intersection', 'Intersection exceeds the incident edge size.');
        end
        histogram = histogram + accumarray(shared, 1, [numel(histogram), 1]);
        new_pairs(first:last) = accumarray(row(:), 1, [last - first + 1, 1]);
    end
    cumulative = cumsum(new_pairs);
    keys = find(histogram > 0);
    result_data = [keys(:), histogram(keys(:))];
    d = full(sum(H, 2));
    if sum(histogram) ~= sum(new_pairs) || sum(keys(:) .* histogram(keys(:))) ~= sum(d .* (d - 1) / 2)
        error('HyMAGE:Counts', 'Inconsistent intersection counts.');
    end
    if ~save_results
        return;
    end
    if ~exist('results', 'dir')
        mkdir('results');
    end
    path = fullfile('results', [hypergraph.datatype '_intersection_sizes.txt']);
    fid = fopen(path, 'w');
    if fid < 0
        error('HyMAGE:Output', 'Cannot write %s.', path);
    end
    guard = onCleanup(@() fclose(fid));
    if ~isempty(result_data)
        fprintf(fid, '%.0f\t%.0f\n', result_data.');
    end
    clear guard
    if numel(keys) >= 2
        plot_loglog_analysis(keys, histogram(keys), 'Intersection size', 'Count');
    end
end
