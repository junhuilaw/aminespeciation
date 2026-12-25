% clc
clear
format long
Colors = get(gca,'ColorOrder');
H = rgb2hex(Colors);

cDMEA	= [3	3	3	3	2	2	2	2	2	2	2	2	2	2	2	1	1	1	1	1	1	1	1	1	1	1];
KCl	= [0	0	0	0	0	0	0	0	0	2	2	2	2	2	2	0	0	0	0	0	0	2	2	2	2	2];
pCO2	= [20	40	80	101.325	10	20	40	80	101.325	5	10	20	40	80	101.325	5	10	20	40	80	101.325	5	10	20	40	101.325];
pHo	= [8.71	8.47	8.19	8.14	8.64	8.41	8.16	7.92	7.79	8.75	8.63	8.41	8.23	7.95	7.87	8.55	8.41	8.18	7.95	7.65	7.57	8.61	8.33	8.16	7.93	7.50];
alpha	= [0.791	0.863	0.909	0.906	0.782	0.842	0.915	0.944	0.948	0.777	0.811	0.892	0.915	0.951	0.960	0.737	0.821	0.882	0.971	0.980	0.984	0.844	0.896	0.926	0.976	1.042];
Bicarb	= [2.170	2.452	2.654	2.667	1.401	1.571	1.759	1.858	1.875	1.361	1.483	1.694	1.786	1.892	1.920	0.674	0.774	0.853	0.955	0.974	0.979	0.764	0.851	0.900	0.962	1.042];
Carb	= [0.204	0.137	0.072	0.051	0.164	0.113	0.072	0.031	0.022	0.192	0.139	0.090	0.045	0.009	0.000	0.063	0.048	0.029	0.016	0.006	0.005	0.080	0.045	0.026	0.013	0.000];
DMEA	= [0.071	0.078	0.017	0.000	0.160	0.092	0.046	0.011	0.000	0.076	0.051	0.028	0.014	0.003	0.000	0.092	0.060	0.032	0.014	0.006	0.003	0.055	0.028	0.017	0.008	0.000];
DMEAH	= [2.929	2.922	2.983	3.000	1.840	1.908	1.954	1.989	2.000	1.924	1.949	1.972	1.986	1.997	2.000	0.908	0.940	0.968	0.986	0.994	0.997	0.945	0.972	0.983	0.992	1.000];
Input = [cDMEA' KCl' pCO2']';
Output = [DMEAH' Bicarb' alpha']';


% Normalize
[inputNorm, inputSettings] = normalizeData(Input);
[targetNorm, targetSettings] = normalizeData(Output);

cv = load("cv.mat");

trainIdx = cv.cv.training(2);
valIdx = cv.cv.test(2);

xTrain = inputNorm(:, trainIdx);
tTrain = targetNorm(:, trainIdx);
xVal = inputNorm(:, valIdx);
tVal = targetNorm(:, valIdx);

% nInput = size(xTestNorm, 1);
nHidden = 5;           % Same number used during PSO training

% Re-create and configure network (NO training needed)
net = feedforwardnet(nHidden);
net = configure(net,inputNorm,targetNorm);
net.divideFcn = 'dividetrain';

% ub2
% PSO Trained
% 50 particles , 10k iter
bestWBpso = [-1.638517475	-1.999999957	-0.019281595	1.999999994	1.936950459	-1.484155065	0.03725441	-0.858052999	0.698436439	1.851575553	0.787323719	-0.11605778	-0.039068122	-0.27443581	-0.931611997	1.498052305	-1.642989198	-0.111698745	-0.261179348	-1.848336979	0.965481782	-0.430513534	-0.790856753	-1.504809862	0.249116172	1.235343478	0.004524184	-0.505046637	-1.999999884	-1.351537311	-1.081953839	0.346737411	-1.239404459	0.018368398	-0.763840576	-1.20376656	0.295745343	1.129108095];

% LM Trained
bestWBlm = [-0.205201867
-0.408158929
-2.96523461
3.980092531
-5.115305566
-3.238614199
2.709625053
-11.32232143
0.03446088
-3.532268901
-2.11696407
1.543787988
6.068844456
0.134546937
-7.448598879
0.363681238
1.102296591
1.647907781
1.533532891
1.557268013
-12.15580419
-24.09138262
-70.77997137
-0.538038242
-0.218605745
0.569325337
0.036711744
0.292503709
0.372427724
-0.483704749
-0.381451143
0.14772409
12.21035943
24.26193998
71.1517958
0.061536108
0.049428135
-0.124103634];

% Load the best weight vector 
wbpso = bestWBpso;  % or wbFolds{1}, etc.
wblm = bestWBlm;

% Assign the weights and biases
netpso = setwb(net, wbpso);
netlm = setwb(net, wblm);

outputTrain = denormalizeData(tTrain,targetSettings);
outputTest = denormalizeData(tVal,targetSettings);

%% PSO
% Predict
yTrainNorm_pso = netpso(xTrain);
yTestNorm_pso = netpso(xVal);

% Denormalize the output
yPredTrain_pso = denormalizeData(yTrainNorm_pso,targetSettings);
yPredTest_pso = denormalizeData(yTestNorm_pso,targetSettings);

% Metrics
mseTrain_pso = computeMSE(outputTrain, yPredTrain_pso);
r2Train_pso = rsquared(outputTrain, yPredTrain_pso);
aadTrain_pso = computeAAD(outputTrain, yPredTrain_pso);
aardTrain_pso = computeAARD(outputTrain, yPredTrain_pso);
mseTest_pso = computeMSE(outputTest, yPredTest_pso);
r2Test_pso = rsquared(outputTest, yPredTest_pso);
aadTest_pso = computeAAD(outputTest, yPredTest_pso);
aardTest_pso = computeAARD(outputTest, yPredTest_pso);
R2_pso = [r2Train_pso;r2Test_pso];
AAD_pso = [aadTrain_pso;aadTest_pso];
AARD_pso = [aardTrain_pso;aardTest_pso];
MSE_pso = [mseTrain_pso;mseTest_pso];

% Metrics for each output
[AARDtrainspso,AADtrainsppso,R2trainsppso] = computeMetrics(outputTrain, yPredTrain_pso);
[AARDtestsppso,AADtestsppso,R2testsppso] = computeMetrics(outputTest, yPredTest_pso);
Metric_pso = 0.8*[AARDtrainspso;AADtrainsppso;R2trainsppso]+0.2*[AARDtestsppso;AADtestsppso;R2testsppso];

%% LM
% Predict
yTrainNorm_lm = netlm(xTrain);
yTestNorm_lm = netlm(xVal);

% Denormalize the output
yPredTrain_lm = denormalizeData(yTrainNorm_lm,targetSettings);
yPredTest_lm = denormalizeData(yTestNorm_lm,targetSettings);

% Metrics
mseTrain_lm = computeMSE(outputTrain, yPredTrain_lm);
r2Train_lm = rsquared(outputTrain', yPredTrain_lm');
aadTrain_lm = computeAAD(outputTrain, yPredTrain_lm);
aardTrain_lm = computeAARD(outputTrain, yPredTrain_lm);
mseTest_lm = computeMSE(outputTest, yPredTest_lm);
r2Test_lm = rsquared(outputTest', yPredTest_lm');
aadTest_lm = computeAAD(outputTest, yPredTest_lm);
aardTest_lm = computeAARD(outputTest, yPredTest_lm);
R2_lm = [r2Train_lm;r2Test_lm];
AAD_lm = [aadTrain_lm;aadTest_lm];
AARD_lm = [aardTrain_lm;aardTest_lm];
MSE_lm = [mseTrain_lm;mseTest_lm];

% Metrics for each output
[AARDtrainsplm,AADtrainsplm,R2trainsplm] = computeMetrics(outputTrain, yPredTrain_lm);
[AARDtestsplm,AADtestsplm,R2testsplm] = computeMetrics(outputTest, yPredTest_lm);
Metric_lm = 0.8*[AARDtrainsplm;AADtrainsplm;R2trainsplm]+0.2*[AARDtestsplm;AADtestsplm;R2testsplm];

%% Sensitivity Analysis
% for PSO only
In_r = Input(:,5:end);
Out_r = Output(:,5:end);
[inputNorm, inputSet] = normalizeData(In_r);
[targetNorm, outSet] = normalizeData(Out_r);
yPSO = netpso(inputNorm);
yPSOnorm = denormalizeData(yPSO, outSet);
DMEAH_pred = yPSOnorm(1,:);
Bicarb_pred = yPSOnorm(2,:);
alpha_pred = yPSOnorm(3,:);

r_C_DMEAH = senanl(inputNorm(1,:), yPSO(1,:));
r_C_Bicarb = senanl(inputNorm(1,:), yPSO(2,:));
r_C_alpha = senanl(inputNorm(1,:), yPSO(3,:));

r_KCl_DMEAH = senanl(inputNorm(2,:), yPSO(1,:));
r_KCl_Bicarb = senanl(inputNorm(2,:), yPSO(2,:));
r_KCl_alpha = senanl(inputNorm(2,:), yPSO(3,:));

r_p_DMEAH = senanl(inputNorm(3,:), yPSO(1,:));
r_p_Bicarb = senanl(inputNorm(3,:), yPSO(2,:));
r_p_alpha = senanl(inputNorm(3,:), yPSO(3,:));

%% Plots
titles = {'DMEAH^+' 'HCO_3^-' 'CO_2 Loading'};

max1 = targetSettings.max(1);
max2 = targetSettings.max(2);
max3 = targetSettings.max(3);

min1 = targetSettings.min(1);
min2 = targetSettings.min(2);
min3 = targetSettings.min(3);

figure(1)
t1 = tiledlayout(3,2);
nexttile 
plot(min1:0.01:max1,min1:0.01:max1,'k')
hold on
plot(outputTrain(1,:), yPredTrain_pso(1,:),'o','Color', H(1));
plot(outputTrain(1,:), yPredTrain_lm(1,:),'d','Color', H(2));
hold off
axis square
ylim([min1 max1])
xlim([min1 max1])
text(0.7,0.15,'(a-1)','Units','normalized')

nexttile 
plot(min1:0.01:max1,min1:0.01:max1,'k')
hold on
plot(outputTest(1,:), yPredTest_pso(1,:),'o','Color', H(1));
plot(outputTest(1,:), yPredTest_lm(1,:),'d','Color', H(2));
hold off
axis square
ylim([min1 max1])
xlim([min1 max1])
text(0.7,0.15,'(a-2)','Units','normalized')

nexttile 
plot(min2:0.01:max2,min2:0.01:max2,'k')
hold on
plot(outputTrain(2,:), yPredTrain_pso(2,:),'o','Color', H(1));
plot(outputTrain(2,:), yPredTrain_lm(2,:),'d','Color', H(2));
hold off
axis square
ylim([min2 max2])
xlim([min2 max2])
text(0.7,0.15,'(b-1)','Units','normalized')

nexttile 
plot(min2:0.01:max2,min2:0.01:max2,'k')
hold on
plot(outputTest(2,:), yPredTest_pso(2,:),'o','Color', H(1));
plot(outputTest(2,:), yPredTest_lm(2,:),'d','Color', H(2));
hold off
axis square
ylim([min2 max2])
xlim([min2 max2])
text(0.7,0.15,'(b-2)','Units','normalized')

nexttile 
plot(min3:0.01:max3,min3:0.01:max3,'k')
hold on
plot(outputTrain(3,:), yPredTrain_pso(3,:),'o','Color', H(1));
plot(outputTrain(3,:), yPredTrain_lm(3,:),'d','Color', H(2));
hold off
axis square
ylim([min3 max3])
xlim([min3 max3])
text(0.7,0.15,'(c-1)','Units','normalized')

nexttile 
plot(min3:0.01:max3,min3:0.01:max3,'k')
hold on
plot(outputTest(3,:), yPredTest_pso(3,:),'o','Color', H(1));
plot(outputTest(3,:), yPredTest_lm(3,:),'d','Color', H(2));
hold off
axis square
ylim([min3 max3])
xlim([min3 max3])
text(0.7,0.15,'(c-2)','Units','normalized')
t1.TileSpacing = 'compact';
t1.Padding = 'compact';
lgd1 = legend('y = x','PSO-NN','LM-NN','Orientation','horizontal');
lgd1.Layout.Tile = 'north';
xlabel(t1,'Experimental Data')
ylabel(t1,'Predicted Data')

X = {'[DMEA]' '[KCl]' 'P_C_O_2'};
Y1 = [r_C_DMEAH;r_KCl_DMEAH;r_p_DMEAH];
Y2 = [r_C_Bicarb;r_KCl_Bicarb;r_p_Bicarb;];
Y3 = [r_C_alpha;r_KCl_alpha;r_p_alpha];

figure(2)
t2 = tiledlayout(1,3);
nexttile
b = bar(X,Y1,0.5);
text(0.8,0.9,'(a)',Units='normalized')
x = 1:length(Y1);
y = round(Y1,3);
for i = 1:length(Y1)
    if y(i) > 0
        hi = 0.07;
    else
        hi = -0.07;
    end
    text(x(i), y(i) + hi, num2str(y(i)), 'HorizontalAlignment', 'center');
end
axis square
ylim([0, 1.2])

nexttile
b2 = bar(X,Y2,0.5);
text(0.8,0.9,'(b)',Units='normalized')
x = 1:length(Y2);
y = round(Y2,3);
for i = 1:length(Y2)
    if y(i) > 0
        hi = 0.07;
    else
        hi = -0.07;
    end
    text(x(i), y(i) + hi, num2str(y(i)), 'HorizontalAlignment', 'center');
end
axis square
ylim([0,1.2])

nexttile
b3 = bar(X,Y3,0.5);
text(0.8,0.9,'(c)',Units='normalized')
x = 1:length(Y3);
y = round(Y3,3);
for i = 1:length(Y3)
    if y(i) > 0
        hi = 0.1;
    else
        hi = -0.1;
    end
    text(x(i), y(i) + hi, num2str(y(i)), 'HorizontalAlignment', 'center');
end
axis square
ylim([-1.2,1.2])

t2.Padding = 'compact';
t2.TileSpacing = 'compact';
ylabel(t2,'Relevancy Factor')

%% Functions

function r2 = rsquared(yTrue, yPred)
    SS_res = sum((yTrue - yPred).^2);
    SS_tot = sum((yTrue - mean(yTrue)).^2);
    r2 = 1 - SS_res / SS_tot;
end

function aad = computeAAD(yTrue, yPred)
    deviation = abs(yTrue - yPred)';
    aad = mean(mean(deviation))*100;
end

function aard = computeAARD(yTrue, yPred)
    deviation = abs(yTrue - yPred)'./yTrue';
    aard = mean(mean(deviation))*100;
end

function [aard, aad, r2] = computeMetrics(yTrue, yPred)
    [row, ~] = size(yTrue);
    for i = 1:1:row
        aard(i) = computeAARD(yTrue(i,:),yPred(i,:));
        aad(i) = computeAAD(yTrue(i,:),yPred(i,:));
        r2(i) = rsquared(yTrue(i,:),yPred(i,:));
    end
end

function mseval = computeMSE(yTrue, yPred)

    mseval = mse(yTrue-yPred);
end

function [normalizedData, settings] = normalizeData(data)
    dataMin = min(data, [], 2);
    dataMax = max(data, [], 2);
    settings.min = dataMin;
    settings.max = dataMax;
    settings.range = dataMax - dataMin;
    normalizedData = (data - dataMin) ./ settings.range;
end

function denormalizedData = denormalizeData(normalizedData, settings)
    denormalizedData = normalizedData .* settings.range + settings.min;
end

function rval = senanl(Input,Output)
    Omean = mean(Output);
    Imean = mean(Input);
    In = Input-Imean;
    Out = Output-Omean;
    numer = sum(In.*Out);
    denom_In = sum(In.^2);
    denom_Out = sum(Out.^2);
    denom = sqrt(denom_In.*denom_Out);
    rval = numer/denom;
end