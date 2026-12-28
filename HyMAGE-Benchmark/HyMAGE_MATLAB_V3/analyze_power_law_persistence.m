function [result_data, gaps] = analyze_power_law_persistence(hypergraph)
    H = spones(hypergraph.incidence_matrix);
    [time, node] = find(H.');
    intervals = diff(time(:));
    gaps = intervals(diff(node(:)) == 0);
    gaps = gaps(:);
    expected = nnz(H) - nnz(sum(H, 2));
    if numel(gaps) ~= expected || any(gaps <= 0)
        error('HyMAGE:EventTimes', 'Inconsistent node participation times.');
    end
    if isempty(gaps)
        result_data = zeros(0, 2);
    else
        [values, ~, bin] = unique(gaps);
        counts = accumarray(bin(:), 1);
        result_data = [values(:), counts(:)];
    end
    if ~exist('results', 'dir')
        mkdir('results');
    end
    filename = fullfile('results', [hypergraph.datatype '_power_law_persistence.txt']);
    fid = fopen(filename, 'w');
    if fid < 0
        error('HyMAGE:Output', 'Cannot write %s.', filename);
    end
    guard = onCleanup(@() fclose(fid));
    if ~isempty(result_data)
        fprintf(fid, '%.0f\t%.0f\n', result_data.');
    end
    clear guard
    if ~isempty(result_data)
        plot_loglog_analysis(result_data(:, 1), result_data(:, 2), 'Inter-event time', 'Count');
    end
end
