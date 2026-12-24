"""build.py [set ...]   writes build/<set>/<name>.png (large) and <name>@s.png (the drawing used at 32 points and below)"""
import sys,os,time
from concurrent.futures import ProcessPoolExecutor
def one(a):
    import skia; from sets import ALL; from lib import OUT
    n,z=a; t=time.time(); os.makedirs(OUT+n,exist_ok=True)
    for k,im in ALL[n](z).items(): im.save(OUT+n+'/'+k+('@s' if z>1 else '')+'.png',skia.kPNG)
    return n,z,round(time.time()-t,1)
if __name__=='__main__':
    from sets import ALL
    J=[(n,z) for n in (sys.argv[1:] or ALL) for z in(1.,1.28)]
    with ProcessPoolExecutor(7) as ex:
        fs=[(j,ex.submit(one,j)) for j in J]
        for j,f in fs:
            try: print(*f.result(),flush=True)
            except Exception as e: print('FAILED',j,repr(e)[:300],flush=True)
