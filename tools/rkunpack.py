#!/usr/bin/env python3
"""Unpack Rockchip RKFW/RKAF update images and KRNL-wrapped images. Read-only on input."""
import struct, sys, os, zlib
def u32(b,o): return struct.unpack_from('<I',b,o)[0]
def cstr(b): return b.split(b'\0',1)[0].decode('latin1')
def unpack_rkaf(f, base, outdir):
    f.seek(base); h=f.read(0x8c+16*0x70)
    assert h[:4]==b'RKAF', 'not RKAF'
    n=u32(h,0x88)
    print('RKAF model=%s id=%s mfr=%s parts=%d'%(cstr(h[8:0x2a]),cstr(h[0x2a:0x48]),cstr(h[0x48:0x80]),n))
    for i in range(n):
        p=h[0x8c+i*0x70:0x8c+(i+1)*0x70]
        name,fn=cstr(p[:32]),cstr(p[32:92]); pos,addr,size=u32(p,96),u32(p,100),u32(p,108)
        print('  %-12s %-28s pos=0x%08x nand=0x%08x size=%d'%(name,fn,pos,addr,size))
        if not fn or fn=='SELF' or size==0: continue
        safe=os.path.normpath(fn.replace('\\','/')).lstrip('./').replace('../','')
        dst=os.path.join(outdir,safe); os.makedirs(os.path.dirname(dst) or outdir,exist_ok=True)
        f.seek(base+pos); left=size
        with open(dst,'wb') as o:
            while left: c=f.read(min(left,1<<22)); o.write(c); left-=len(c)
def main(src,outdir):
    os.makedirs(outdir,exist_ok=True)
    with open(src,'rb') as f:
        m=f.read(4)
        if m==b'RKFW':
            f.seek(0); h=f.read(0x66)
            lo,ls,io,isz=u32(h,0x19),u32(h,0x1d),u32(h,0x21),u32(h,0x25)
            print('RKFW loader@0x%x (%d) image@0x%x (%d)'%(lo,ls,io,isz))
            f.seek(lo); open(os.path.join(outdir,'loader.bin'),'wb').write(f.read(ls))
            unpack_rkaf(f,io,outdir)
        elif m==b'RKAF': unpack_rkaf(f,0,outdir)
        elif m==b'KRNL':
            sz=u32(f.read(4),0); d=f.read(sz)
            open(os.path.join(outdir,os.path.basename(src)+'.raw'),'wb').write(d); print('KRNL payload',sz)
        else: print('unknown magic',m)
if __name__=='__main__': main(sys.argv[1],sys.argv[2])
