import struct,sys,zipfile
def strs(d,off):
    hs,sz=struct.unpack_from('<HI',d,off+2);n,ns,fl,so,sso=struct.unpack_from('<IIIII',d,off+8)
    u8=fl&0x100;offs=struct.unpack_from('<%dI'%n,d,off+hs);base=off+so;out=[]
    for o in offs:
        p=base+o
        if u8:
            l=d[p];p+=1
            if l&0x80:p+=1
            l=d[p];p+=1
            if l&0x80:l=((l&0x7f)<<8)|d[p];p+=1
            out.append(d[p:p+l].decode('utf8','replace'))
        else:
            l=struct.unpack_from('<H',d,p)[0];p+=2
            if l&0x8000:l=((l&0x7fff)<<16)|struct.unpack_from('<H',d,p)[0];p+=2
            out.append(d[p:p+2*l].decode('utf16','replace'))
    return out
def dump(d):
    off=8;S=[];depth=0
    while off<len(d):
        t,hs,sz=struct.unpack_from('<HHI',d,off)
        if t==1:S=strs(d,off)
        elif t==0x102:
            ns,name,ast,asz,ac=struct.unpack_from('<IIHHH',d,off+16+4)[0:5] if False else (None,)+struct.unpack_from('<IHHH',d,off+20)
            name,ast,asz,ac=struct.unpack_from('<IHHH',d,off+20)
            a=[];p=off+16+20
            for i in range(ac):
                ans,an,araw,vs,_,vt,vd=struct.unpack_from('<IIIHBBI',d,p);p+=20
                v=S[araw] if araw!=0xffffffff else ('@%08x'%vd if vt==1 else ('%d'%vd if vt in(16,17,18) else '0x%x/%d'%(vd,vt)))
                a.append('%s=%s'%(S[an],v))
            print('  '*depth+'<'+S[name]+' '+' '.join(a));depth+=1
        elif t==0x103:depth-=1
        off+=sz
if __name__=="__main__":
  z=zipfile.ZipFile(sys.argv[1])
  for n in sys.argv[2:]:
      print("=====",n);dump(z.read(n))
