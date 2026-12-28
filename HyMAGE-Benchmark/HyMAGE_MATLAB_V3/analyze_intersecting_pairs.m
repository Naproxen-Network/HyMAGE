function [result_data, ip_error, r] = analyze_intersecting_pairs(hypergraph, cumulative, reference)
    if nargin < 3
        reference = [];
    end
    if nargin < 2
        cumulative = [];
    elseif nargin == 2 && isstruct(cumulative)
        reference = cumulative;
        cumulative = [];
    end
    result_data = density_curve(hypergraph, cumulative);
    ip_error = NaN;
    r = NaN;
    compare = ~isempty(reference);
    if compare
        if isstruct(reference)
            reference = density_curve(reference, []);
        end
        r = compute_pearson_for_trend(result_data, reference);
        ip_error = 1 - r;
        if isfinite(r)
            fprintf('IP density correlation r = %.12g, 1 - r = %.12g\n', r, ip_error);
        else
            fprintf('IP correlation is undefined for constant or insufficient paired values.\n');
        end
    end

    if ~exist('results', 'dir')
        mkdir('results');
    end
    filename = fullfile('results', [hypergraph.datatype '_intersecting_pairs.txt']);
    fid = fopen(filename, 'w');
    if fid < 0
        error('HyMAGE:Output', 'Cannot write %s.', filename);
    end
    guard = onCleanup(@() fclose(fid));
    if ~isempty(result_data)
        fprintf(fid, '%.0f\t%.17g\n', result_data.');
    end
    clear guard

    if isempty(result_data)
        return;
    end
    figure('Position', [100, 100, 800, 600]);
    draw_curve(result_data, [0, 0, 0.5]);
    if compare && ~isempty(reference)
        hold on;
        draw_curve(reference, [0.7, 0.25, 0.1]);
        hold off;
        legend({'Data', 'Reference'}, 'Location', 'northeast');
    end
    xlabel('Time step', 'FontSize', 38, 'FontWeight', 'bold');
    ylabel('Interaction density', 'FontSize', 38, 'FontWeight', 'bold');
    set(gca, 'FontSize', 32, 'FontWeight', 'bold', 'LineWidth', 2, 'TickLength', [0.02, 0.02]);
    lim = ylim;
    ylim([max(0, lim(1)), min(1, lim(2))]);
    grid off;
    box off;
end

function curve = density_curve(graph_data, cumulative)
    m = size(graph_data.incidence_matrix, 2);
    if isempty(cumulative)
        [~, cumulative] = analyze_intersection_sizes(graph_data, false);
    end
    cumulative = cumulative(:);
    additions = diff([0; cumulative]);
    if numel(cumulative) ~= m || any(~isfinite(cumulative)) || any(cumulative ~= fix(cumulative)) || ...
            any(additions < 0) || any(additions > (0:m-1).')
        error('HyMAGE:Pairs', 'Invalid cumulative pair counts.');
    end
    t = (2:m).';
    pairs = t .* (t - 1) / 2;
    curve = [t, reshape(cumulative(2:end), [], 1) ./ pairs];
end

function r = compute_pearson_for_trend(data, reference)
    if ~isnumeric(reference) || ~isreal(reference) || size(reference, 2) ~= 2 || ...
            any(~isfinite(reference(:))) || any(reference(:, 2) < 0 | reference(:, 2) > 1) || ...
            any(reference(:, 1) < 2 | reference(:, 1) ~= fix(reference(:, 1))) || any(diff(reference(:, 1)) <= 0)
        error('HyMAGE:Reference', 'Expected increasing time steps and interaction densities in [0, 1].');
    end
    [~, a, b] = intersect(data(:, 1), reference(:, 1));
    x = data(a, 2);
    y = reference(b, 2);
    if numel(x) < 2 || all(x == x(1)) || all(y == y(1))
        r = NaN;
        return;
    end
    x = x - mean(x);
    y = y - mean(y);
    r = max(-1, min(1, (x.' * y) / (norm(x) * norm(y))));
end

function draw_curve(curve, color)
    if size(curve, 1) == 1
        plot(curve(:, 1), curve(:, 2), 'o', 'MarkerSize', 10, 'Color', color, 'MarkerFaceColor', color);
    else
        plot(curve(:, 1), curve(:, 2), '-', 'Color', color, 'LineWidth', 2);
    end
end
