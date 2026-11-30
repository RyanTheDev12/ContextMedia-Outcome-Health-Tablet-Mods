import struct,sys,zipfile
# usage: arscval.py apk|arsc 0xPPTTEEEE [newval]  -> prints (offset,config-size,value) for every config; patches if newval given
src=sys.argv[1]; rid=int(sys.argv[2],16); new=int(sys.argv[3],0) if len(sys.argv)>3 else None
r=bytearray(zipfile.ZipFile(src).read('resources.arsc') if src.endswith('.apk') else open(src,'rb').read())
tid_w=(rid>>16)&0xff; ei=rid&0xffff
off=12; off+=struct.unpack_from('<I',r,off+4)[0]
hits=[]
while off<len(r):
    t,hs,sz=struct.unpack_from('<HHI',r,off)
    if t==0x200:
        p=off+hs
        while p<off+sz:
            ct,chs,csz=struct.unpack_from('<HHI',r,p)
            if ct==0x201:
                tid,_,_,cnt,es=struct.unpack_from('<BBHII',r,p+8)
                if tid==tid_w and ei<cnt:
                    o=struct.unpack_from('<I',r,p+chs+4*ei)[0]
                    if o!=0xffffffff:
                        e=p+es+o; esz,fl,key=struct.unpack_from('<HHI',r,e)
                        v=e+esz; vsz,_,vt,vd=struct.unpack_from('<HBBI',r,v)
                        hits.append((v+8,vt,vd))
            p+=csz
    off+=sz
for h in hits: print('dataoff=%d type=0x%x data=0x%x'%h)
if new is not None and not src.endswith('.apk'):
    for (o,vt,vd) in hits: struct.pack_into('<I',r,o,new)
    open(src,'wb').write(r); print('patched',len(hits))
