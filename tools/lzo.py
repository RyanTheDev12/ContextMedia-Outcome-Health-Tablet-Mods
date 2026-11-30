import sys,struct,ctypes
L=ctypes.CDLL('liblzo2.so.2'); L.__lzo_init_v2(1,-1,-1,-1,-1,-1,-1,-1,-1,-1)
def lzo1x(blk,ul):
    out=ctypes.create_string_buffer(ul); n=ctypes.c_ulong(ul)
    r=L.lzo1x_decompress_safe(blk,ctypes.c_ulong(len(blk)),out,ctypes.byref(n),None)
    assert r==0,r; return out.raw[:n.value]
def lzop(buf):
    p=9; ver,lib,need=struct.unpack('>HHH',buf[p:p+6]); p+=6; p+=1
    if ver>=0x0940: p+=1
    flags=struct.unpack('>I',buf[p:p+4])[0]; p+=4
    if flags&0x800: p+=4
    p+=12; nl=buf[p]; p+=1+nl+4
    out=bytearray()
    while True:
        ul=struct.unpack('>I',buf[p:p+4])[0]; p+=4
        if ul==0: break
        cl=struct.unpack('>I',buf[p:p+4])[0]; p+=4
        if flags&1: p+=4
        if flags&0x200: p+=4
        if cl!=ul:
            if flags&2: p+=4
            if flags&0x400: p+=4
        blk=buf[p:p+cl]; p+=cl
        out+= blk if cl==ul else lzo1x(blk,ul)
    return bytes(out)
b=open(sys.argv[1],'rb').read(); i=b.rfind(b'\x89LZO\x00\r\n\x1a\n')
open(sys.argv[2],'wb').write(lzop(b[i:]))
