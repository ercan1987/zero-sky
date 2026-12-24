import gzip,json,numpy as np
A='/home/claude/figur/npm/ara3d-data-1.4.0/package/assets/'
T={'Uint32Array':np.uint32,'Int32Array':np.int32,'Float32Array':np.float32,'Uint8Array':np.uint8,'Int16Array':np.int16,'Uint16Array':np.uint16,'Int8Array':np.int8}
def pack(f):
    b=gzip.decompress(open(A+f,'rb').read()); n=int.from_bytes(b[4:8],'little'); h=json.loads(b[8:8+n]); o=8+n; o+=(-o)%4 if False else 0
    ges=max(a['offset']+a['length']*np.dtype(T[a['type']]).itemsize for a in h['arrays']); o=len(b)-ges
    R={a['name']:np.frombuffer(b,T[a['type']],a['length'],o+a['offset']) for a in h['arrays']}
    return h['meta'],R
