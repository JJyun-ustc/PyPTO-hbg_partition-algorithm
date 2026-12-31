"""Emit only a revalidated, address-free structural prefix, per admitted family.
Example: python -B code/v3/prefix_literal.py ZW2 map_directory output_header
"""
import hashlib,sys,struct
from pathlib import Path

def render(label,read):
    phases={'ZP0':[(277,29048)],'ZW2':[(8,904),(309,32136),(289,30032)]}[label]
    head=['// SPDX-License-Identifier: Apache-2.0',
          '// Derived by code/v3/prefix_literal.py. The function key and all tensor records are excluded.',
          '#pragma once','#include <cstdint>','namespace hbg_exact {',
          'struct Ref { int n; uint32_t bytes; const char *data; };']
    idx=[]
    for phase,(n,end) in enumerate(phases):
        raw=read(label,phase)
        z=struct.unpack_from('<2Q21I',raw)
        assert z[0]==0 and z[1]==0 and z[2]==len(raw) and z[3]==n and z[19]==end
        assert z[12]==104 and end==z[18]+80*n
        b=raw[8:end]
        name='data'+str(n)
        head+=['// SHA256 '+hashlib.sha256(b).hexdigest(),
               'alignas(64) inline constexpr char '+name+'[]=']
        for j in range(0,len(b),32):
            head.append('    "'+''.join('\\x%02x'%v for v in b[j:j+32])+'"')
        head[-1]+=';'
        idx.append('    {'+str(n)+',sizeof('+name+')-1,'+name+'},')
    head+=['inline constexpr Ref refs[]={',*idx,'};','}  // namespace hbg_exact']
    return ('\n'.join(head)+'\n').encode()

if __name__=='__main__':
    label,root,header=sys.argv[1:]
    def read(l,i):return (Path(root)/(l+'_'+str(i)+'_descriptor.bin')).read_bytes()
    target=Path(header)
    target.parent.mkdir(parents=True,exist_ok=True)
    target.write_bytes(render(label,read))
