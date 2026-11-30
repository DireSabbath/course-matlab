%% 课堂练习（2026-11-18）
clc; clear; close all;

outdir = 'out';
if ~exist(outdir, 'dir'); mkdir(outdir); end
set(groot, 'defaultAxesFontName', 'Microsoft YaHei');
diary(fullfile(outdir, 'console_class.txt')); diary on;

%% ========== 练习1：整数矩阵的点乘与叉乘 ==========
A = uint8([27, 23, 100; 255, 250, 128; 223, 128, 234]);
B = int8([27, 23, 100; 99, 108, 118; 112, 102, 34]);

% 整数类型不能直接做 .* 与 cross，需先转换为 double
Ad = double(A);
Bd = double(B);

D = dot(Ad, Bd);        % 按列做点乘，结果 1×3
C = cross(Ad, Bd);      % 按列做叉乘，结果 3×3

fprintf('========== 练习1：矩阵点乘与叉乘 ==========\n');
fprintf('A = \n'); disp(A);
fprintf('B = \n'); disp(B);
fprintf('点乘 dot(A,B) = \n'); disp(D);
fprintf('叉乘 cross(A,B) = \n'); disp(C);

%% ========== 练习2：矩阵均值与标准差 ==========
A2 = 10*randn(240, 320) + ones(240, 320);
mA  = mean(A2(:));      % 全部 76800 个元素的均值
sA  = std(A2(:));       % 样本标准差（除以 n-1）
fprintf('========== 练习2：矩阵A的均值与标准差 ==========\n');
fprintf('均值 mean(A(:)) = %.6f\n', mA);
fprintf('标准差 std(A(:)) = %.6f\n', sA);

%% ========== 练习3：阈值置零后重新统计 ==========
thr = mA + 1*sA;
A2(A2 <= thr) = 0;
mA2 = mean(A2(:));
sA2 = std(A2(:));
fprintf('========== 练习3：<=均值+标准差 置零后重新统计 ==========\n');
fprintf('阈值 = %.6f\n', thr);
fprintf('被置零元素个数 = %d（占比 %.2f%%）\n', sum(A2(:) == 0), ...
        sum(A2(:) == 0)/numel(A2)*100);
fprintf('新均值 = %.6f\n', mA2);
fprintf('新标准差 = %.6f\n', sA2);

%% ========== 练习4：欧氏距离排序 ==========
A4 = 5*randn(5, 6) + 6*rand(5, 6);
b4 = 10*randn(1, 6);

d2 = sum((A4 - b4).^2, 2);      % 提示：(c-d)*(c-d)'
d  = sqrt(d2);
[ds, order] = sort(d, 'ascend');  % 升序排序，order 为按距离升序的行号

fprintf('========== 练习4：与向量b的欧氏距离及行号排序 ==========\n');
fprintf('行号  欧氏距离(平方)  欧氏距离\n');
for k = 1:numel(order)
    fprintf('%3d %14.6f %12.6f\n', order(k), d2(order(k)), ds(k));
end
fprintf('按欧氏距离升序的行号序列 : %s\n', mat2str(order'));
diary off;
