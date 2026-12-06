from math import asin, atan, cos, degrees, exp, log, pi, radians, sin, sqrt, tan
from pprint import pprint

G = 1.4
R = 287.0


def root(f, lo, hi, tol=1e-13):
    flo, fhi = f(lo), f(hi)
    if flo == 0:
        return lo
    if fhi == 0:
        return hi
    if flo*fhi > 0:
        raise ValueError(f'Root not bracketed in {lo}, {hi}')
    while hi-lo > tol:
        mid = (lo+hi)/2
        fm = f(mid)
        if fm == 0:
            return mid
        if flo*fm <= 0:
            hi = mid
        else:
            lo, flo = mid, fm
    return (hi+lo)/2


def normal(m):
    return (1+2*G/(G+1)*(m*m-1),
            (G+1)*m*m/(2+(G-1)*m*m),
            sqrt((1+(G-1)*m*m/2)/(G*m*m-(G-1)/2)))


def nu(m):
    x = sqrt(m*m-1)
    k = sqrt((G+1)/(G-1))
    return k*atan(x/k)-atan(x)


def turn(m,b):
    y = 2*(m*m*sin(b)**2-1)/tan(b)
    return atan(y/(m*m*(G+cos(2*b))+2))


def peak(m):
    # The maximum of delta(beta) solves d(delta)/d(beta)=0.
    m2 = m*m
    s2 = ((G+1)*m2/4-1+sqrt((G+1)*((G+1)*m2*m2/16+(G-1)*m2/2+1)))/(G*m2)
    return asin(sqrt(s2))


def beta(m,d):
    if abs(d) < 1e-14:
        return asin(1/m)
    return root(lambda b: turn(m,b)-d, asin(1/m), peak(m))


def shock(m,d,b=None):
    b = beta(m,d) if b is None else b
    p,_,mn2 = normal(m*sin(b))
    return p, mn2/sin(b-d), b


def problem1():
    a1 = sqrt(G*R*300)
    k = (G+1)*434/(2*a1)
    ms = (k+sqrt(k*k+4))/2
    vs = 100+a1*ms
    pr,dr,m2 = normal(ms)
    t2 = 300*pr/dr
    u2 = -ms*a1/dr
    cp = G*R/(G-1)
    assert abs(vs+u2-534)<1e-9
    def stagnation(p,t,w):
        t0 = t+w*w/(2*cp)
        return t0,p*(t0/t)**(G/(G-1))
    labs = [stagnation(100,300,100),stagnation(100*pr,t2,534)]
    fixed = [stagnation(100,300,100-vs),stagnation(100*pr,t2,u2)]
    assert abs(fixed[0][0]-fixed[1][0])<1e-9 and fixed[0][1]>fixed[1][1]
    return dict(Ms=ms,Vs_m_s=vs,p2_kPa=100*pr,T2_K=t2,M2_shock=m2,lab_T0_K_p0_kPa=labs,shock_T0_K_p0_kPa=fixed)


def reflected_tail_time(a4,a3,distance,intervals):
    """Centered driver expansion interacting with its rigid-wall reflection.

    Place the wall at x=0 and the diaphragm at x=distance. Use mirror
    symmetry on the left; each crossing inside the interacting fans takes
    one invariant from each parent characteristic. Return time in seconds.
    """
    k = 2/(G-1)
    j4 = k*a4
    increment = 2*k*(a4-a3)/intervals
    def speeds(i,j):
        jm = -j4+i*increment
        jp = j4-j*increment
        u = (jp+jm)/2
        a = (jp-jm)/(2*k)
        return u-a,u+a
    # First outgoing C+ crosses undisturbed straight centered C- rays.
    # dx/dt=u+a and x=distance+(u-a)*t imply the following exact times.
    edge=[]
    for i in range(intervals+1):
        lm,lp = speeds(i,0)
        a = (lp-lm)/2
        t = distance/a4*(a4/a)**((G+1)/(2*(G-1)))
        edge.append((distance+lm*t,t))
    prev=[(-x,t) for x,t in edge]
    for i in range(1,intervals+1):
        row=[edge[i]]
        for j in range(1,intervals+1):
            xm,tm = row[j-1]
            xp,tp = prev[j]
            lm,lp = speeds(i,j)
            # Use mean endpoint speeds to propagate each short segment.
            vm = (lm+speeds(i,j-1)[0])/2
            vp = (lp+speeds(i-1,j)[1])/2
            t = (xp-xm+vm*tm-vp*tp)/(vm-vp)
            row.append((xm+vm*(t-tm),t))
        prev=row
    x,t=prev[-1]
    assert abs(x)<1e-10
    return t


def problem2():
    a4 = 400.0
    q = .5**((G-1)/(2*G))
    a3 = a4*q
    u3 = 2*(a4-a3)/(G-1)
    head, tail = -a4,u3-a3
    ms = sqrt(1+(5-1)*(G+1)/(2*G))
    pr,dr,_ = normal(ms)
    vs = ms*a4
    u2 = vs*(1-1/dr)
    jm = u3-2*a3/(G-1)
    aw = -jm*(G-1)/2
    assert abs(pr-5)<1e-12 and abs((aw/a4)-(2*q-1))<1e-12
    assert u2>u3 and tail<0
    coarse = reflected_tail_time(a4,a3,2,32)
    medium = reflected_tail_time(a4,a3,2,64)
    fine = reflected_tail_time(a4,a3,2,128)
    assert abs(medium-fine)<abs(coarse-medium) and abs(medium-fine)<1e-7
    return dict(a3=a3,u3=u3,M3=u3/a3,head=head,tail=tail,head_dt_dx=1/head,tail_dt_dx=1/tail,
                Ms=ms,Vs=vs,u2=u2,head_wall_s=-2/head,tail_straight_estimate_s=-2/tail,
                reflected_tail_s_for_N32_N64_N128=(coarse,medium,fine),
                aw=aw,aw_a4=aw/a4,pw_p4=(aw/a4)**(2*G/(G-1)),Jplus_wall=-jm)


def problem3():
    m1=4
    d0=radians(20)
    m2=root(lambda m:nu(m)-nu(m1)+d0,1,m1)
    tr=(1+(G-1)*m1*m1/2)/(1+(G-1)*m2*m2/2)
    p2=tr**(G/(G-1))
    p20,m20,b20=shock(m1,d0)
    # The lower wave points into state 2. A clockwise turn from +20°
    # compresses this lower stream; a counterclockwise turn expands it.
    def lower_expansion(d):
        m4=root(lambda m:nu(m)-nu(m2)-(d-d0),m2,10)
        p42=((1+(G-1)*m2*m2/2)/(1+(G-1)*m4*m4/2))**(G/(G-1))
        return p42,m4
    def same_pressure(d):
        return shock(m1,d)[0]-p2*lower_expansion(d)[0]
    d=root(same_pressure,d0,radians(25))
    p3,m3,b=shock(m1,d)
    p42,m4=lower_expansion(d)
    assert p20<p2 and p42<1 and d>d0 and abs(p3-p2*p42)<1e-10
    assert m3>1 and m4>1
    return dict(nu1_deg=degrees(nu(4)),nu2_deg=degrees(nu(m2)),M2=m2,T2_T1=tr,p2_p1=p2,
                single20_p_p1=p20,single20_beta_deg=degrees(b20),slip_deg=degrees(d),common_p_p1=p3,
                coalesced_beta_deg=degrees(b),M3=m3,M4=m4,secondary_turn_deg=degrees(d-d0),
                lower_head_deg=degrees(d0-asin(1/m2)),lower_tail_deg=degrees(d-asin(1/m4)),p4_p2=p42)


def problem4():
    m1=4
    def margin(d):
        _,m2,_=shock(m1,d)
        return turn(m2,peak(m2))-d
    dd=root(margin,radians(15),radians(33))
    def reg(d,limit=False):
        p2,m2,b=shock(m1,d)
        pr,m3,br=shock(m2,d,peak(m2) if limit else None)
        return dict(theta_deg=degrees(d),beta_i_deg=degrees(b),M2=m2,p2_p1=p2,beta_ref_deg=degrees(br),
                    M3=m3,p3_p1=p2*pr,max_return_deg=degrees(turn(m2,peak(m2))))
    pn=normal(m1)[0]
    dn=root(lambda d:reg(d)['p3_p1']-pn,radians(10),dd-1e-7)
    n,det=reg(dn),reg(dd,True)
    assert abs(n['p3_p1']-pn)<1e-9 and abs(margin(dd))<1e-12 and dn<dd
    return {'normal_p_p1':pn,'von_Neumann':n,'detachment':det}


if __name__=='__main__':
    for i,solve in enumerate((problem1,problem2,problem3,problem4),start=1):
        print(f'Problem {i}')
        pprint(solve(),sort_dicts=False)
