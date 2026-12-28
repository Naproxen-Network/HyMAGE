function generated_figures = diagnose_figures(data_file, input_format)
    if nargin < 1
        data_file = [];
    end
    if nargin < 2
        input_format = 'nodes';
    end
    initial = findall(0, 'Type', 'figure');
    graph_data = example_usage(data_file, input_format);
    if isempty(graph_data)
        generated_figures = 0;
        return;
    end
    drawnow;
    current = findall(0, 'Type', 'figure');
    added = current(~ismember(current, initial));
    generated_figures = numel(added);
    fprintf('Figures generated: %d\n', generated_figures);
    for i = 1:generated_figures
        ax = findobj(added(i), 'Type', 'axes');
        if ~isempty(ax)
            name = get(get(ax(1), 'XLabel'), 'String');
            fprintf('  %d. %s\n', i, name);
        end
    end
    if generated_figures < 8
        fprintf('Some metrics may have too few valid observations to plot.\n');
    end
end
