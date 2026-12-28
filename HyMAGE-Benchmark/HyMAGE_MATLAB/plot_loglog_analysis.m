function plot_loglog_analysis(x, y, x_label, y_label)

    figure('Position', [100, 100, 800, 600]);
    
    loglog(x, y, 'o', 'MarkerSize', 12, 'MarkerFaceColor', [0, 0, 0.5], ...
           'MarkerEdgeColor', [0, 0, 0.5], 'LineWidth', 1.5);
    
    xlabel(x_label, 'FontSize', 50, 'FontWeight', 'bold', 'Interpreter', 'none');
    ylabel(y_label, 'FontSize', 50, 'FontWeight', 'bold', 'Interpreter', 'none');
    
    grid off;
    
    box off;
    
    set(gca, 'FontSize', 50, 'FontWeight', 'bold');
    set(gca, 'LineWidth', 2);
    
    set(gca, 'XMinorTick', 'off', 'YMinorTick', 'off');
    
    if length(x) > 0 && length(y) > 0
        x_range = [min(x), max(x)];
        y_range = [min(y), max(y)];
        
        x_log_min = floor(log10(x_range(1)));
        x_log_max = ceil(log10(x_range(2)));
        y_log_min = floor(log10(y_range(1)));
        y_log_max = ceil(log10(y_range(2)));
        
        x_ticks = 10.^(x_log_min:x_log_max);
        y_ticks = 10.^(y_log_min:y_log_max);
        
        x_ticks = x_ticks(x_ticks >= x_range(1) & x_ticks <= x_range(2));
        y_ticks = y_ticks(y_ticks >= y_range(1) & y_ticks <= y_range(2));
        
        if ~isempty(x_ticks)
            set(gca, 'XTick', x_ticks);
        end
        if ~isempty(y_ticks)
            set(gca, 'YTick', y_ticks);
        end
    end
    
    set(gca, 'XColor', 'black', 'YColor', 'black');
    set(gca, 'TickLength', [0.02, 0.02]);
    
    if length(x) > 0 && length(y) > 0
        xlim([min(x)*0.9, max(x)*1.1]);
        ylim([min(y)*0.9, max(y)*1.1]);
    end
    
    fprintf('图表已生成并显示在MATLAB中 (X: %s, Y: %s)\n', x_label, y_label);
    fprintf('图表风格：论文级别风格，无上右框线，稀疏刻度，超大字体\n');
    fprintf('您可以通过文件菜单选择保存位置和格式\n');
end 