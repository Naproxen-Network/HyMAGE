function result_data = analyze_hyperedge_sizes(hypergraph)
    fprintf('Analyzing hyperedge sizes...\n');
    H = spones(hypergraph.incidence_matrix);
    size_list = full(sum(H, 1)).';
    [sizes, ~, freq_idx] = unique(size_list(:));
    freq = accumarray(freq_idx(:), 1);
    result_data = [sizes(:), freq(:)];
    if ~exist('results', 'dir')
        mkdir('results');
    end
    result_file = fullfile('results', [hypergraph.datatype '_hyperedge_sizes.txt']);
    dlmwrite(result_file, result_data, 'delimiter', ' ', 'precision', '%.0f');
    plot_loglog_analysis(sizes, freq, 'Edge size', 'Count');
    fprintf('The average size of edges: %.2f\n', mean(size_list));
end
