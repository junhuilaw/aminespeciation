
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

% PSO
wb50 = [-1.638517475	-1.999999957	-0.019281595	1.999999994	1.936950459	-1.484155065	0.03725441	-0.858052999	0.698436439	1.851575553	0.787323719	-0.11605778	-0.039068122	-0.27443581	-0.931611997	1.498052305	-1.642989198	-0.111698745	-0.261179348	-1.848336979	0.965481782	-0.430513534	-0.790856753	-1.504809862	0.249116172	1.235343478	0.004524184	-0.505046637	-1.999999884	-1.351537311	-1.081953839	0.346737411	-1.239404459	0.018368398	-0.763840576	-1.20376656	0.295745343	1.129108095];
wb100 = [-1.117660623	1.408971383	-1.822332318	2	0.926709201	-0.413716931	1.429374517	-0.264808411	-0.004942214	0.915805273	0.003081024	1.587104126	-0.062463395	0.0733086	-0.787690692	-0.203743613	0.052618601	-1.496593331	1.735402253	0.022954991	-0.763418827	-2	-1.622456358	0.491327597	-1.352565028	-1.164972604	0.903380136	0.606923522	-0.369414998	-0.087453064	1.62814419	0.38063159	0.073388128	1.986844812	2	1.262275921	0.822871876	-0.708141457];
wb200 = [-1.999999999	2	1.768156687	-2	0.020520331	0.722357016	-0.114443375	0.5770255	-0.985306464	1.99999869	-0.094082436	0.133005926	-0.149416779	0.781060295	0.012548242	-1.999999999	1.770640408	-0.073445249	0.354324386	0.031176569	0.81337789	-0.937369202	-1.862699504	-0.008951952	-0.361282756	0.220054772	0.061064808	0.17387981	1.959682601	-1.073025862	0.747777409	0.93839119	-0.141057119	0.143652674	0.393778214	1.041177597	0.836937926	-0.334705755];

% Assign the weights and biases
net_50 = setwb(net, wb50);
net_100 = setwb(net, wb100);
net_200 = setwb(net, wb200);

outputTrain = denormalizeData(tTrain,targetSettings);
outputTest = denormalizeData(tVal,targetSettings);

%% Prediction
% 50 particles
yTrainNorm_50 = net_50(xTrain);
yTestNorm_50 = net_50(xVal);

% Denormalize the output
yPredTrain_50 = denormalizeData(yTrainNorm_50,targetSettings);
yPredTest_50 = denormalizeData(yTestNorm_50,targetSettings);
[AllMetric_50, R2_50, AAD_50, AARD_50, MSE_50] = metrics(outputTrain, outputTest, yPredTrain_50, yPredTest_50);

% 100 particles
yTrainNorm_100 = net_100(xTrain);
yTestNorm_100 = net_100(xVal);

% Denormalize the output
yPredTrain_100 = denormalizeData(yTrainNorm_100,targetSettings);
yPredTest_100 = denormalizeData(yTestNorm_100,targetSettings);
[AllMetric_100, R2_100, AAD_100, AARD_100, MSE_100] = metrics(outputTrain, outputTest, yPredTrain_100, yPredTest_100);

% 200 particles
yTrainNorm_200 = net_200(xTrain);
yTestNorm_200 = net_200(xVal);

% Denormalize the output
yPredTrain_200 = denormalizeData(yTrainNorm_200,targetSettings);
yPredTest_200 = denormalizeData(yTestNorm_200,targetSettings);
[AllMetric_200, R2_200, AAD_200, AARD_200, MSE_200] = metrics(outputTrain, outputTest, yPredTrain_200, yPredTest_200);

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
plot(outputTrain(1,:), yPredTrain_50(1,:),'o','Color', H(1));
hold off
axis square
ylim([min1 max1])
xlim([min1 max1])
text(0.7,0.15,'(a-1)','Units','normalized')

nexttile 
plot(min1:0.01:max1,min1:0.01:max1,'k')
hold on
plot(outputTest(1,:), yPredTest_50(1,:),'o','Color', H(1));
hold off
axis square
ylim([min1 max1])
xlim([min1 max1])
text(0.7,0.15,'(a-2)','Units','normalized')

nexttile 
plot(min2:0.01:max2,min2:0.01:max2,'k')
hold on
plot(outputTrain(2,:), yPredTrain_50(2,:),'o','Color', H(1));
hold off
axis square
ylim([min2 max2])
xlim([min2 max2])
text(0.7,0.15,'(b-1)','Units','normalized')

nexttile 
plot(min2:0.01:max2,min2:0.01:max2,'k')
hold on
plot(outputTest(2,:), yPredTest_50(2,:),'o','Color', H(1));
hold off
axis square
ylim([min2 max2])
xlim([min2 max2])
text(0.7,0.15,'(b-2)','Units','normalized')

nexttile 
plot(min3:0.01:max3,min3:0.01:max3,'k')
hold on
plot(outputTrain(3,:), yPredTrain_50(3,:),'o','Color', H(1));
hold off
axis square
ylim([min3 max3])
xlim([min3 max3])
text(0.7,0.15,'(c-1)','Units','normalized')

nexttile 
plot(min3:0.01:max3,min3:0.01:max3,'k')
hold on
plot(outputTest(3,:), yPredTest_50(3,:),'o','Color', H(1));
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

function [AllMetric, R2, AAD, AARD, MSE] = metrics(outputTrain, outputTest, yPredTrain, yPredTest)

mseTrain = computeMSE(outputTrain, yPredTrain);
r2Train = rsquared(outputTrain, yPredTrain);
aadTrain = computeAAD(outputTrain, yPredTrain);
aardTrain = computeAARD(outputTrain, yPredTrain);
mseTest = computeMSE(outputTest, yPredTest);
r2Test = rsquared(outputTest, yPredTest);
aadTest = computeAAD(outputTest, yPredTest);
aardTest = computeAARD(outputTest, yPredTest);
R2 = [r2Train;r2Test];
AAD = [aadTrain;aadTest];
AARD = [aardTrain;aardTest];
MSE = [mseTrain;mseTest];

% Metrics for each output
[AARDtrain,AADtrain,R2train] = computeMetrics(outputTrain, yPredTrain);
[AARDtest,AADtest,R2test] = computeMetrics(outputTest, yPredTest);
AllMetric = 0.8*[AARDtrain;AADtrain;R2train]+0.2*[AARDtest;AADtest;R2test];
end