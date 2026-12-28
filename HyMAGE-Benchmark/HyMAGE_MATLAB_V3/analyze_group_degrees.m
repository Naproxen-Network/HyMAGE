function analyze_group_degrees(hypergraph)

    edges = hypergraph.edges;
    num_edges = length(edges);

    group_counts = containers.Map('KeyType', 'char', 'ValueType', 'double');

    for i = 1:num_edges

        hyperedge_nodes = edges{i}{2};
        num_nodes_in_edge = length(hyperedge_nodes);

        if num_nodes_in_edge >= 2
            pairs = nchoosek(hyperedge_nodes, 2);
            for p_idx = 1:size(pairs, 1)
                pair = sort(pairs(p_idx, :));
                key = sprintf('%d-%d', pair(1), pair(2));
                if isKey(group_counts, key)
                    group_counts(key) = group_counts(key) + 1;
                else
                    group_counts(key) = 1;
                end
            end
        end

        if num_nodes_in_edge >= 3
            if num_nodes_in_edge > 20
                sample_nodes = hyperedge_nodes(randperm(num_nodes_in_edge, 20));
            else
                sample_nodes = hyperedge_nodes;
            end

            triples = nchoosek(sample_nodes, 3);
            for t_idx = 1:size(triples, 1)
                triple = sort(triples(t_idx, :));
                key = sprintf('%d-%d-%d', triple(1), triple(2), triple(3));
                if isKey(group_counts, key)
                    group_counts(key) = group_counts(key) + 1;
                else
                    group_counts(key) = 1;
                end
            end
        end
    end

    if group_counts.Count == 0
        return;
    end

    group_degrees = cell2mat(values(group_counts));

    if ~isempty(group_degrees)

        [unique_degrees, ~, idx] = unique(group_degrees(:));
        counts = accumarray(idx(:), 1);
        degrees = double(unique_degrees);
        freq = double(counts);

        if length(degrees) >= 2
            plot_loglog_analysis(degrees, freq, 'Group degree', 'Count');
        end

        if exist('results', 'dir') ~= 7
            mkdir('results');
        end
        result_data = [degrees(:), freq(:)];
        dlmwrite(sprintf('results/%s_group_degrees.txt', hypergraph.datatype), result_data, 'delimiter', '\t');
    end
end
