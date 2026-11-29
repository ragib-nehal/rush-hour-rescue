"""Find native pixel grid by edge alignment (comb filter), then sample cell centers.
usage: depixel2.py in.png out.png kmin kmax"""
import sys
import numpy as np
from PIL import Image

def edge_profile(a, axis):
    f = a.astype(np.int32)
    d = np.abs(np.diff(f, axis=axis)).sum(axis=2)  # color change between neighbours
    return d.sum(axis=1 - axis).astype(float)       # per boundary position

def comb_fit(profile, kmin, kmax):
    L = len(profile)
    base = profile.mean() + 1e-9
    results = []
    for k in np.arange(kmin, kmax, 0.02):
        best = (0, 0)
        for off in np.arange(0, k, 0.25):
            pos = off + np.arange(0, (L - off) / k) * k
            p = np.round(pos).astype(int)
            p = p[(p >= 1) & (p < L - 1)]
            if len(p) < 4: continue
            s = np.maximum(np.maximum(profile[p], profile[p - 1]), profile[p + 1]).mean() / base
            if s > best[0]: best = (s, off)
        results.append((k, best[0], best[1]))
    top = max(r[1] for r in results)
    # smallest k whose score is near the top (avoids picking 2x, 3x multiples)
    for k, s, off in results:
        if s >= 0.93 * top:
            return k, off + 0.5, s / top  # edge sits between pixels; cell starts after it

def main():
    src, dst, kmin, kmax = sys.argv[1], sys.argv[2], float(sys.argv[3]), float(sys.argv[4])
    a = np.asarray(Image.open(src).convert('RGBA'))
    al = a[..., 3]
    ys, xs = np.nonzero(al > 16)
    if len(xs) and al.min() < 16:
        a = a[max(ys.min() - 2, 0):ys.max() + 3, max(xs.min() - 2, 0):xs.max() + 3]
    H, W = a.shape[:2]
    kx, ox, qx = comb_fit(edge_profile(a, 1), kmin, kmax)
    ky, oy, qy = comb_fit(edge_profile(a, 0), kmin, kmax)
    ox %= kx; oy %= ky
    nx = int(np.ceil((W - ox) / kx)) + 1; ny = int(np.ceil((H - oy) / ky)) + 1
    xs_c = np.round(ox - kx + (np.arange(nx) + 0.5) * kx).astype(int)
    ys_c = np.round(oy - ky + (np.arange(ny) + 0.5) * ky).astype(int)
    xs_c = xs_c[(xs_c >= 0) & (xs_c < W)]; ys_c = ys_c[(ys_c >= 0) & (ys_c < H)]
    out = a[ys_c][:, xs_c].copy()
    out[..., 3] = np.where(out[..., 3] >= 128, 255, 0)
    out[out[..., 3] == 0] = 0
    ys, xs = np.nonzero(out[..., 3])
    if len(xs) and out[..., 3].min() == 0:
        out = out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    Image.fromarray(out, 'RGBA').save(dst)
    print(f"{src.split('/')[-1]:20s} kx={kx:.2f} ky={ky:.2f} conf={qx:.2f}/{qy:.2f} -> {out.shape[1]}x{out.shape[0]}")

main()
