function hypergraph = load_hypergraph_data(data_file, datatype)

    fprintf('Loading data from %s...\n', data_file);
    
    edges = {};
    all_nodes = [];
    
    fid = fopen(data_file, 'rt');
    if fid == -1
        error('无法打开文件: %s', data_file);
    end
    
    data = textscan(fid, '%s', 'Delimiter', '\n', 'whitespace', '');
    lines = data{1};
    fclose(fid);
    
    for i = 1:length(lines)
        line = strtrim(lines{i});
        if isempty(line)
            continue;
        end
        
        parts = strsplit(line);
        if length(parts) < 2
            continue;
        end
        
        edge_id = str2double(parts{1});
        if isnan(edge_id)
            continue;
        end
        
        nodes_raw = cellfun(@str2double, parts(2:end));
        nodes_in_edge = nodes_raw(~isnan(nodes_raw));
        
        if isempty(nodes_in_edge)
            continue;
        end
        
        edges{end+1} = {edge_id, nodes_in_edge};
        all_nodes = [all_nodes; nodes_in_edge(:)];
    end
    
    all_nodes = all_nodes(~isnan(all_nodes));
    
    unique_nodes = unique(all_nodes);
    num_nodes = length(unique_nodes);
    num_edges = length(edges);
    
    fprintf('Loaded %d hyperedges and %d nodes.\n', num_edges, num_nodes);
    
    node2idx = containers.Map(num2cell(unique_nodes), num2cell(0:num_nodes-1));
    
    I = [];
    J = [];
    node2edge = containers.Map('KeyType', 'double', 'ValueType', 'any');
    
    for edge_idx = 1:num_edges
        edge_data = edges{edge_idx};
        nodes = edge_data{2};
        
        for node_val = nodes
            if isKey(node2idx, node_val)
                node_idx = node2idx(node_val) + 1;
                I = [I; node_idx];
                J = [J; edge_idx];
                
                if isKey(node2edge, node_val)
                    node2edge(node_val) = [node2edge(node_val), edge_idx];
                else
                    node2edge(node_val) = [edge_idx];
                end
            end
        end
    end

    incidence_matrix = sparse(I, J, 1, num_nodes, num_edges);
    
    hypergraph = struct();
    hypergraph.edges = edges;
    hypergraph.nodes = unique_nodes;
    hypergraph.node2edge = node2edge;
    hypergraph.node2idx = node2idx;
    hypergraph.incidence_matrix = incidence_matrix;
    hypergraph.datatype = datatype;
end 