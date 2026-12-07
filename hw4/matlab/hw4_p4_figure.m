% HW4, Problem 4. Oblique-shock reflection at a straight wall.
% All flow and shock angles in this file are in degrees.
gamma = 1.4;
M1 = 4;
normalPressure = pressureRatio(M1,90,gamma);

thetaN = bisect(@(theta) regularPressure(theta,M1,gamma) - normalPressure,20,24);
thetaD = bisect(@(theta) availableTurn(theta,M1,gamma) - theta,24,28);

% Compute the incident shock and the limiting reflected shock in each case.
turns = [thetaN, thetaD];
wallPressure = zeros(1,2);
incidentAngle = zeros(1,2);
M2 = zeros(1,2);
p2OverP1 = zeros(1,2);
for k = 1:2
    incidentAngle(k) = weakShockAngle(M1,turns(k),gamma);
    M2(k) = downstreamMach(M1,incidentAngle(k),gamma);
    p2OverP1(k) = pressureRatio(M1,incidentAngle(k),gamma);
end
betaRN = weakShockAngle(M2(1),thetaN,gamma);
betaRD = peakShockAngle(M2(2),gamma);
wallPressure(1) = p2OverP1(1) * pressureRatio(M2(1),betaRN,gamma);
wallPressure(2) = p2OverP1(2) * pressureRatio(M2(2),betaRD,gamma);

% The polar runs from the Mach wave to the normal shock, through both branches.
fig = figure('Visible','off','Color','w','Units','inches','Position',[1 1 6.3 4.4]);
ax = axes('Parent',fig);
hold(ax,'on');
grid(ax,'on');
box(ax,'on');
xline(ax,0,':k','HandleVisibility','off');
beta = linspace(asind(1/M1),90,601);
plot(ax,turnAngle(M1,beta,gamma),pressureRatio(M1,beta,gamma), ...
    'k-','LineWidth',1.3,'DisplayName','Incident');

lineStyles = {'--','-.'};
colors = [0 0.4470 0.7410; 0.8500 0.3250 0.0980];
curveNames = {'Reflected (von Neumann)','Reflected (detachment)'};
wallAngle = [betaRN,betaRD];
for k = 1:2
    % Include the limiting wall point itself in the sampled curve.
    beta = sort([linspace(asind(1/M2(k)),90,601), wallAngle(k)]);
    phi = turns(k) - turnAngle(M2(k),beta,gamma);
    pOverP1 = p2OverP1(k) .* pressureRatio(M2(k),beta,gamma);
    plot(ax,phi,pOverP1,lineStyles{k},'Color',colors(k,:), ...
        'LineWidth',1.4,'DisplayName',curveNames{k});
    plot(ax,0,wallPressure(k),'o','Color',colors(k,:), ...
        'MarkerFaceColor',colors(k,:),'MarkerSize',5,'HandleVisibility','off');
end
text(ax,-0.9,wallPressure(1)-0.7,sprintf('N: %.3f',wallPressure(1)), ...
    'HorizontalAlignment','right','VerticalAlignment','top');
text(ax,1.2,wallPressure(2),sprintf('D: %.3f',wallPressure(2)), ...
    'HorizontalAlignment','left','VerticalAlignment','middle');
xlabel(ax,'Absolute flow angle, \phi (deg)');
ylabel(ax,'Static pressure ratio, p/p_1');
xlim(ax,[-12 42]);
ylim(ax,[0 42]);
legend(ax,'Location','southoutside','Orientation','horizontal', ...
    'Box','off','FontSize',9);
set(ax,'FontSize',10);

fprintf('                 theta (deg)   beta_i (deg)     M2       p3/p1\n');
fprintf('von Neumann       %9.5f      %9.5f    %7.5f    %8.5f\n', ...
    thetaN,incidentAngle(1),M2(1),wallPressure(1));
fprintf('Detachment        %9.5f      %9.5f    %7.5f    %8.5f\n', ...
    thetaD,incidentAngle(2),M2(2),wallPressure(2));
figureFolder = fullfile(fileparts(fileparts(mfilename('fullpath'))),'figures');
if ~isfolder(figureFolder)
    mkdir(figureFolder);
end
exportgraphics(fig,fullfile(figureFolder,'HW4_P4_polars.pdf'), ...
    'ContentType','vector','BackgroundColor','white');
close(fig);

function delta = turnAngle(M,beta,g)
    numerator = 2 .* cotd(beta) .* (M^2 .* sind(beta).^2 - 1);
    denominator = M^2 .* (g + cosd(2.*beta)) + 2;
    delta = atand(numerator ./ denominator);
end

function ratio = pressureRatio(M,beta,g)
    ratio = 1 + 2*g/(g+1) .* (M^2 .* sind(beta).^2 - 1);
end

function Mout = downstreamMach(M,beta,g)
    MnInSquared = (M*sind(beta))^2;
    MnOut = sqrt((1+(g-1)*MnInSquared/2)/(g*MnInSquared-(g-1)/2));
    Mout = MnOut / sind(beta-turnAngle(M,beta,g));
end

function beta = peakShockAngle(M,g)
    % The positive root for tan(beta)^2 follows from d(delta)/d(beta) = 0.
    A = M^2-1;
    B = M^2*(g-1)+2;
    C = M^2*(g+1)+2;
    q = A*C+3*B;
    tanSquared = (q+sqrt(q^2+4*A*B*C))/(2*A*B);
    beta = atand(sqrt(tanSquared));
end

function beta = weakShockAngle(M,delta,g)
    beta = bisect(@(b) turnAngle(M,b,g)-delta,asind(1/M),peakShockAngle(M,g));
end

function p3OverP1 = regularPressure(theta,M1,g)
    betaI = weakShockAngle(M1,theta,g);
    M2 = downstreamMach(M1,betaI,g);
    betaR = weakShockAngle(M2,theta,g);
    p3OverP1 = pressureRatio(M1,betaI,g)*pressureRatio(M2,betaR,g);
end

function deltaMax = availableTurn(theta,M1,g)
    M2 = downstreamMach(M1,weakShockAngle(M1,theta,g),g);
    deltaMax = turnAngle(M2,peakShockAngle(M2,g),g);
end

function x = bisect(f,lo,hi)
    flo = f(lo);
    assert(flo*f(hi) <= 0,'The angle interval must bracket a root.');
    while hi-lo > 1e-12
        x = (lo+hi)/2;
        fx = f(x);
        if fx == 0
            return
        elseif flo*fx <= 0
            hi = x;
        else
            lo = x;
            flo = fx;
        end
    end
    x = (lo+hi)/2;
end
