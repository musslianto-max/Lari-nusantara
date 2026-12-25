import json,math
import numpy as np
D=json.load(open('/home/claude/lari-nusantara/peta/pasarturi.json'));la,lo=D['pusat'];K=111320.;C=math.cos(math.radians(la))
xy=lambda p:((p[1]-lo)*K*C,(p[0]-la)*K)
def bangun_rute():
    W={x['id']:[xy(p) for p in x['g']] for x in D['garis']}
    # jalur 2 -> arah barat: rangkai ruas asli
    a=W[422548601][::-1]
    pts=a[:]
    pts+=[ (-200,-176)]
    for i in (1336858982,): pts+=W[i][:1]
    pts+=W[1580417114][-1:]+W[1336811299][-1:]+W[1336811317][-1:]+W[455637907][1:]+W[467871067][-1:]+W[422548609][1:]
    q=[pts[0]]
    for p in pts[1:]:
        if math.dist(p,q[-1])>3:q.append(p)
    return np.array(q)
