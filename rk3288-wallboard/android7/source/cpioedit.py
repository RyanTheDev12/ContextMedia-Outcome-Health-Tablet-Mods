import sys
# usage: cpioedit.py in.cpio out.cpio name=file [name=file ...]   (newc format; replaces contents, keeps metadata)
src,dst=sys.argv[1],sys.argv[2]
repl={}
for a in sys.argv[3:]:
    n,f=a.split('=',1); repl[n]=open(f,'rb').read()
d=open(src,'rb').read(); p=0; out=bytearray(); done=set()
pad=lambda x:(4-x%4)%4
while True:
    h=d[p:p+110]; assert h[:6]==b'070701',h[:6]
    f=[int(h[6+8*i:14+8*i],16) for i in range(13)]
    nsz=f[11]; fsz=f[6]
    name=d[p+110:p+110+nsz-1].decode()
    q=p+110+nsz; q+=pad(q)
    data=d[q:q+fsz]; q+=fsz; q+=pad(q)
    if name in repl:
        data=repl[name]; f[6]=len(data); done.add(name)
    hdr=b'070701'+b''.join(b'%08X'%v for v in f)
    ent=hdr+name.encode()+b'\0'; ent+=b'\0'*pad(len(ent)); ent+=data; ent+=b'\0'*pad(len(data))
    out+=ent; p=q
    if name=='TRAILER!!!': break
out+=b'\0'*((512-len(out)%512)%512)
open(dst,'wb').write(out)
missing=set(repl)-done
print('replaced',sorted(done),'MISSING',sorted(missing))
