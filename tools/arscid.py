import struct,sys,zipfile
sys.path.insert(0,sys.path[0]); from axml import strs
r=zipfile.ZipFile(sys.argv[1]).read('resources.arsc'); want=set(sys.argv[2:])
off=12; off+=struct.unpack_from('<I',r,off+4)[0]  # skip global string pool
while off<len(r):
    t,hs,sz=struct.unpack_from('<HHI',r,off)
    if t==0x200:
        pid=struct.unpack_from('<I',r,off+8)[0]; ts,_,ks=struct.unpack_from("<III",r,off+8+4+256)
        T=strs(r,off+ts);K=strs(r,off+ks);p=off+hs
        while p<off+sz:
            ct,chs,csz=struct.unpack_from('<HHI',r,p)
            if ct==0x201:
                tid,_,_,cnt,es=struct.unpack_from('<BBHII',r,p+8); eo=struct.unpack_from('<%dI'%cnt,r,p+chs)
                for i,o in enumerate(eo):
                    if o==0xffffffff: continue
                    k=struct.unpack_from('<I',r,p+es+o+4)[0]
                    n=T[tid-1]+'/'+K[k]
                    if n in want: print(n,hex((pid<<24)|(tid<<16)|i)); want.discard(n)
            p+=csz
    off+=sz
