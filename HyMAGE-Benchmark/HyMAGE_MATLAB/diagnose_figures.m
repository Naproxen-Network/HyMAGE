
clear; clc;

fprintf('=== 图表生成诊断 ===\n');
fprintf('检查8种评估模式的图表生成情况\n\n');

close all;

initial_fig_count = length(findall(0,'type','figure'));
fprintf('初始图表数量: %d\n', initial_fig_count);

fprintf('\n🔍 运行完整分析...\n');
fprintf('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');

run_all_analysis('../Hypergraph-Datasets/email-Eu-unique-hyperedges.txt', 'Email_Eu_Diagnostic');

pause(2);

final_fig_count = length(findall(0,'type','figure'));
generated_figures = final_fig_count - initial_fig_count;

fprintf('\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n');
fprintf('📊 图表生成统计:\n');
fprintf('初始图表数量: %d\n', initial_fig_count);
fprintf('最终图表数量: %d\n', final_fig_count);
fprintf('生成的图表数量: %d\n', generated_figures);

expected_figures = 8;
fprintf('预期图表数量: %d\n', expected_figures);

if generated_figures == expected_figures
    fprintf('✅ 图表数量正确！\n');
else
    fprintf('❌ 图表数量不匹配！\n');
    fprintf('缺少 %d 个图表\n', expected_figures - generated_figures);
end

fprintf('\n📋 当前图表窗口列表:\n');
fig_handles = findall(0,'type','figure');
for i = 1:length(fig_handles)
    fig_num = fig_handles(i).Number;
    fig_name = fig_handles(i).Name;
    if isempty(fig_name)
        fig_name = sprintf('Figure %d', fig_num);
    end
    fprintf('  %d. %s\n', i, fig_name);
end

fprintf('\n🔍 各模式图表生成分析:\n');
modes = {
    '1. 重尾度分布', 'analyze_degrees.m', 'plot_loglog_analysis';
    '2. 重尾超边大小分布', 'analyze_hyperedge_sizes.m', 'plot_loglog_analysis';
    '3. 重尾交边分布', 'analyze_intersection_sizes.m', 'plot_loglog_analysis';
    '4. 偏奇异值分布', 'analyze_singular_values.m', 'plot_loglog_analysis';
    '5. 减少重叠', 'analyze_intersecting_pairs.m', 'plot_loglog_analysis';
    '6. 重尾群度分布', 'analyze_group_degrees.m', 'plot_loglog_analysis';
    '7. 超图演化的局部性', 'analyze_temporal_locality.m', 'figure + plot';
    '8. 幂律保持', 'analyze_power_law_persistence.m', 'plot_loglog_analysis'
};

for i = 1:size(modes, 1)
    fprintf('  %s: %s\n', modes{i,1}, modes{i,3});
end

fprintf('\n💡 诊断建议:\n');
if generated_figures < expected_figures
    fprintf('❌ 可能的问题:\n');
    fprintf('  1. 某些分析函数出现错误，未能生成图表\n');
    fprintf('  2. 数据不满足绘图条件（如空数据、无有效值等）\n');
    fprintf('  3. 分析函数中的try-catch捕获了错误但继续执行\n');
    fprintf('\n🔧 解决方案:\n');
    fprintf('  1. 检查命令行输出中的错误信息\n');
    fprintf('  2. 单独运行每个分析函数进行测试\n');
    fprintf('  3. 检查数据文件是否完整\n');
end

fprintf('\n=== 诊断完成 ===\n'); 