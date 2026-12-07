% AE 520 HW4, Problem 2. Centered expansion and reflection at a closed wall.
gamma = 1.4;
a4 = 400;                         % m/s
p3_p4 = 0.50;
xw = -2.0;                        % m; the fan starts at x = 0
n = 100;                          % intervals in the incoming invariant

a3 = a4*p3_p4^((gamma-1)/(2*gamma));
u3 = 2*(a4-a3)/(gamma-1);
tHead = -xw/a4;

% Row i follows one incident C-. Column j follows one reflected C+.
% At each wall intersection j=i, J+ = -J-.
k = 2/(gamma-1);
jMinus = linspace(-k*a4, u3-k*a3, n+1).';
jPlus = -jMinus.';
u = (jMinus+jPlus)/2;
a = (jPlus-jMinus)/(2*k);
cMinus = u-a;
cPlus = u+a;
x = nan(n+1);
t = nan(n+1);

% The first reflected C+ crosses the straight incident rays of the fan.
t(:,1) = tHead*(a4./a(:,1)).^((gamma+1)/(2*(gamma-1)));
x(:,1) = cMinus(:,1).*t(:,1);

for i = 2:n+1
    for j = 2:i-1
        vPlus = (cPlus(i-1,j)+cPlus(i,j))/2;
        vMinus = (cMinus(i,j-1)+cMinus(i,j))/2;
        t(i,j) = (x(i,j-1)-x(i-1,j)+vPlus*t(i-1,j)-vMinus*t(i,j-1)) ...
               /(vPlus-vMinus);
        x(i,j) = x(i,j-1)+vMinus*(t(i,j)-t(i,j-1));
    end
    % Close this C- on the stationary wall with its local endpoint speed.
    vMinus = (cMinus(i,i-1)+cMinus(i,i))/2;
    x(i,i) = xw;
    t(i,i) = t(i,i-1)+(xw-x(i,i-1))/vMinus;
end
tTail = t(end,end);
assert(abs(1e3*tTail-9.980)<0.001, 'Check the tail arrival time.');

fig = figure('Visible','off','Color','w','Units','inches','Position',[1 1 6.4 4.1]);
ax = axes('Parent',fig);
hold(ax,'on')
blue = [0 0.4470 0.7410];
orange = [0.8500 0.3250 0.0980];
plot(ax,[xw xw],[0 12],'k-','LineWidth',1.2);

% Extrapolate only the segment after the first interaction (part d).
straightTail = plot(ax,[x(end,1) xw],1e3*[t(end,1) xw/(u3-a3)], ...
    ':','Color',[0.35 0.35 0.35],'LineWidth',1.3);
for i = 1:20:n+1
    width = 0.85;
    if i == 1 || i == n+1
        width = 1.5;
    end
    incoming = plot(ax,[0 x(i,1:i)],1e3*[0 t(i,1:i)], ...
        '-','Color',blue,'LineWidth',width);
end
for j = 1:20:n
    % End each reflected characteristic at its crossing with the incoming tail.
    outgoing = plot(ax,x(j:end,j),1e3*t(j:end,j), ...
        '--','Color',orange,'LineWidth',1.15);
end

plot(ax,[xw xw],1e3*[tHead tTail],'ko','MarkerFaceColor','k','MarkerSize',4);
text(ax,xw-0.04,1e3*tHead,sprintf('%.2f ms',1e3*tHead), ...
    'HorizontalAlignment','right','FontSize',9);
text(ax,xw-0.04,1e3*tTail,sprintf('%.2f ms',1e3*tTail), ...
    'HorizontalAlignment','right','FontSize',9);
text(ax,xw-0.04,11.7,'Wall','HorizontalAlignment','right','FontSize',9);
xlim(ax,[-2.48 0.05])
ylim(ax,[0 12])
xticks(ax,-2:0.5:0)
yticks(ax,0:2:12)
xlabel(ax,'Position, x (m)')
ylabel(ax,'Time, t (ms)')
legend(ax,[incoming outgoing straightTail], ...
    {'Incident C^{-}','Reflected C^{+}','Tail at initial speed'}, ...
    'Location','northeast','Box','off');
set(ax,'FontSize',10,'Box','on','TickDir','out')

outDir = fullfile(fileparts(fileparts(mfilename('fullpath'))),'figures');
if ~isfolder(outDir)
    mkdir(outDir);
end
exportgraphics(fig,fullfile(outDir,'HW4_P2_wall.pdf'), ...
    'ContentType','vector','BackgroundColor','white');
close(fig);
