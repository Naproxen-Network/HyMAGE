function hypergraph = example_usage(data_file, input_format, datatype)
    if nargin < 2 || isempty(input_format)
        input_format = 'nodes';
    end
    if nargin < 1 || isempty(data_file)
        [name, folder] = uigetfile({'*.txt;*.tsv;*.csv', 'Hyperedge lists'; '*.*', 'All files'});
        if isequal(name, 0)
            hypergraph = [];
            return;
        end
        data_file = fullfile(folder, name);
        choice = questdlg('第一列是什么？', '输入格式', '节点编号', '超边编号', '取消', '节点编号');
        if strcmp(choice, '超边编号')
            input_format = 'edge_id';
        elseif strcmp(choice, '节点编号')
            input_format = 'nodes';
        else
            hypergraph = [];
            return;
        end
    end
    if nargin < 3 || isempty(datatype)
        [~, datatype] = fileparts(data_file);
    end
    hypergraph = load_hypergraph_data(data_file, datatype, input_format);
    analyze_degrees(hypergraph);
    analyze_hyperedge_sizes(hypergraph);
    [~, cumulative] = analyze_intersection_sizes(hypergraph);
    analyze_singular_values(hypergraph);
    analyze_intersecting_pairs(hypergraph, cumulative);
    analyze_group_degrees(hypergraph);
    analyze_hypercoreness(hypergraph);
    analyze_power_law_persistence(hypergraph);
end
