#!/usr/bin/env python3
"""Unpack/repack Android boot images (v0 header). unpack <img> <dir> | pack <dir> <img>"""
import struct,sys,os,json
def pg(n,p): return (n+p-1)//p*p
def unpack(img,d):
    b=open(img,'rb').read(); assert b[:8]==b'ANDROID!'
    ks,ka,rs,ra,ss,sa,ta,ps=struct.unpack_from('<8I',b,8)
    name=b[48:64].split(b'\0')[0].decode(); cmd=b[64:576].split(b'\0')[0].decode()
    os.makedirs(d,exist_ok=True); o=ps
    open(d+'/kernel','wb').write(b[o:o+ks]); o+=pg(ks,ps)
    open(d+'/ramdisk','wb').write(b[o:o+rs]); o+=pg(rs,ps)
    if ss: open(d+'/second','wb').write(b[o:o+ss])
    json.dump(dict(kaddr=ka,raddr=ra,saddr=sa,taddr=ta,page=ps,name=name,cmdline=cmd),open(d+'/hdr.json','w'),indent=1)
    print('kernel',ks,'ramdisk',rs,'second',ss,'page',ps,'cmdline',repr(cmd))
def pack(d,img):
    import hashlib
    h=json.load(open(d+'/hdr.json')); ps=h['page']
    k=open(d+'/kernel','rb').read() if os.path.exists(d+'/kernel') else b''
    r=open(d+'/ramdisk','rb').read(); s=open(d+'/second','rb').read() if os.path.exists(d+'/second') else b''
    sha=hashlib.sha1(); [ (sha.update(x),sha.update(struct.pack('<I',len(x)))) for x in (k,r,s)]
    hdr=b'ANDROID!'+struct.pack('<8I',len(k),h['kaddr'],len(r),h['raddr'],len(s),h['saddr'],h['taddr'],ps)
    hdr+=struct.pack('<2I',0,0)+h['name'].encode().ljust(16,b'\0')+h['cmdline'].encode().ljust(512,b'\0')+sha.digest().ljust(32,b'\0')
    out=hdr.ljust(ps,b'\0')
    for x in (k,r,s):
        if x: out+=x.ljust(pg(len(x),ps),b'\0')
    open(img,'wb').write(out); print('wrote',img,len(out))
if __name__=='__main__': (unpack if sys.argv[1]=='unpack' else pack)(sys.argv[2],sys.argv[3])
