import struct,sys
src,dst=sys.argv[1],sys.argv[2]
f=open(src,'rb'); h=f.read(28)
magic,maj,mnr,fhs,chs,bs,tb,tc,_=struct.unpack('<IHHHHIIII',h); assert magic==0xed26ff3a
f.seek(fhs); o=open(dst,'wb'); o.truncate(tb*bs); pos=0
for i in range(tc):
    ct,_,csz,tsz=struct.unpack('<HHII',f.read(chs)); f.seek(chs-12,1) if chs>12 else None
    n=tsz-chs
    if ct==0xCAC1:
        o.seek(pos*bs); left=n
        while left: d=f.read(min(left,1<<22)); o.write(d); left-=len(d)
    elif ct==0xCAC2:
        fill=f.read(4)
        if fill!=b'\0\0\0\0':
            o.seek(pos*bs); o.write(fill*(csz*bs//4))
    elif ct==0xCAC3: pass
    elif ct==0xCAC4: f.read(4)
    pos+=csz
o.close(); print('blocks',pos,'of',tb)
