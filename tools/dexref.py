import struct,sys
d=open(sys.argv[1],'rb').read(); want=sys.argv[2:]
def u(o): return struct.unpack_from('<I',d,o)[0]
def uleb(o):
    r=0;s=0
    while True:
        b=d[o];o+=1;r|=(b&0x7f)<<s;s+=7
        if b<0x80: return r,o
sz,so=u(56),u(60); tz,to=u(64),u(68); mz,mo=u(88),u(92); cz,co=u(96),u(100)
def string(i):
    o=u(so+4*i); _,o=uleb(o); return d[o:d.index(b'\0',o)].decode('utf8','replace')
strs={string(i):i for i in range(sz) if True} if False else None
idx={}
for i in range(sz):
    s=string(i)
    if s in want: idx[i]=s
print('string ids',idx)
def typ(i): return string(u(to+4*i))
def meth(i):
    cls,proto,name=struct.unpack_from('<HHI',d,mo+8*i); return typ(cls)+'->'+string(name)
for c in range(cz):
    cdo=u(co+32*c+24)
    if not cdo: continue
    o=cdo; sf,o=uleb(o); inf,o=uleb(o); dm,o=uleb(o); vm,o=uleb(o)
    for _ in range(sf+inf): _,o=uleb(o); _,o=uleb(o)
    for n in (dm,vm):
        m=0
        for _ in range(n):
            dd,o=uleb(o); m+=dd; _,o=uleb(o); code,o=uleb(o)
            if not code: continue
            ins=u(code+12); p=code+16; end=p+2*ins
            while p<end:
                op=d[p]
                if op==0x1a and struct.unpack_from('<H',d,p+2)[0] in idx: print(idx[struct.unpack_from('<H',d,p+2)[0]],'in',meth(m))
                if op==0x1b and u(p+2) in idx: print(idx[u(p+2)],'in',meth(m))
                p+=2

# --- dump a method ---
import os
target=os.environ.get('DUMP')
if target:
  widths={}
  fmt10={0x00:1,0x01:1,0x04:1,0x07:1,0x0a:1,0x0b:1,0x0c:1,0x0d:1,0x0e:1,0x0f:1,0x10:1,0x11:1,0x12:1,0x21:1,0x27:1,0x28:1}
  def w(op):
    if op in fmt10 or 0xb0<=op<=0xcf or 0x7b<=op<=0x8f: return 1
    if op in (0x02,0x05,0x08,0x13,0x15,0x16,0x19,0x1a,0x1c,0x1f,0x20,0x22,0x23,0x29,0x38,0x39,0x3a,0x3b,0x3c,0x3d) or 0x32<=op<=0x3d or 0x2d<=op<=0x31 or 0x44<=op<=0x6d or 0x90<=op<=0xaf or 0xd0<=op<=0xe2: return 2
    if op in (0x03,0x06,0x09,0x14,0x17,0x1b,0x24,0x25,0x2a,0x2b,0x2c,0x26) or 0x6e<=op<=0x78: return 3
    if op==0x18: return 5
    return 1
  def fld(i):
    cls,typ_,name=struct.unpack_from('<HHI',d,u(80+4)+8*i); return typ(cls)+'.'+string(name)
  for c in range(cz):
    cdo=u(co+32*c+24)
    if not cdo: continue
    o=cdo; sf,o=uleb(o); inf,o=uleb(o); dm,o=uleb(o); vm,o=uleb(o)
    for _ in range(sf+inf): _,o=uleb(o); _,o=uleb(o)
    for n in (dm,vm):
        m=0
        for _ in range(n):
            dd,o=uleb(o); m+=dd; _,o=uleb(o); code,o=uleb(o)
            if not code or meth(m)!=target: continue
            ins=u(code+12); p=code+16; end=p+2*ins; base=p
            while p<end:
                op=d[p]; a=d[p+1]; ww=w(op); extra=''
                if op==0x1a: extra=repr(string(struct.unpack_from('<H',d,p+2)[0]))
                elif op==0x1b: extra=repr(string(u(p+2)))
                elif 0x6e<=op<=0x78: extra=meth(struct.unpack_from('<H',d,p+2)[0])
                elif 0x52<=op<=0x6d: extra=fld(struct.unpack_from('<H',d,p+2)[0])
                elif op in (0x12,): extra='v%d=%d'%(a&15,(a>>4) if a<0x80 else (a>>4)-16)
                elif op in (0x13,): extra='v%d=%d'%(a,struct.unpack_from('<h',d,p+2)[0])
                elif 0x32<=op<=0x3d: extra='-> %+d'%struct.unpack_from('<h',d,p+2)[0]
                elif op in (0x28,): extra='-> %+d'%(struct.unpack('b',bytes([a]))[0])
                print('%04x op=%02x a=%02x %s'%((p-base)//2,op,a,extra))
                if op==0x00 and a in (1,2,3): break
                p+=2*ww
