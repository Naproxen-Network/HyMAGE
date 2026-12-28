function analyze_hypercoreness(hypergraph)

    fprintf('分析超核度分布...\n');
    fprintf('Analyzing hypercoreness distribution (P9)...\n');
    
    edges = hypergraph.edges;
    num_edges = length(edges);
    node2edge = hypergraph.node2edge;
    node_keys = keys(node2edge);
    num_nodes = length(node_keys);
    
    fprintf('📊 Dataset info: %d nodes, %d hyperedges\n', num_nodes, num_edges);
    
    fprintf('\n🔍 Computing hypercoreness (k-core decomposition)...\n');
    fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    
    node_to_idx = containers.Map('KeyType', 'double', 'ValueType', 'double');
    idx_to_node = zeros(num_nodes, 1);
    for i = 1:num_nodes
        node_to_idx(node_keys{i}) = i;
        idx_to_node(i) = node_keys{i};
    end
    
    degrees = zeros(num_nodes, 1);
    for i = 1:num_nodes
        node = node_keys{i};
        edge_indices = node2edge(node);
        if isscalar(edge_indices)
            degrees(i) = 1;
        else
            degrees(i) = length(edge_indices);
        end
    end
    
    hypercoreness = zeros(num_nodes, 1);
    remaining_nodes = true(num_nodes, 1);
    current_degrees = degrees;
    
    k = 1;
    max_k = max(degrees);
    
    while any(remaining_nodes)
        nodes_to_remove = find(remaining_nodes & current_degrees < k);
        
        if isempty(nodes_to_remove)
            k = k + 1;
            if k > max_k
                hypercoreness(remaining_nodes) = k - 1;
                break;
            end
        else
            hypercoreness(nodes_to_remove) = k - 1;
            remaining_nodes(nodes_to_remove) = false;
            
            for i = find(remaining_nodes)'
                node = idx_to_node(i);
                edge_indices = node2edge(node);
                if isscalar(edge_indices)
                    edge_indices = [edge_indices];
                end
                
                effective_degree = 0;
                for e_idx = edge_indices
                    if e_idx <= num_edges
                        edge_nodes = edges{e_idx}{2};
                        has_remaining = false;
                        for en = edge_nodes
                            if isKey(node_to_idx, en)
                                en_idx = node_to_idx(en);
                                if en_idx ~= i && remaining_nodes(en_idx)
                                    has_remaining = true;
                                    break;
                                end
                            end
                        end
                        if has_remaining
                            effective_degree = effective_degree + 1;
                        end
                    end
                end
                current_degrees(i) = effective_degree;
            end
        end
        
        remaining_count = sum(remaining_nodes);
        if mod(k, 10) == 0 || remaining_count < num_nodes * 0.1
            fprintf('📈 k=%d, remaining nodes: %d (%.1f%%)\n', ...
                    k, remaining_count, 100 * remaining_count / num_nodes);
        end
    end
    
    fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    fprintf('🎯 Hypercoreness computation completed!\n');
    fprintf('📊 Max hypercoreness: %d\n', max(hypercoreness));
    fprintf('📊 Average hypercoreness: %.2f\n', mean(hypercoreness));
    
    [unique_coreness, ~, freq_idx] = unique(hypercoreness);
    freq = accumarray(freq_idx, 1);
    
    valid_idx = unique_coreness > 0;
    if any(valid_idx)
        plot_coreness = unique_coreness(valid_idx);
        plot_freq = freq(valid_idx);
    else
        plot_coreness = unique_coreness;
        plot_freq = freq;
    end
    
    if length(plot_coreness) >= 2
        plot_loglog_analysis(plot_coreness, plot_freq, 'Hypercoreness', 'Count');
        fprintf('图表已生成: Hypercoreness distribution\n');
    else
        fprintf('⚠️  Insufficient data for plot (need at least 2 distinct values).\n');
    end
    
    if exist('results', 'dir') ~= 7
        mkdir('results');
    end
    
    result_file = sprintf('results/%s_hypercoreness.txt', hypergraph.datatype);
    fid = fopen(result_file, 'w');
    for i = 1:length(unique_coreness)
        fprintf(fid, '%d %d\n', unique_coreness(i), freq(i));
    end
    fclose(fid);
    
    fprintf('✅ Results saved to: %s\n', result_file);
    fprintf('超核度分布分析完成！\n');
end
