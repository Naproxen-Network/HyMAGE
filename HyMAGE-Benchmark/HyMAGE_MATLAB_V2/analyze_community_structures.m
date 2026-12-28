function analyze_community_structures(hypergraph, save_prefix, save_format)

    if nargin < 2
        save_prefix = hypergraph.datatype;
    end
    if nargin < 3
        save_format = 'manual';
    end
    
    is_manual_mode = strcmpi(save_format, 'manual');
    
    fprintf('\n');
    fprintf('╔══════════════════════════════════════════════════════════╗\n');
    fprintf('║     P12. Community Structures Analysis                   ║\n');
    fprintf('╚══════════════════════════════════════════════════════════╝\n\n');
    
    output_dir = 'community_results';
    plots_dir = fullfile(output_dir, 'plots');
    data_dir = fullfile(output_dir, 'data');
    
    if ~exist(output_dir, 'dir')
        mkdir(output_dir);
        fprintf('📂 创建社团分析输出目录: %s\n', output_dir);
    end
    if ~exist(plots_dir, 'dir')
        mkdir(plots_dir);
    end
    if ~exist(data_dir, 'dir')
        mkdir(data_dir);
    end
    
    edges = hypergraph.edges;
    num_edges = length(edges);
    node2edge = hypergraph.node2edge;
    node_keys = keys(node2edge);
    num_nodes = length(node_keys);
    
    fprintf('📊 Dataset: %s\n', hypergraph.datatype);
    fprintf('📊 Nodes: %d, Hyperedges: %d\n\n', num_nodes, num_edges);
    
    figure_counter = 0;
    
    function save_community_figure(fig_handle, fig_name)
        if ~is_manual_mode
            figure_counter = figure_counter + 1;
            file_name = sprintf('%s_community_%d_%s', save_prefix, figure_counter, fig_name);
            file_path = fullfile(plots_dir, [file_name, '.', save_format]);
            
            fprintf('💾 Saving: %s\n', file_path);
            
            if strcmpi(save_format, 'pdf')
                exportgraphics(fig_handle, file_path, 'ContentType', 'vector');
            else
                saveas(fig_handle, file_path);
            end
            close(fig_handle);
        end
    end
    
    fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    fprintf('步骤 1: 构建超图邻接矩阵...\n');
    
    node_to_idx = containers.Map('KeyType', 'double', 'ValueType', 'double');
    for i = 1:num_nodes
        node_to_idx(node_keys{i}) = i;
    end
    
    adj_matrix = sparse(num_nodes, num_nodes);
    
    for e = 1:num_edges
        edge_nodes = edges{e}{2};
        n = length(edge_nodes);
        if n >= 2
            for i = 1:n
                for j = (i+1):n
                    if isKey(node_to_idx, edge_nodes(i)) && isKey(node_to_idx, edge_nodes(j))
                        idx_i = node_to_idx(edge_nodes(i));
                        idx_j = node_to_idx(edge_nodes(j));
                        weight = 1 / n;
                        adj_matrix(idx_i, idx_j) = adj_matrix(idx_i, idx_j) + weight;
                        adj_matrix(idx_j, idx_i) = adj_matrix(idx_j, idx_i) + weight;
                    end
                end
            end
        end
    end
    
    fprintf('✅ 邻接矩阵构建完成 (稀疏度: %.4f%%)\n\n', ...
            100 * nnz(adj_matrix) / (num_nodes^2));
    
    fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    fprintf('步骤 2: 谱聚类社团检测 (Spectral Clustering)...\n');
    
    try
        degree_vec = full(sum(adj_matrix, 2));
        D = spdiags(degree_vec, 0, num_nodes, num_nodes);
        
        D_inv_sqrt = spdiags(1./sqrt(degree_vec + eps), 0, num_nodes, num_nodes);
        L_norm = speye(num_nodes) - D_inv_sqrt * adj_matrix * D_inv_sqrt;
        
        num_clusters_range = [2, 5, 10, 20];
        spectral_results = struct();
        
        fprintf('🔍 计算拉普拉斯矩阵特征分解...\n');
        k_max = min(max(num_clusters_range) + 1, num_nodes - 1);
        [V, D_eig] = eigs(L_norm, k_max, 'smallestabs');
        eigenvalues = diag(D_eig);
        
        figure('Position', [100, 100, 800, 600]);
        plot(1:length(eigenvalues), sort(eigenvalues), 'o-', ...
             'MarkerSize', 10, 'MarkerFaceColor', [0, 0, 0.5], ...
             'Color', [0, 0, 0.5], 'LineWidth', 2);
        xlabel('Index', 'FontSize', 40, 'FontWeight', 'bold');
        ylabel('Eigenvalue', 'FontSize', 40, 'FontWeight', 'bold');
        set(gca, 'FontSize', 36, 'FontWeight', 'bold', 'LineWidth', 2);
        grid off; box off;
        save_community_figure(gcf, 'eigenvalue_spectrum');
        
        best_modularity = -inf;
        best_k = 2;
        best_labels = [];
        
        for k = num_clusters_range
            if k >= num_nodes
                continue;
            end
            
            try
                labels = kmeans(V(:, 1:k), k, 'Replicates', 5, 'MaxIter', 100);
                
                modularity = compute_hypergraph_modularity(adj_matrix, labels);
                
                spectral_results(k).labels = labels;
                spectral_results(k).modularity = modularity;
                
                fprintf('   k=%d: 模块度=%.4f\n', k, modularity);
                
                if modularity > best_modularity
                    best_modularity = modularity;
                    best_k = k;
                    best_labels = labels;
                end
            catch
                fprintf('   k=%d: 聚类失败\n', k);
            end
        end
        
        fprintf('✅ 最佳社团数: k=%d, 模块度=%.4f\n\n', best_k, best_modularity);
        
    catch ME
        fprintf('⚠️ 谱聚类出错: %s\n\n', ME.message);
        best_labels = ones(num_nodes, 1);
        best_modularity = 0;
        best_k = 1;
    end
    
    fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    fprintf('步骤 3: 标签传播社团检测 (Label Propagation)...\n');
    
    try
        lp_labels = label_propagation_hypergraph(adj_matrix, 50);
        lp_modularity = compute_hypergraph_modularity(adj_matrix, lp_labels);
        lp_num_communities = length(unique(lp_labels));
        
        fprintf('✅ 检测到 %d 个社团, 模块度=%.4f\n\n', lp_num_communities, lp_modularity);
    catch ME
        fprintf('⚠️ 标签传播出错: %s\n\n', ME.message);
        lp_labels = ones(num_nodes, 1);
        lp_modularity = 0;
        lp_num_communities = 1;
    end
    
    fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    fprintf('步骤 4: 贪婪模块度优化 (Greedy Modularity)...\n');
    
    try
        [greedy_labels, greedy_modularity] = greedy_modularity_optimization(adj_matrix);
        greedy_num_communities = length(unique(greedy_labels));
        
        fprintf('✅ 检测到 %d 个社团, 模块度=%.4f\n\n', greedy_num_communities, greedy_modularity);
    catch ME
        fprintf('⚠️ 贪婪优化出错: %s\n\n', ME.message);
        greedy_labels = ones(num_nodes, 1);
        greedy_modularity = 0;
        greedy_num_communities = 1;
    end
    
    fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    fprintf('步骤 5: 计算社团质量指标...\n\n');
    
    all_results = {
        struct('name', 'Spectral', 'labels', best_labels, 'modularity', best_modularity, 'k', best_k);
        struct('name', 'LabelProp', 'labels', lp_labels, 'modularity', lp_modularity, 'k', lp_num_communities);
        struct('name', 'Greedy', 'labels', greedy_labels, 'modularity', greedy_modularity, 'k', greedy_num_communities);
    };
    
    [~, best_idx] = max([best_modularity, lp_modularity, greedy_modularity]);
    best_result = all_results{best_idx};
    
    fprintf('📊 最佳算法: %s (模块度=%.4f, %d个社团)\n\n', ...
            best_result.name, best_result.modularity, best_result.k);
    
    final_labels = best_result.labels;
    unique_communities = unique(final_labels);
    num_communities = length(unique_communities);
    
    community_stats = [];
    for c = 1:num_communities
        comm_id = unique_communities(c);
        comm_nodes = find(final_labels == comm_id);
        comm_size = length(comm_nodes);
        
        if comm_size > 1
            subgraph = adj_matrix(comm_nodes, comm_nodes);
            internal_edges = nnz(subgraph) / 2;
            max_edges = comm_size * (comm_size - 1) / 2;
            internal_density = internal_edges / max_edges;
        else
            internal_density = 0;
        end
        
        conductance = compute_conductance(adj_matrix, comm_nodes);
        
        cut_value = compute_hypergraph_cut(adj_matrix, comm_nodes);
        
        community_stats = [community_stats; comm_id, comm_size, internal_density, conductance, cut_value];
    end
    
    fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    fprintf('步骤 6: 生成可视化图表...\n\n');
    
    community_sizes = community_stats(:, 2);
    [unique_sizes, ~, idx] = unique(community_sizes);
    size_counts = accumarray(idx, 1);
    
    figure('Position', [100, 100, 800, 600]);
    if length(unique_sizes) > 1
        loglog(unique_sizes, size_counts, 'o', 'MarkerSize', 12, ...
               'MarkerFaceColor', [0, 0, 0.5], 'MarkerEdgeColor', [0, 0, 0.5]);
    else
        bar(unique_sizes, size_counts, 'FaceColor', [0, 0, 0.5]);
    end
    xlabel('Community size', 'FontSize', 40, 'FontWeight', 'bold');
    ylabel('Count', 'FontSize', 40, 'FontWeight', 'bold');
    set(gca, 'FontSize', 36, 'FontWeight', 'bold', 'LineWidth', 2);
    grid off; box off;
    save_community_figure(gcf, 'community_size_dist');
    
    densities = community_stats(:, 3);
    figure('Position', [100, 100, 800, 600]);
    histogram(densities, 20, 'FaceColor', [0, 0, 0.5], 'EdgeColor', 'white');
    xlabel('Internal density', 'FontSize', 40, 'FontWeight', 'bold');
    ylabel('Count', 'FontSize', 40, 'FontWeight', 'bold');
    set(gca, 'FontSize', 36, 'FontWeight', 'bold', 'LineWidth', 2);
    grid off; box off;
    save_community_figure(gcf, 'density_distribution');
    
    conductances = community_stats(:, 4);
    figure('Position', [100, 100, 800, 600]);
    histogram(conductances, 20, 'FaceColor', [0.5, 0, 0], 'EdgeColor', 'white');
    xlabel('Conductance', 'FontSize', 40, 'FontWeight', 'bold');
    ylabel('Count', 'FontSize', 40, 'FontWeight', 'bold');
    set(gca, 'FontSize', 36, 'FontWeight', 'bold', 'LineWidth', 2);
    grid off; box off;
    save_community_figure(gcf, 'conductance_distribution');
    
    figure('Position', [100, 100, 800, 600]);
    scatter(community_stats(:, 2), community_stats(:, 3), 100, [0, 0, 0.5], 'filled', 'MarkerFaceAlpha', 0.6);
    xlabel('Community size', 'FontSize', 40, 'FontWeight', 'bold');
    ylabel('Internal density', 'FontSize', 40, 'FontWeight', 'bold');
    set(gca, 'FontSize', 36, 'FontWeight', 'bold', 'LineWidth', 2);
    grid off; box off;
    save_community_figure(gcf, 'size_vs_density');
    
    figure('Position', [100, 100, 800, 600]);
    alg_names = {'Spectral', 'LabelProp', 'Greedy'};
    modularities = [best_modularity, lp_modularity, greedy_modularity];
    bar(modularities, 'FaceColor', [0, 0, 0.5]);
    set(gca, 'XTickLabel', alg_names);
    ylabel('Modularity', 'FontSize', 40, 'FontWeight', 'bold');
    set(gca, 'FontSize', 36, 'FontWeight', 'bold', 'LineWidth', 2);
    grid off; box off;
    save_community_figure(gcf, 'algorithm_comparison');
    
    fprintf('\n🎨 生成降维社团可视化...\n');
    
    try
        colors = generate_community_colors(num_communities);
        
        fprintf('   生成谱嵌入可视化 (Spectral Embedding)...\n');
        if exist('V', 'var') && size(V, 2) >= 2
            coords_spectral = V(:, 2:min(3, size(V, 2)));
            if size(coords_spectral, 2) == 1
                coords_spectral = [coords_spectral, randn(size(coords_spectral, 1), 1) * 0.1];
            end
            
            figure('Position', [100, 100, 1000, 800]);
            hold on;
            
            for c = 1:num_communities
                comm_id = unique_communities(c);
                comm_mask = (final_labels == comm_id);
                scatter(coords_spectral(comm_mask, 1), coords_spectral(comm_mask, 2), ...
                        80, colors(c, :), 'filled', 'MarkerFaceAlpha', 0.7, ...
                        'MarkerEdgeColor', colors(c, :) * 0.7, 'LineWidth', 0.5);
            end
            hold off;
            
            xlabel('Spectral dim 1', 'FontSize', 36, 'FontWeight', 'bold');
            ylabel('Spectral dim 2', 'FontSize', 36, 'FontWeight', 'bold');
            set(gca, 'FontSize', 32, 'FontWeight', 'bold', 'LineWidth', 2);
            grid off; box off;
            
            if num_communities <= 15
                legend_labels = arrayfun(@(x) sprintf('C%d', x), unique_communities, 'UniformOutput', false);
                legend(legend_labels, 'Location', 'bestoutside', 'FontSize', 14);
            end
            
            save_community_figure(gcf, 'spectral_embedding');
        end
        
        fprintf('   生成t-SNE可视化...\n');
        try
            max_nodes_tsne = 2000;
            if num_nodes > max_nodes_tsne
                sample_idx = randperm(num_nodes, max_nodes_tsne);
                adj_sample = full(adj_matrix(sample_idx, sample_idx));
                labels_sample = final_labels(sample_idx);
            else
                sample_idx = 1:num_nodes;
                adj_sample = full(adj_matrix);
                labels_sample = final_labels;
            end
            
            if exist('tsne', 'file')
                coords_tsne = tsne(adj_sample, 'NumDimensions', 2, 'Perplexity', min(30, floor(size(adj_sample, 1)/4)));
            else
                fprintf('   (t-SNE不可用，使用PCA替代)\n');
                [coeff, coords_tsne] = pca(adj_sample);
                coords_tsne = coords_tsne(:, 1:min(2, size(coords_tsne, 2)));
            end
            
            figure('Position', [100, 100, 1000, 800]);
            hold on;
            
            unique_labels_sample = unique(labels_sample);
            for c = 1:length(unique_labels_sample)
                comm_id = unique_labels_sample(c);
                comm_mask = (labels_sample == comm_id);
                color_idx = find(unique_communities == comm_id, 1);
                if isempty(color_idx)
                    color_idx = mod(c - 1, size(colors, 1)) + 1;
                end
                scatter(coords_tsne(comm_mask, 1), coords_tsne(comm_mask, 2), ...
                        80, colors(color_idx, :), 'filled', 'MarkerFaceAlpha', 0.7, ...
                        'MarkerEdgeColor', colors(color_idx, :) * 0.7, 'LineWidth', 0.5);
            end
            hold off;
            
            xlabel('t-SNE dim 1', 'FontSize', 36, 'FontWeight', 'bold');
            ylabel('t-SNE dim 2', 'FontSize', 36, 'FontWeight', 'bold');
            set(gca, 'FontSize', 32, 'FontWeight', 'bold', 'LineWidth', 2);
            grid off; box off;
            
            if length(unique_labels_sample) <= 15
                legend_labels = arrayfun(@(x) sprintf('C%d', x), unique_labels_sample, 'UniformOutput', false);
                legend(legend_labels, 'Location', 'bestoutside', 'FontSize', 14);
            end
            
            save_community_figure(gcf, 'tsne_embedding');
            
        catch ME_tsne
            fprintf('   ⚠️ t-SNE/PCA可视化失败: %s\n', ME_tsne.message);
        end
        
        fprintf('   生成MDS可视化 (Multi-Dimensional Scaling)...\n');
        try
            max_nodes_mds = 1000;
            if num_nodes > max_nodes_mds
                sample_idx_mds = randperm(num_nodes, max_nodes_mds);
                adj_mds = full(adj_matrix(sample_idx_mds, sample_idx_mds));
                labels_mds = final_labels(sample_idx_mds);
            else
                sample_idx_mds = 1:num_nodes;
                adj_mds = full(adj_matrix);
                labels_mds = final_labels;
            end
            
            adj_norm = adj_mds ./ (sqrt(sum(adj_mds.^2, 2)) + eps);
            similarity = adj_norm * adj_norm';
            distance_matrix = 1 - similarity;
            distance_matrix = max(distance_matrix, 0);
            distance_matrix = (distance_matrix + distance_matrix') / 2;
            
            coords_mds = cmdscale(distance_matrix, 2);
            
            if size(coords_mds, 2) >= 2
                figure('Position', [100, 100, 1000, 800]);
                hold on;
                
                unique_labels_mds = unique(labels_mds);
                for c = 1:length(unique_labels_mds)
                    comm_id = unique_labels_mds(c);
                    comm_mask = (labels_mds == comm_id);
                    color_idx = find(unique_communities == comm_id, 1);
                    if isempty(color_idx)
                        color_idx = mod(c - 1, size(colors, 1)) + 1;
                    end
                    scatter(coords_mds(comm_mask, 1), coords_mds(comm_mask, 2), ...
                            80, colors(color_idx, :), 'filled', 'MarkerFaceAlpha', 0.7, ...
                            'MarkerEdgeColor', colors(color_idx, :) * 0.7, 'LineWidth', 0.5);
                end
                hold off;
                
                xlabel('MDS dim 1', 'FontSize', 36, 'FontWeight', 'bold');
                ylabel('MDS dim 2', 'FontSize', 36, 'FontWeight', 'bold');
                set(gca, 'FontSize', 32, 'FontWeight', 'bold', 'LineWidth', 2);
                grid off; box off;
                
                if length(unique_labels_mds) <= 15
                    legend_labels = arrayfun(@(x) sprintf('C%d', x), unique_labels_mds, 'UniformOutput', false);
                    legend(legend_labels, 'Location', 'bestoutside', 'FontSize', 14);
                end
                
                save_community_figure(gcf, 'mds_embedding');
            end
            
        catch ME_mds
            fprintf('   ⚠️ MDS可视化失败: %s\n', ME_mds.message);
        end
        
        if num_nodes <= 500
            fprintf('   生成社团网络图...\n');
            try
                figure('Position', [100, 100, 1000, 800]);
                
                G = graph(adj_matrix, 'omitselfloops');
                
                p = plot(G, 'Layout', 'force', 'Iterations', 100, ...
                         'NodeColor', colors(final_labels, :), ...
                         'MarkerSize', 6, 'EdgeAlpha', 0.1, 'EdgeColor', [0.7, 0.7, 0.7]);
                
                p.NodeLabel = {};
                
                set(gca, 'XTick', [], 'YTick', []);
                box off;
                axis equal;
                
                save_community_figure(gcf, 'network_graph');
                
            catch ME_graph
                fprintf('   ⚠️ 网络图可视化失败: %s\n', ME_graph.message);
            end
        else
            fprintf('   (节点数 > 500，跳过网络图可视化)\n');
        end
        
        fprintf('✅ 降维可视化完成！\n\n');
        
    catch ME_vis
        fprintf('⚠️ 降维可视化出错: %s\n\n', ME_vis.message);
    end
    
    fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
    fprintf('步骤 7: 保存分析结果...\n\n');
    
    stats_file = fullfile(data_dir, sprintf('%s_community_stats.txt', save_prefix));
    fid = fopen(stats_file, 'w');
    fprintf(fid, 'CommunityID\tSize\tInternalDensity\tConductance\tCut\n');
    for i = 1:size(community_stats, 1)
        fprintf(fid, '%d\t%d\t%.6f\t%.6f\t%.6f\n', ...
                community_stats(i, 1), community_stats(i, 2), ...
                community_stats(i, 3), community_stats(i, 4), community_stats(i, 5));
    end
    fclose(fid);
    
    labels_file = fullfile(data_dir, sprintf('%s_node_communities.txt', save_prefix));
    fid = fopen(labels_file, 'w');
    fprintf(fid, 'NodeID\tCommunityID\n');
    for i = 1:num_nodes
        fprintf(fid, '%d\t%d\n', node_keys{i}, final_labels(i));
    end
    fclose(fid);
    
    summary_file = fullfile(data_dir, sprintf('%s_community_summary.txt', save_prefix));
    fid = fopen(summary_file, 'w');
    fprintf(fid, '=== Community Structure Analysis Summary ===\n\n');
    fprintf(fid, 'Dataset: %s\n', hypergraph.datatype);
    fprintf(fid, 'Nodes: %d\n', num_nodes);
    fprintf(fid, 'Hyperedges: %d\n\n', num_edges);
    
    fprintf(fid, '--- Algorithm Comparison ---\n');
    fprintf(fid, 'Spectral Clustering: %d communities, modularity=%.4f\n', best_k, best_modularity);
    fprintf(fid, 'Label Propagation: %d communities, modularity=%.4f\n', lp_num_communities, lp_modularity);
    fprintf(fid, 'Greedy Modularity: %d communities, modularity=%.4f\n\n', greedy_num_communities, greedy_modularity);
    
    fprintf(fid, '--- Best Result (%s) ---\n', best_result.name);
    fprintf(fid, 'Number of communities: %d\n', num_communities);
    fprintf(fid, 'Modularity: %.4f\n', best_result.modularity);
    fprintf(fid, 'Average community size: %.2f\n', mean(community_sizes));
    fprintf(fid, 'Average internal density: %.4f\n', mean(densities));
    fprintf(fid, 'Average conductance: %.4f\n', mean(conductances));
    fclose(fid);
    
    fprintf('✅ 社团统计数据: %s\n', stats_file);
    fprintf('✅ 节点社团分配: %s\n', labels_file);
    fprintf('✅ 分析摘要: %s\n', summary_file);
    
    fprintf('\n');
    fprintf('╔══════════════════════════════════════════════════════════╗\n');
    fprintf('║     社团结构分析完成！                                    ║\n');
    fprintf('╚══════════════════════════════════════════════════════════╝\n\n');
end


function modularity = compute_hypergraph_modularity(adj_matrix, labels)
    m = sum(sum(adj_matrix)) / 2;
    if m == 0
        modularity = 0;
        return;
    end
    
    degree = full(sum(adj_matrix, 2));
    n = length(labels);
    
    Q = 0;
    for i = 1:n
        for j = 1:n
            if labels(i) == labels(j)
                Q = Q + adj_matrix(i, j) - degree(i) * degree(j) / (2 * m);
            end
        end
    end
    modularity = Q / (2 * m);
end

function conductance = compute_conductance(adj_matrix, community_nodes)
    n = size(adj_matrix, 1);
    all_nodes = 1:n;
    outside_nodes = setdiff(all_nodes, community_nodes);
    
    if isempty(outside_nodes) || isempty(community_nodes)
        conductance = 0;
        return;
    end
    
    cut = sum(sum(adj_matrix(community_nodes, outside_nodes)));
    
    vol_S = sum(sum(adj_matrix(community_nodes, :)));
    vol_complement = sum(sum(adj_matrix(outside_nodes, :)));
    
    denominator = min(vol_S, vol_complement);
    if denominator == 0
        conductance = 0;
    else
        conductance = cut / denominator;
    end
end

function cut_value = compute_hypergraph_cut(adj_matrix, community_nodes)
    n = size(adj_matrix, 1);
    outside_nodes = setdiff(1:n, community_nodes);
    
    if isempty(outside_nodes)
        cut_value = 0;
        return;
    end
    
    cut_value = sum(sum(adj_matrix(community_nodes, outside_nodes)));
end

function labels = label_propagation_hypergraph(adj_matrix, max_iter)
    n = size(adj_matrix, 1);
    labels = (1:n)';
    
    for iter = 1:max_iter
        changed = false;
        order = randperm(n);
        
        for idx = 1:n
            i = order(idx);
            neighbors = find(adj_matrix(i, :) > 0);
            
            if isempty(neighbors)
                continue;
            end
            
            neighbor_labels = labels(neighbors);
            neighbor_weights = full(adj_matrix(i, neighbors));
            
            unique_labels = unique(neighbor_labels);
            label_scores = zeros(length(unique_labels), 1);
            
            for k = 1:length(unique_labels)
                label_scores(k) = sum(neighbor_weights(neighbor_labels == unique_labels(k)));
            end
            
            [~, best_idx] = max(label_scores);
            new_label = unique_labels(best_idx);
            
            if new_label ~= labels(i)
                labels(i) = new_label;
                changed = true;
            end
        end
        
        if ~changed
            break;
        end
    end
    
    [~, ~, labels] = unique(labels);
end

function [labels, modularity] = greedy_modularity_optimization(adj_matrix)
    n = size(adj_matrix, 1);
    labels = (1:n)';
    
    m = sum(sum(adj_matrix)) / 2;
    if m == 0
        modularity = 0;
        return;
    end
    
    degree = full(sum(adj_matrix, 2));
    
    improved = true;
    max_passes = 10;
    pass = 0;
    
    while improved && pass < max_passes
        improved = false;
        pass = pass + 1;
        order = randperm(n);
        
        for idx = 1:n
            i = order(idx);
            current_comm = labels(i);
            
            neighbors = find(adj_matrix(i, :) > 0);
            if isempty(neighbors)
                continue;
            end
            
            neighbor_comms = unique(labels(neighbors));
            
            best_delta = 0;
            best_comm = current_comm;
            
            for c = neighbor_comms'
                if c == current_comm
                    continue;
                end
                
                delta = compute_delta_modularity(adj_matrix, labels, i, c, degree, m);
                
                if delta > best_delta
                    best_delta = delta;
                    best_comm = c;
                end
            end
            
            if best_comm ~= current_comm
                labels(i) = best_comm;
                improved = true;
            end
        end
    end
    
    [~, ~, labels] = unique(labels);
    modularity = compute_hypergraph_modularity(adj_matrix, labels);
end

function delta = compute_delta_modularity(adj_matrix, labels, node, new_comm, degree, m)
    old_comm = labels(node);
    
    old_comm_nodes = find(labels == old_comm & (1:length(labels))' ~= node);
    k_in_old = sum(adj_matrix(node, old_comm_nodes));
    sum_tot_old = sum(degree(old_comm_nodes));
    
    new_comm_nodes = find(labels == new_comm);
    k_in_new = sum(adj_matrix(node, new_comm_nodes));
    sum_tot_new = sum(degree(new_comm_nodes));
    
    ki = degree(node);
    
    delta = (k_in_new - k_in_old) / m - ki * (sum_tot_new - sum_tot_old) / (2 * m^2);
end

function colors = generate_community_colors(num_communities)
    
    base_colors = [
        0.8941, 0.1020, 0.1098;
        0.2157, 0.4941, 0.7216;
        0.3020, 0.6863, 0.2902;
        0.5961, 0.3059, 0.6392;
        1.0000, 0.4980, 0.0000;
        0.6510, 0.3373, 0.1569;
        0.9686, 0.5059, 0.7490;
        0.6000, 0.6000, 0.6000;
        1.0000, 0.8510, 0.1843;
        0.0000, 0.8039, 0.8157;
        0.4157, 0.2392, 0.6039;
        0.6941, 0.3490, 0.1569;
        0.0000, 0.5020, 0.5020;
        0.8510, 0.3255, 0.3098;
        0.4667, 0.6745, 0.1882;
        0.0000, 0.4471, 0.6980;
        0.8549, 0.6471, 0.1255;
        0.5804, 0.4039, 0.7412;
        0.5490, 0.3373, 0.2941;
        0.1373, 0.5451, 0.2706;
        0.8235, 0.4118, 0.1176;
        0.2824, 0.2392, 0.5451;
        0.9569, 0.6431, 0.3765;
        0.4000, 0.7608, 0.6471;
        0.6824, 0.7804, 0.9098;
        0.9882, 0.5529, 0.3843;
        0.5529, 0.8275, 0.7804;
        0.7451, 0.7294, 0.8549;
        0.9843, 0.5020, 0.4471;
        0.5020, 0.6941, 0.8275;
    ];
    
    num_base = size(base_colors, 1);
    
    if num_communities <= num_base
        colors = base_colors(1:num_communities, :);
    else
        colors = zeros(num_communities, 3);
        
        colors(1:num_base, :) = base_colors;
        
        extra_needed = num_communities - num_base;
        hues = linspace(0, 1, extra_needed + 1);
        hues = hues(1:end-1);
        
        for i = 1:extra_needed
            h = hues(i);
            s = 0.6 + 0.3 * mod(i, 2);
            v = 0.7 + 0.2 * mod(i + 1, 2);
            colors(num_base + i, :) = hsv2rgb([h, s, v]);
        end
    end
    
    if num_communities > 10
        shuffle_idx = [1:min(10, num_communities), randperm(num_communities - 10) + 10];
        colors = colors(shuffle_idx, :);
    end
end
