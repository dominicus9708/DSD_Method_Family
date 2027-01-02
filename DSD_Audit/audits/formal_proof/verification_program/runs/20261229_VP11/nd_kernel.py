"""Small explicit natural-deduction checker (pure equality/membership).
Trusted axiom schemas: Empty, Pairing, Union, Extensionality, Classical EM.
No formula evaluation, no theorem-specific shortcuts. Equality elimination
uses capture-rejecting substitution. Eigenvariable checks on both quantifiers.
This is a project-specific kernel, not an externally certified prover.
"""
from collections import Counter
BOT=('bot',)
def eq(x,y):return ('eq',x,y)
def mem(x,y):return ('mem',x,y)
def AND(a,b):return ('and',a,b)
def OR(a,b):return ('or',a,b)
def IMP(a,b):return ('imp',a,b)
def IFF(a,b):return ('iff',a,b)
def ALL(x,a):return ('forall',x,a)
def EX(x,a):return ('exists',x,a)
def NOT(a):return IMP(a,BOT)
def require(p,msg):
    if not p:raise ValueError(msg)
def fv(f):
    tag=f[0]
    if tag in ('eq','mem'):
        require(len(f)==3 and all(isinstance(x,str) and x for x in f[1:]),'invalid term');return set(f[1:])
    if tag=='bot':require(len(f)==1,'bot arity');return set()
    if tag in ('forall','exists'):
        require(len(f)==3 and isinstance(f[1],str),'binder');return fv(f[2])-{f[1]}
    require(tag in ('and','or','imp','iff') and len(f)==3,'invalid binary connective');return fv(f[1])|fv(f[2])
def sub(f,x,y):
    if f[0] in ('eq','mem'):return (f[0],*(y if z==x else z for z in f[1:]))
    if f[0]=='bot':return f
    if f[0] in ('forall','exists'):
        if f[1]==x:return f
        require(f[1]!=y or x not in fv(f[2]),'capture');return (f[0],f[1],sub(f[2],x,y))
    return (f[0],sub(f[1],x,y),sub(f[2],x,y))
def alpha(f,g):
    # Equality modulo bound-variable renaming; free variables remain literal.
    def walk(t,stack):
        tag=t[0]
        if tag in ('eq','mem'):
            def key(x):return ('bound',len(stack)-1-stack.index(x)) if x in stack else ('free',x)
            return (tag,*(key(x) for x in t[1:]))
        if tag=='bot':return t
        if tag in ('forall','exists'):return (tag,walk(t[2],[t[1],*stack]))
        return (tag,walk(t[1],stack),walk(t[2],stack))
    # de Bruijn positions: closest binder index is sufficient (len same on both paths).
    return walk(f,[])==walk(g,[])
def same(a,b):fv(a);fv(b);require(alpha(a,b),'formula mismatch')
def ctxfv(c):return set().union(*(fv(v) for v in c.values())) if c else set()
def add(c,label,f):require(label not in c,'hypothesis label reused');fv(f);return {**c,label:f}

def check(proof,context=None):
    counts=Counter();context={} if context is None else context
    for f in context.values():fv(f)
    def go(p,c):
        out=rule(p,c);fv(out);return out
    def rule(p,c):
        require(isinstance(p,tuple) and len(p)>0,'proof node format')
        tag=p[0];counts[tag]+=1
        if tag=='hyp':require(len(p)==2 and p[1] in c,'unknown assumption');return c[p[1]]
        if tag=='eq_refl':return eq(p[1],p[1])
        if tag=='imp_i':_,l,a,q=p;return IMP(a,go(q,add(c,l,a)))
        if tag=='imp_e':_,q,r=p;x=go(q,c);require(x[0]=='imp','not implication');same(x[1],go(r,c));return x[2]
        if tag=='iff_i':_,q,r=p;x=go(q,c);y=go(r,c);require(x[0]==y[0]=='imp','iff introduction');same(x[1],y[2]);same(x[2],y[1]);return IFF(x[1],x[2])
        if tag=='iff_e':_,q,j=p;x=go(q,c);require(x[0]=='iff' and j in (0,1),'iff elimination');return IMP(x[1+j],x[2-j])
        if tag=='and_i':_,q,r=p;return AND(go(q,c),go(r,c))
        if tag=='and_e':_,q,j=p;x=go(q,c);require(x[0]=='and' and j in (0,1),'and elimination');return x[1+j]
        if tag=='or_i':_,q,other,j=p;x=go(q,c);fv(other);require(j in (0,1),'or direction');return OR(x,other) if j==0 else OR(other,x)
        if tag=='or_e':
            _,q,l,r,m,s=p;x=go(q,c);require(x[0]=='or','not disjunction');a=go(r,add(c,l,x[1]));b=go(s,add(c,m,x[2]));same(a,b);return a
        if tag=='bot_e':_,q,a=p;same(go(q,c),BOT);fv(a);return a
        if tag=='em':_,a=p;fv(a);return OR(a,NOT(a))
        if tag=='all_i':_,x,q=p;require(x not in ctxfv(c),'forall eigenvariable escapes assumption');return ALL(x,go(q,c))
        if tag=='all_e':_,q,x=p;a=go(q,c);require(a[0]=='forall','not universal');return sub(a[2],a[1],x)
        if tag=='ex_i':_,v,a,w,q=p;fv(EX(v,a));same(sub(a,v,w),go(q,c));return EX(v,a)
        if tag=='ex_e':
            _,q,v,l,r=p;a=go(q,c);require(a[0]=='exists','not existential');require(v not in ctxfv(c)|fv(a),'exists eigenvariable not fresh');b=go(r,add(c,l,sub(a[2],a[1],v)));require(v not in fv(b),'exists eigenvariable escapes conclusion');return b
        if tag=='eq_subst':
            _,q,h,template,r,direction=p;a=go(q,c);require(a[0]=='eq' and direction in (0,1),'bad equality elimination');fv(template);same(sub(template,h,a[1+direction]),go(r,c));return sub(template,h,a[2-direction])
        if tag=='ext':
            _,x,y,q=p;a=go(q,c);require(a[0]=='forall' and a[1] not in (x,y),'extensionality premise');same(a[2],IFF(mem(a[1],x),mem(a[1],y)));return eq(x,y)
        if tag=='empty':
            _,e,t=p;require(e!=t,'ax empty variable collision');return EX(e,ALL(t,IFF(mem(t,e),BOT)))
        if tag=='pairing':
            _,a,b,s,t=p;require(s!=t and s not in (a,b) and t not in (a,b),'ax pairing variable capture');return EX(s,ALL(t,IFF(mem(t,s),OR(eq(t,a),eq(t,b)))))
        if tag=='union':
            _,a,u,x,z=p;require(len({a,u,x,z})==4,'ax union variable capture');return EX(u,ALL(x,IFF(mem(x,u),EX(z,AND(mem(z,a),mem(x,z))))))
        raise ValueError('unknown rule: '+str(tag))
    result=go(proof,context);fv(result);return result,dict(sorted(counts.items()))

# Proof constructors (do not validate). Any generated tree can be checked separately.
H=lambda l:('hyp',l)
Refl=lambda x:('eq_refl',x)
II=lambda l,a,q:('imp_i',l,a,q)
IE=lambda q,r:('imp_e',q,r)
FI=lambda q,r:('iff_i',q,r)
FE=lambda q,j:('iff_e',q,j)
AI=lambda q,r:('and_i',q,r)
AE=lambda q,j:('and_e',q,j)
OI=lambda q,a,j:('or_i',q,a,j)
OE=lambda q,l,r,m,s:('or_e',q,l,r,m,s)
BE=lambda q,a:('bot_e',q,a)
EM=lambda a:('em',a)
UI=lambda x,q:('all_i',x,q)
UE=lambda q,x:('all_e',q,x)
EI=lambda v,a,w,q:('ex_i',v,a,w,q)
EE=lambda q,v,l,r:('ex_e',q,v,l,r)
ES=lambda q,h,t,r,j=0:('eq_subst',q,h,t,r,j)
EXT=lambda a,b,q:('ext',a,b,q)
PAIR=lambda a,b,s,t:('pairing',a,b,s,t)
UNION=lambda a,u,x,z:('union',a,u,x,z)

# Prove generic finite adjunction from Pairing and Union.
def adjacent_proof():
    a,b,s,r,u,x,t='a','b','s','r','u','x','t';hole='hole'
    sx=lambda z: UE(H('singleton'),z)
    rp=lambda z: UE(H('pair'),z)
    un=lambda z: UE(H('union'),z)
    ux=mem(x,u);choice=OR(mem(x,a),eq(x,b));witness=lambda k:AND(mem(k,r),mem(x,k))
    # ∃t∈r, x∈t -> x∈a or x=b by case distinction on the two members of r.
    xt=AE(H('union_witness'),1);tr=AE(H('union_witness'),0)
    left=OI(ES(H('ta'),hole,mem(x,hole),xt),eq(x,b),0)
    xs=ES(H('ts'),hole,mem(x,hole),xt)
    xb=OE(IE(FE(sx(x),0),xs),'xb1',H('xb1'),'xb2',H('xb2'))
    right=OI(xb,mem(x,a),1)
    forward=II('ux',ux,EE(IE(FE(un(x),0),H('ux')),t,'union_witness',OE(IE(FE(rp(t),0),tr),'ta',left,'ts',right)))
    # Conversely choose a or s as the union witness.
    ar=IE(FE(rp(a),1),OI(Refl(a),eq(a,s),0));sr=IE(FE(rp(s),1),OI(Refl(s),eq(s,a),1))
    # pair(s) right branch is a=s? For membership s in {a,s}, left formula s=a, right s=s.
    aW=EI('z',witness('z'),a,AI(ar,H('xa')))
    xs2=IE(FE(sx(x),1),OI(H('xb'),eq(x,b),0));sW=EI('z',witness('z'),s,AI(sr,xs2))
    backward=II('choice',choice,OE(H('choice'),'xa',IE(FE(un(x),1),aW),'xb',IE(FE(un(x),1),sW)))
    result=EI('c',ALL(x,IFF(mem(x,'c'),choice)),u,UI(x,FI(forward,backward)))
    proof=UI(a,UI(b,EE(PAIR(b,b,'s0','q0'),s,'singleton',EE(PAIR(a,s,'r0','q1'),r,'pair',EE(UNION(r,'u0','q2','q3'),u,'union',result)))))
    return proof,ALL(a,ALL(b,EX('c',ALL(x,IFF(mem(x,'c'),choice)))))

# From the three diagram definitions, prove that the two listed family members
# are ALL subsets of the singleton, with arbitrary set variable S.
def singleton_proof(e,c,C,B):
    X='S_any'; y='Y_any';h='hole';q='q';
    D=lambda x:ALL(q,IFF(mem(q,x),BOT if x==e else eq(q,c) if x==C else OR(eq(q,e),eq(q,C))))
    ctx={'emptyD':D(e),'singleD':D(C),'familyD':D(B)}
    empt=lambda x:UE(H('emptyD'),x);single=lambda x:UE(H('singleD'),x);family=lambda x:UE(H('familyD'),x)
    subX=ALL(y,IMP(mem(y,X),mem(y,C)));inB=mem(X,B);inS=mem(c,X)
    # c∈S, hence C⊆S; S=C by extensionality.
    sxC=UE(H('subset'),y)
    CxS=II('yc',mem(y,C),ES(IE(FE(single(y),0),H('yc')),h,mem(h,X),H('yes'),1))
    eqXC=EXT(X,C,UI(y,FI(sxC,CxS)))
    yes=IE(FE(family(X),1),OI(eqXC,eq(X,e),1))
    # c∉S, so S is empty by extensionality.
    yC=IE(UE(H('subset'),y),H('ys'));yc=IE(FE(single(y),0),yC);cs=ES(yc,h,mem(h,X),H('ys'))
    Sempty=II('ys',mem(y,X),BE(IE(H('no'),cs),mem(y,e)))
    emptyS=II('ye',mem(y,e),BE(IE(FE(empt(y),0),H('ye')),mem(y,X)))
    eqXE=EXT(X,e,UI(y,FI(Sempty,emptyS)))
    no=IE(FE(family(X),1),OI(eqXE,eq(X,C),0))
    forward=II('subset',subX,OE(EM(inS),'yes',yes,'no',no))
    # membership in enumerated family implies equality to e or C, hence subset.
    emptySubset=UI(y,II('in_e',mem(y,e),BE(IE(FE(empt(y),0),H('in_e')),mem(y,C))))
    selfSubset=UI(y,II('in_C',mem(y,C),H('in_C')))
    back=II('family_member',inB,OE(IE(FE(family(X),0),H('family_member')),'se',ES(H('se'),h,ALL(y,IMP(mem(y,h),mem(y,C))),emptySubset,1),'sc',ES(H('sc'),h,ALL(y,IMP(mem(y,h),mem(y,C))),selfSubset,1)))
    return UI(X,FI(forward,back)),ALL(X,IFF(subX,inB)),ctx
