function [result_data, scores, by_threshold, thresholds] = analyze_hypercoreness(hypergraph, min_h)
    if nargin < 2 || isempty(min_h)
        min_h = 2;
    end
    validateattributes(min_h, {'numeric'}, {'scalar','integer','positive','finite'});
    H = spones(hypergraph.incidence_matrix);
    n = size(H, 1);
    sizes = full(sum(H, 1));
    thresholds = double(min_h):max(sizes);
    scores = zeros(n, 1);
    if nargout >= 3
        by_threshold = zeros(n, numel(thresholds));
    end

    ends = unique(sizes(sizes >= min_h));
    first = double(min_h);
    for last = reshape(ends, 1, [])
        active = H(:, sizes >= first);
        core = peel_hyperedges(active);
        width = last - first + 1;
        scores = scores + width * core;
        if nargout >= 3
            cols = (first:last) - double(min_h) + 1;
            by_threshold(:, cols) = repmat(core, 1, width);
        end
        first = last + 1;
    end

    [levels, ~, bin] = unique(scores);
    counts = accumarray(bin(:), 1);
    result_data = [levels(:), counts(:)];
    if ~exist('results', 'dir')
        mkdir('results');
    end
    filename = fullfile('results', [hypergraph.datatype '_hypercoreness.txt']);
    dlmwrite(filename, result_data, 'delimiter', ' ', 'precision', '%.0f');
    positive = levels > 0;
    if any(positive)
        plot_loglog_analysis(levels(positive), counts(positive), 'Hypercoreness', 'Count');
    end
end

function core = peel_hyperedges(H)
    [n, m] = size(H);
    core = full(sum(H, 2));
    [degrees, order] = sort(core);
    position = zeros(n, 1);
    position(order) = (1:n).';
    bucket_sizes = accumarray(degrees + 1, 1);
    first_in_bucket = 1 + [0; cumsum(bucket_sizes(1:end-1))];

    [vertices, ~] = find(H);
    [incident, ~] = find(H.');
    edge_start = 1 + [0; cumsum(full(sum(H, 1)).')];
    node_start = 1 + [0; cumsum(core)];
    present = true(m, 1);
    for i = 1:n
        v = order(i);
        level = core(v);
        for p = node_start(v):(node_start(v + 1) - 1)
            e = incident(p);
            if ~present(e)
                continue;
            end
            present(e) = false;
            for q = edge_start(e):(edge_start(e + 1) - 1)
                u = vertices(q);
                d = core(u);
                if d <= level
                    continue;
                end
                old = position(u);
                head = first_in_bucket(d + 1);
                other = order(head);
                order(old) = other;
                position(other) = old;
                order(head) = u;
                position(u) = head;
                first_in_bucket(d + 1) = head + 1;
                core(u) = d - 1;
            end
        end
    end
end
