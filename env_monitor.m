%% 综合课后作业：环境监测系统的数据分析与可视化
clc; clear; close all;

outdir = 'out';
if ~exist(outdir, 'dir'); mkdir(outdir); end
set(groot, 'defaultAxesFontName', 'Microsoft YaHei');
set(groot, 'defaultTextFontName', 'Microsoft YaHei');
diary(fullfile(outdir, 'console.txt')); diary on;

%% ---------- 数据准备 ----------
rng(2026);
day = 1:30;
Ttrue     = 25 + 5*sin(2*pi*(day-5)/30) + 1.5*randn(1,30);
Tmeasured = Ttrue + 0.4 + 0.8*randn(1,30);
E     = 10 + 1.2*Ttrue + 2*randn(1,30);
error = Tmeasured - Ttrue;

%% ---------- 任务一：温度统计与高温判断 ----------
Tmean = mean(Ttrue);
Tmax  = max(Ttrue);
Tmin  = min(Ttrue);
[~, idxMax] = max(Ttrue);
hot  = Ttrue > 28;
nhot = sum(hot);

if nhot <= 5
    level = '高温较少';
elseif nhot <= 12
    level = '高温适中';
else
    level = '高温较多';
end

fprintf('========== 任务一：环境温度数据统计与判断 ==========\n');
fprintf('参考气温平均值 : %.2f ℃\n', Tmean);
fprintf('参考气温最高值 : %.2f ℃（第 %d 天）\n', Tmax, idxMax);
fprintf('参考气温最低值 : %.2f ℃（第 %d 天）\n', Tmin, day(Ttrue == Tmin));
fprintf('高温日(>28℃)数量 : %d 天\n', nhot);
fprintf('高温日期序号   : %s\n', mat2str(day(hot)));
fprintf('本月高温情况判断 : %s\n\n', level);

%% ---------- 任务二：温度变化趋势可视化 ----------
fig1 = figure('Color','w','Position',[100 100 820 430]);
plot(day, Ttrue, '-o', 'LineWidth', 1.6, 'MarkerSize', 5, ...
     'Color', [0.00 0.45 0.74], 'MarkerFaceColor', [0.00 0.45 0.74]);
hold on;
plot(day, Tmeasured, '-s', 'LineWidth', 1.4, 'MarkerSize', 5, ...
     'Color', [0.85 0.33 0.10], 'MarkerFaceColor', [0.85 0.33 0.10]);
yline(28, '--k', '高温阈值 28℃', 'LineWidth', 1.4, ...
      'LabelHorizontalAlignment', 'left', 'FontSize', 11);
hold off; grid on; box on;
xlim([1 30]);
xlabel('日期序号 day / 天');
ylabel('气温 / ℃');
title('连续30天环境温度变化趋势');
legend({'参考气温 T_{true}', '传感器测量气温 T_{measured}'}, ...
       'Location', 'northwest');
exportgraphics(fig1, fullfile(outdir, 'fig1_temperature.png'), 'Resolution', 200);

%% ---------- 任务三：传感器测量误差分析 ----------
errMean = mean(error);
errStd  = std(error);
MAE     = mean(abs(error));
RMSE    = sqrt(mean(error.^2));

fprintf('========== 任务三：传感器测量误差分析 ==========\n');
fprintf('误差平均值 mean(e) : %.4f ℃\n', errMean);
fprintf('误差样本标准差 std(e) : %.4f ℃\n', errStd);
fprintf('平均绝对误差 MAE   : %.4f ℃\n', MAE);
fprintf('均方根误差 RMSE    : %.4f ℃\n\n', RMSE);

fig2 = figure('Color','w','Position',[100 100 820 430]);
histogram(error, 'BinWidth', 0.5, 'FaceColor', [0.30 0.60 0.85], ...
          'EdgeColor', 'w');
hold on;
xline(0, 'r--', '零误差', 'LineWidth', 1.6, ...
      'LabelHorizontalAlignment', 'left', 'FontSize', 11);
xline(errMean, ':k', sprintf('均值 %.3f', errMean), 'LineWidth', 1.4, ...
      'LabelHorizontalAlignment', 'right', 'FontSize', 11);
hold off; grid on; box on;
xlabel('测量误差 e / ℃');
ylabel('频数');
title(sprintf('传感器测量误差分布（MAE = %.3f ℃, RMSE = %.3f ℃）', MAE, RMSE));
exportgraphics(fig2, fullfile(outdir, 'fig2_error_hist.png'), 'Resolution', 200);

%% ---------- 任务四：温度与设备耗电量关系 ----------
p  = polyfit(Ttrue, E, 1);          % E = a*T + b，p = [a b]
xx = linspace(min(Ttrue), max(Ttrue), 100);
Efit = polyval(p, xx);
R  = corrcoef(Ttrue, E);
r  = R(1,2);
E30 = polyval(p, 30);

SSres = sum((E - polyval(p, Ttrue)).^2);
SStot = sum((E - mean(E)).^2);
R2    = 1 - SSres/SStot;

fprintf('========== 任务四：温度与耗电量关系分析 ==========\n');
fprintf('拟合直线 : E = %.4f*T %+.4f  (kWh)\n', p(1), p(2));
fprintf('相关系数 r : %.4f\n', r);
fprintf('决定系数 R^2 : %.4f\n', R2);
fprintf('气温 30℃ 时预测日耗电量 : %.2f kWh\n\n', E30);

fig3 = figure('Color','w','Position',[100 100 820 430]);
scatter(Ttrue, E, 55, 'filled', 'MarkerFaceColor', [0.20 0.45 0.70], ...
        'MarkerEdgeColor', 'k');
hold on;
plot(xx, Efit, '-r', 'LineWidth', 2);
plot(30, E30, 'p', 'MarkerSize', 16, 'MarkerFaceColor', [0.95 0.75 0.10], ...
     'MarkerEdgeColor', 'k');
hold off; grid on; box on;
xlabel('参考气温 T / ℃');
ylabel('日耗电量 E / kWh');
title(sprintf('气温与设备耗电量关系（E = %.3fT %+.3f, r = %.3f）', p(1), p(2), r));
legend({'观测点', '一次拟合直线', sprintf('30℃ 预测 %.2f kWh', E30)}, ...
       'Location', 'northwest');
exportgraphics(fig3, fullfile(outdir, 'fig3_fit.png'), 'Resolution', 200);

fprintf('全部图形已保存至 %s 目录。\n', outdir);
diary off;
