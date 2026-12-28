function s = analyze_singular_values(hypergraph)
    H = spones(hypergraph.incidence_matrix);
    r = min(size(H));
    k = min(100, r);
    if r == 1
        s = sqrt(nnz(H));
    elseif r <= 100 && numel(H) <= 5000000
        s = svd(full(H));
    elseif r <= 100
        if size(H, 1) <= size(H, 2)
            gram = H * H.';
        else
            gram = H.' * H;
        end
        s = sqrt(max(0, eig(full(gram))));
    else
        try
            [~, S, ~, flag] = svds(H, k);
            if flag ~= 0
                error('HyMAGE:Convergence', 'The singular value calculation did not converge.');
            end
            s = diag(S);
        catch err
            if numel(H) > 5000000
                rethrow(err);
            end
            s = svd(full(H));
        end
    end
    s = sort(s(:), 'descend');
    s = s(1:k);
    energy = sum(s.^2);
    expected = nnz(H);
    tol = 1e-8 * max(1, expected);
    if any(~isfinite(s)) || energy > expected + tol || (k == r && abs(energy - expected) > tol)
        error('HyMAGE:Spectrum', 'Inconsistent singular values.');
    end
    if ~exist('results', 'dir')
        mkdir('results');
    end
    path = fullfile('results', [hypergraph.datatype '_singular_values.txt']);
    fid = fopen(path, 'w');
    if fid < 0
        error('HyMAGE:Output', 'Cannot write %s.', path);
    end
    guard = onCleanup(@() fclose(fid));
    ranks = (1:k).';
    fprintf(fid, '%d %.17g\n', [ranks, s].');
    clear guard
    pos = s > 0;
    if nnz(pos) >= 2
        plot_loglog_analysis(ranks(pos), s(pos), 'Rank', 'Singular value');
    end
end
