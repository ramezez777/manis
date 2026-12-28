"""Заливка дыр кусочками той же картины (многомасштабный поиск похожих фрагментов)."""
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree
from scipy.ndimage import distance_transform_edt, binary_dilation, minimum_filter

def _patches(a, ys, xs, r):
    return np.stack([a[ys+dy, xs+dx] for dy in range(-r, r+1) for dx in range(-r, r+1)], 1).reshape(len(ys), -1)

def fill(im, hole, source=None, levels=4, iters=6, r=3, limit=60000, seed=1):
    """im - RGB, hole - маска L (белое заменить), source - маска L, откуда можно брать."""
    rng = np.random.default_rng(seed)
    full = np.asarray(im.convert("RGB")).astype(np.float32)
    H = np.asarray(hole) > 100
    S = np.ones_like(H) if source is None else np.asarray(source) > 100
    cur = None
    for lv in range(levels-1, -1, -1):
        k = 2**lv
        size = (im.width//k, im.height//k)
        a = np.asarray(im.convert("RGB").resize(size, Image.BOX)).astype(np.float32).copy()
        h = np.asarray(Image.fromarray((H*255).astype(np.uint8)).resize(size, Image.BOX)) > 8
        s = np.asarray(Image.fromarray((S*255).astype(np.uint8)).resize(size, Image.BOX)) > 250
        if cur is None:
            idx = distance_transform_edt(h, return_distances=False, return_indices=True)
            a[h] = a[idx[0][h], idx[1][h]]
        else:
            up = np.asarray(Image.fromarray(np.clip(cur, 0, 255).astype(np.uint8)).resize(size, Image.BICUBIC)).astype(np.float32)
            a[h] = up[h]
        ok = s & ~binary_dilation(h, iterations=r+1)
        ok[:r] = ok[-r:] = False; ok[:, :r] = ok[:, -r:] = False
        sy, sx = np.nonzero(ok)
        if len(sy) > limit:
            p = rng.choice(len(sy), limit, replace=False); sy, sx = sy[p], sx[p]
        area = binary_dilation(h, iterations=r)
        area[:r] = area[-r:] = False; area[:, :r] = area[:, -r:] = False
        ty, tx = np.nonzero(area)
        src = _patches(a, sy, sx, r)
        mean = src.mean(0)
        c = np.cov((src[rng.choice(len(src), min(8000, len(src)), replace=False)]-mean).T)
        w, v = np.linalg.eigh(c); basis = v[:, -14:]
        tree = cKDTree((src-mean) @ basis)
        n = iters if lv else 2
        for it in range(n):
            q = _patches(a, ty, tx, r)
            d, j = tree.query((q-mean) @ basis, workers=-1, eps=0.3)
            wgt = np.exp(-(d/(np.median(d)+1e-3))**2)+1e-4
            acc = np.zeros_like(a); den = np.zeros(a.shape[:2], np.float32)
            last = it == n-1
            rr = 0 if last else (r if lv > 1 else 1)
            for dy in range(-rr, rr+1):
                for dx in range(-rr, rr+1):
                    np.add.at(acc, (ty+dy, tx+dx), a[sy[j]+dy, sx[j]+dx]*wgt[:, None])
                    np.add.at(den, (ty+dy, tx+dx), wgt)
            m = h & (den > 0)
            a[m] = acc[m]/den[m][:, None]
        cur = a
    full[H] = cur[H]
    return Image.fromarray(np.clip(full, 0, 255).astype(np.uint8))
