#!/usr/bin/env python3
"""Rockchip KRNL wrapper: rkcrc.py wrap <payload> <out> | verify <krnl.img>"""
import struct,sys
T=[]
for i in range(256):
    c=i<<24
    for _ in range(8): c=((c<<1)^0x04C10DB7) if c&0x80000000 else (c<<1)
    T.append(c&0xffffffff)
def rkcrc(data,crc=0):
    for b in data: crc=((crc<<8)&0xffffffff)^T[((crc>>24)^b)&0xff]
    return crc
if sys.argv[1]=='verify':
    b=open(sys.argv[2],'rb').read(); assert b[:4]==b'KRNL'; n=struct.unpack_from('<I',b,4)[0]
    stored=struct.unpack_from('<I',b,8+n)[0]; calc=rkcrc(b[8:8+n]); print('size',n,'stored',hex(stored),'calc',hex(calc),'OK' if stored==calc else 'MISMATCH')
else:
    d=open(sys.argv[2],'rb').read(); open(sys.argv[3],'wb').write(b'KRNL'+struct.pack('<I',len(d))+d+struct.pack('<I',rkcrc(d))); print('wrote',sys.argv[3],len(d)+12)
