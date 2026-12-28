function result_data = analyze_degrees(hypergraph)
    fprintf('Analyzing degrees...\n');
    H = spones(hypergraph.incidence_matrix);
    degree_list = full(sum(H, 2));
    [degrees, ~, freq_idx] = unique(degree_list(:));
    freq = accumarray(freq_idx(:), 1);
    result_data = [degrees(:), freq(:)];
    if ~exist('results', 'dir')
        mkdir('results');
    end
    result_file = fullfile('results', [hypergraph.datatype '_degrees.txt']);
    dlmwrite(result_file, result_data, 'delimiter', ' ', 'precision', '%.0f');
    keep = degrees > 0;
    if any(keep)
        plot_loglog_analysis(degrees(keep), freq(keep), 'Degree', 'Count');
    end
    fprintf('The average degree of nodes: %.2f\n', mean(degree_list));
end
