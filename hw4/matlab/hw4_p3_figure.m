% HW4, Problem 3(c): pressure-deflection diagram.
% Angles are in degrees, counterclockwise from the state-1 flow.
gamma = 1.4;
M1 = 4.0;
theta2 = 20.0;
k = (gamma-1)/2;
F = @(M) 1 + k*M.^2;
nu = @(M) sqrt((gamma+1)/(gamma-1)) .* ...
    atand(sqrt((gamma-1)/(gamma+1)*(M.^2-1))) - atand(sqrt(M.^2-1));

% State 2 follows a smooth isentropic compression from state 1.
M2 = fzero(@(M) nu(M) - (nu(M1)-theta2), [1 M1]);
p2 = (F(M1)/F(M2))^(gamma/(gamma-1));  % p2 / p1

% Use beta from the Mach angle through the maximum attached turn.
turn = @(beta) atand(2*cotd(beta).*(M1^2*sind(beta).^2-1) ./ ...
    (M1^2*(gamma+cosd(2*beta))+2));
pressure = @(beta) 1 + 2*gamma/(gamma+1)*(M1^2*sind(beta).^2-1);
mu = asind(1/M1);
betaLimit = fminbnd(@(beta) -turn(beta), mu, 90);
beta = linspace(mu, betaLimit, 600);

% For the lower stream, increasing the flow angle from theta2 is an expansion.
maxAngle = 40;
finalMach = fzero(@(M) nu(M)-nu(M2)-(maxAngle-theta2), [M2 10]);
expMach = linspace(M2, finalMach, 500);
expTheta = theta2 + nu(expMach) - nu(M2);
expPressure = p2*(F(M2)./F(expMach)).^(gamma/(gamma-1));

% At a trial common pressure q = p/p1, compare the two flow directions.
betaAtPressure = @(q) asind(sqrt(1 + (q-1)*(gamma+1)/(2*gamma))/M1);
machAtPressure = @(q) sqrt((F(M2)*(p2/q)^((gamma-1)/gamma)-1)/k);
turnMismatch = @(q) turn(betaAtPressure(q)) - ...
    (theta2 + nu(machAtPressure(q)) - nu(M2));
pSlip = fzero(turnMismatch, [1 p2]);
thetaSlip = turn(betaAtPressure(pSlip));
assert(betaAtPressure(pSlip) < betaLimit && abs(turnMismatch(pSlip)) < 1e-8);
fprintf('P3: theta_slip = %.5f deg; p3/p1 = p4/p1 = %.5f\n', thetaSlip, pSlip);

fig = figure('Color','w','Units','inches','Position',[1 1 7.0 4.4], ...
    'Visible','off');
ax = axes(fig,'Position',[0.11 0.21 0.85 0.75]);
hold(ax,'on');
shockLine = plot(ax,turn(beta),pressure(beta),'-','LineWidth',1.4);
expLine = plot(ax,expTheta,expPressure,'--','LineWidth',1.5);
plot(ax,0,1,'ko','MarkerFaceColor','w','MarkerSize',5);
state2 = plot(ax,theta2,p2,'ko','MarkerFaceColor','w','MarkerSize',5);
matched = plot(ax,thetaSlip,pSlip,'k.','MarkerSize',11);
text(ax,0.7,1,'1','VerticalAlignment','top','FontSize',10);
xlabel(ax,'Flow direction, \theta (deg)');
ylabel(ax,'Static pressure ratio, p/p_1');
xlim(ax,[-0.6 maxAngle]);
ylim(ax,[0 16]);
grid(ax,'on');
box(ax,'on');
set(ax,'FontSize',10,'Layer','top');
leg = legend(ax,[shockLine expLine],{'Weak shock from state 1', ...
    'Expansion from state 2'},'Orientation','horizontal','Box','off');
set(leg,'Units','normalized','Position',[0.12 0.01 0.81 0.07]);

% The inset resolves the two states within half a degree of each other.
detail = axes(fig,'Position',[0.19 0.61 0.33 0.28]);
hold(detail,'on');
copyobj([shockLine expLine state2 matched],detail);
xlim(detail,[19.6 21.2]);
ylim(detail,[5.02 5.75]);
xticks(detail,[20 20.5 21]);
yticks(detail,[5.2 5.4 5.6]);
text(detail,theta2+0.06,p2+0.04,'2','FontSize',9);
text(detail,thetaSlip+0.06,pSlip-0.075,'3, 4','FontSize',9);
set(detail,'FontSize',8,'Layer','top');
box(detail,'on');

outputDir = fullfile(fileparts(mfilename('fullpath')),'..','figures');
if ~isfolder(outputDir)
    mkdir(outputDir);
end
exportgraphics(fig,fullfile(outputDir,'HW4_P3_pressure_deflection.pdf'), ...
    'ContentType','vector','BackgroundColor','white');
close(fig);
