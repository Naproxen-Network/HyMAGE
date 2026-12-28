function hypergraph = load_hypergraph_data(data_file, datatype, input_format)
    if nargin < 2 || isempty(datatype)
        [~, datatype] = fileparts(data_file);
    end
    if nargin < 3 || isempty(input_format)
        input_format = 'nodes';
    end
    if islogical(input_format) && isscalar(input_format)
        has_edge_id = input_format;
    elseif strcmpi(input_format, 'nodes')
        has_edge_id = false;
    elseif strcmpi(input_format, 'edge_id')
        has_edge_id = true;
    else
        error('HyMAGE:Format', 'Input format must be ''nodes'' or ''edge_id''.');
    end

    fid = fopen(data_file, 'rt', 'n', 'UTF-8');
    if fid < 0
        error('HyMAGE:File', 'Cannot open %s.', data_file);
    end
    file_guard = onCleanup(@() fclose(fid));
    capacity = 4096;
    edge_ids = zeros(1, capacity);
    members = cell(1, capacity);
    num_edges = 0;
    line_number = 0;
    while true
        line = fgetl(fid);
        if ~ischar(line)
            break;
        end
        line_number = line_number + 1;
        if line_number == 1 && ~isempty(line)
            if double(line(1)) == 65279
                line = line(2:end);
            elseif numel(line) >= 3 && isequal(double(line(1:3)), [239 187 191])
                line = line(4:end);
            end
        end
        line = strtrim(line);
        if isempty(line) || line(1) == '#' || line(1) == '%'
            continue;
        end
        if isempty(regexp(line, '^[+-]?[0-9]+(?:(?:\s*,\s*|\s+)[+-]?[0-9]+)*$', 'once'))
            error('HyMAGE:InvalidRow', 'Invalid integer list in %s, line %d.', data_file, line_number);
        end
        ids = sscanf(strrep(line, ',', ' '), '%f').';
        if any(~isfinite(ids)) || any(abs(ids) >= flintmax)
            error('HyMAGE:InvalidID', 'ID outside the supported integer range on line %d.', line_number);
        end
        if has_edge_id
            if numel(ids) < 2
                error('HyMAGE:EmptyEdge', 'Missing nodes after the edge ID on line %d.', line_number);
            end
            edge_id = ids(1);
            ids = ids(2:end);
        else
            edge_id = num_edges + 1;
        end
        num_edges = num_edges + 1;
        if num_edges > capacity
            capacity = capacity * 2;
            edge_ids(capacity) = 0;
            members{capacity} = [];
        end
        edge_ids(num_edges) = edge_id;
        members{num_edges} = reshape(unique(ids, 'stable'), 1, []);
    end
    if ~feof(fid)
        error('HyMAGE:ReadError', 'Failed to read %s.', data_file);
    end
    clear file_guard
    if num_edges == 0
        error('HyMAGE:EmptyInput', 'No hyperedges in %s.', data_file);
    end

    members = members(1:num_edges);
    sizes = cellfun(@numel, members);
    all_nodes = [members{:}];
    [nodes, ~, rows] = unique(all_nodes(:));
    num_nodes = numel(nodes);
    cols = repelem(1:num_edges, sizes);
    H = spones(sparse(rows(:), cols(:), ones(numel(rows), 1), num_nodes, num_edges));
    degrees = full(sum(H, 2));
    if nnz(H) ~= sum(sizes) || ~isequal(full(sum(H, 1)), sizes)
        error('HyMAGE:Incidence', 'Inconsistent incidence matrix.');
    end

    [edge_indices, ~] = find(H.');
    by_node = mat2cell(edge_indices(:).', 1, degrees(:).');
    node2edge = containers.Map(nodes(:).', by_node, 'UniformValues', false);
    node2idx = containers.Map(nodes(:).', 0:num_nodes-1);
    edges = cell(1, num_edges);
    for i = 1:num_edges
        edges{i} = {edge_ids(i), members{i}};
    end

    hypergraph = struct();
    hypergraph.edges = edges;
    hypergraph.nodes = nodes;
    hypergraph.node2edge = node2edge;
    hypergraph.node2idx = node2idx;
    hypergraph.incidence_matrix = H;
    hypergraph.datatype = char(datatype);
    fprintf('Loaded %d hyperedges and %d nodes.\n', num_edges, num_nodes);
end
