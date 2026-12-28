
clear; clc; close all;

fprintf('=== MATLAB 超图分析工具使用示例 ===\n\n');

data_file_path = '../Hypergraph-Datasets/email-Eu-unique-hyperedges.txt';

fprintf('将使用示例数据集: %s\n\n', data_file_path);

fprintf('--- 示例 1: 手动模式 ---\n');
fprintf('运行: run_all_analysis(data_file_path, ''Email'', ''manual'');\n');
fprintf('预期行为: 将会弹出8个图表窗口，需要您手动保存。\n');
fprintf('按 Enter 键继续...\n');
pause;

fprintf('\n--- 示例 2: 自动保存为 PDF ---\n');
fprintf('运行: run_all_analysis(data_file_path, ''Email'', ''Email_Analysis_PDF'', ''pdf'');\n');
fprintf('预期行为: 不会弹出图表，将自动在 `plots` 文件夹中保存8个PDF文件，\n');
fprintf('           文件名格式为 Email_Analysis_PDF-1.pdf, Email_Analysis_PDF-2.pdf, ...\n');
fprintf('按 Enter 键继续...\n');
pause;

fprintf('\n--- 示例 3: 自动保存为 PNG ---\n');
fprintf('运行: run_all_analysis(data_file_path, ''Email'', ''Email_Analysis_PNG'', ''png'');\n');
fprintf('预期行为: 不会弹出图表，将自动在 `plots` 文件夹中保存8个PNG文件。\n');
fprintf('按 Enter 键继续...\n');
pause;

fprintf('\n所有示例演示完毕。\n'); 