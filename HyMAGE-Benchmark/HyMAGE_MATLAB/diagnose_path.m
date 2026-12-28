
clc;
fprintf('=== 文件路径诊断工具 ===\n\n');

current_dir = pwd;
fprintf('1. 当前MATLAB工作目录:\n   %s\n\n', current_dir);

possible_paths = {
    'Hypergraph-Datasets/LLM_Hyperedges-CS.txt',
    '../Hypergraph-Datasets/LLM_Hyperedges-CS.txt',
    '../../Hypergraph-Datasets/LLM_Hyperedges-CS.txt',
    './Hypergraph-Datasets/LLM_Hyperedges-CS.txt'
};

fprintf('2. 检查可能的文件路径:\n');
for i = 1:length(possible_paths)
    path = possible_paths{i};
    if exist(path, 'file')
        fprintf('   ✅ 找到: %s\n', path);
        
        try
            fid = fopen(path, 'rt');
            if fid ~= -1
                first_line = fgetl(fid);
                fclose(fid);
                fprintf('      首行内容: %s\n', first_line);
            end
        catch
            fprintf('      文件存在但无法读取\n');
        end
    else
        fprintf('   ❌ 未找到: %s\n', path);
    end
end

fprintf('\n3. 当前目录内容:\n');
dir_contents = dir('.');
for i = 1:length(dir_contents)
    if dir_contents(i).isdir && ~strcmp(dir_contents(i).name, '.') && ~strcmp(dir_contents(i).name, '..')
        fprintf('   📁 %s/\n', dir_contents(i).name);
    end
end

fprintf('\n4. 检查数据集文件夹:\n');
if exist('Hypergraph-Datasets', 'dir')
    fprintf('   ✅ 找到 Hypergraph-Datasets/ 文件夹\n');
    
    txt_files = dir('Hypergraph-Datasets/*.txt');
    fprintf('   包含 %d 个 .txt 文件:\n', length(txt_files));
    for i = 1:min(5, length(txt_files))
        fprintf('      - %s\n', txt_files(i).name);
    end
    if length(txt_files) > 5
        fprintf('      ... 还有 %d 个文件\n', length(txt_files) - 5);
    end
else
    fprintf('   ❌ 未找到 Hypergraph-Datasets/ 文件夹\n');
end

fprintf('\n=== 推荐解决方案 ===\n');
if exist('Hypergraph-Datasets/LLM_Hyperedges-CS.txt', 'file')
    fprintf('✅ 使用路径: ''Hypergraph-Datasets/LLM_Hyperedges-CS.txt''\n');
    fprintf('   命令: run_all_analysis(''Hypergraph-Datasets/LLM_Hyperedges-CS.txt'',''LLMCS'',''csLLM'',''pdf'');\n');
elseif exist('../Hypergraph-Datasets/LLM_Hyperedges-CS.txt', 'file')
    fprintf('✅ 使用路径: ''../Hypergraph-Datasets/LLM_Hyperedges-CS.txt''\n');
    fprintf('   命令: run_all_analysis(''../Hypergraph-Datasets/LLM_Hyperedges-CS.txt'',''LLMCS'',''csLLM'',''pdf'');\n');
else
    fprintf('❌ 请手动导航到正确的目录，或使用绝对路径\n');
    fprintf('   建议: cd 到项目根目录 (包含 Hypergraph-Datasets 文件夹的目录)\n');
end

fprintf('\n诊断完成！\n'); 