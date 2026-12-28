function [hypergraph, ip_error, r] = example_usage(data_file, input_format, datatype, reference, reference_format)
    hypergraph = [];
    ip_error = NaN;
    r = NaN;
    if nargin < 2 || isempty(input_format)
        input_format = 'nodes';
    end
    if nargin < 1 || isempty(data_file)
        [name, folder] = uigetfile({'*.txt;*.tsv;*.csv', 'Hyperedge lists'; '*.*', 'All files'}, ...
                                   'Select a time-ordered hyperedge list');
        if isequal(name, 0)
            return;
        end
        data_file = fullfile(folder, name);
        choice = questdlg('What does the first column contain?', 'Input format', ...
                          'Node IDs', 'Hyperedge IDs', 'Cancel', 'Node IDs');
        if strcmp(choice, 'Hyperedge IDs')
            input_format = 'edge_id';
        elseif strcmp(choice, 'Node IDs')
            input_format = 'nodes';
        else
            return;
        end
    end
    if nargin < 3 || isempty(datatype)
        [~, datatype] = fileparts(data_file);
    end
    if nargin < 4
        reference = [];
    end
    if nargin < 5 || isempty(reference_format)
        reference_format = input_format;
    end
    hypergraph = load_hypergraph_data(data_file, datatype, input_format);
    if ~isempty(reference) && (ischar(reference) || isstring(reference))
        reference = load_hypergraph_data(reference, 'Reference', reference_format);
    end
    analyze_degrees(hypergraph);
    analyze_hyperedge_sizes(hypergraph);
    [~, cumulative] = analyze_intersection_sizes(hypergraph);
    analyze_singular_values(hypergraph);
    [~, ip_error, r] = analyze_intersecting_pairs(hypergraph, cumulative, reference);
    analyze_group_degrees(hypergraph);
    analyze_hypercoreness(hypergraph);
    analyze_power_law_persistence(hypergraph);
end
