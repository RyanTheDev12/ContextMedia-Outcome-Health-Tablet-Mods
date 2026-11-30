import struct,sys
d=open(sys.argv[1],'rb').read()
magic,tot,off_st,off_str,off_rsv,ver,lcv,boot,szstr,szst=struct.unpack_from('>10I',d,0)
strs=d[off_str:off_str+szstr]
def sname(o): return strs[o:strs.index(b'\0',o)].decode()
p=off_st; depth=0; out=[]
def fmt(name,v):
    if not v: return ''
    if all(32<=c<127 or c==0 for c in v) and v[-1]==0 and v[0]!=0:
        return ' = ' + ', '.join('"%s"'%s.decode() for s in v[:-1].split(b'\0'))
    if len(v)%4==0: return ' = <' + ' '.join('0x%x'%x for x in struct.unpack('>%dI'%(len(v)//4),v)) + '>'
    return ' = [' + v.hex() + ']'
while True:
    tok=struct.unpack_from('>I',d,p)[0]; p+=4
    if tok==1:
        e=d.index(b'\0',p); name=d[p:e].decode(); p=(e+4)&~3
        out.append('  '*depth+(name or '/')+' {'); depth+=1
    elif tok==2: depth-=1; out.append('  '*depth+'};')
    elif tok==3:
        ln,no=struct.unpack_from('>II',d,p); p+=8; v=d[p:p+ln]; p=(p+ln+3)&~3
        out.append('  '*depth+sname(no)+fmt(sname(no),v)+';')
    elif tok==4: continue
    elif tok==9: break
open(sys.argv[2],'w').write('\n'.join(out))
