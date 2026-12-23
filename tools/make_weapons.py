#!/usr/bin/env python3
"""Builds ASHFALL's weapons, cartridges and their textures (numpy + PIL only).
Weapon space: -Z = muzzle, +Y = up, +X = right, origin = centre of the trigger-hand grip, metres."""
import json, math, os, struct
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game")

# ------------------------------------------------------------------ mesh helpers
def V(*a): return np.array(a, float)

def ear_clip(p):
    idx = list(range(len(p))); tris = []
    def cross(o, a, b): return (a[0]-o[0])*(b[1]-o[1]) - (a[1]-o[1])*(b[0]-o[0])
    area = sum(p[i][0]*p[(i+1) % len(p)][1] - p[(i+1) % len(p)][0]*p[i][1] for i in range(len(p)))
    s = 1 if area > 0 else -1
    guard = 0
    while len(idx) > 3 and guard < 10000:
        guard += 1
        for k in range(len(idx)):
            i, j, l = idx[k-1], idx[k], idx[(k+1) % len(idx)]
            if cross(p[i], p[j], p[l])*s <= 1e-12: continue
            if any(m not in (i, j, l) and all(cross(p[a], p[b], p[m])*s >= -1e-12 for a, b in ((i, j), (j, l), (l, i))) for m in idx): continue
            tris.append((i, j, l)); idx.pop(k); break
    if len(idx) == 3: tris.append(tuple(idx))
    return tris

def inset(p, c):
    n = len(p)
    area = sum(p[i][0]*p[(i+1) % n][1] - p[(i+1) % n][0]*p[i][1] for i in range(n))
    s = 1 if area > 0 else -1
    out = []
    for i in range(n):
        a, b, d = np.array(p[i-1]), np.array(p[i]), np.array(p[(i+1) % n])
        e1 = (b-a)/np.linalg.norm(b-a); e2 = (d-b)/np.linalg.norm(d-b)
        n1 = np.array([-e1[1], e1[0]])*s; n2 = np.array([-e2[1], e2[0]])*s
        m = n1+n2; m /= max(1+float(n1.dot(n2)), 0.35)
        out.append(b+m*c)
    return out

class Part:
    def __init__(self): self.g = {}   # material -> [verts, tris]
    def add(self, mat, verts, tris):
        verts = np.array(verts, float)
        vol = sum(np.dot(verts[a], np.cross(verts[b], verts[c])) for a, b, c in tris)
        if vol < 0: tris = [(a, c, b) for a, b, c in tris]
        v, t = self.g.setdefault(mat, [[], []]); o = len(v)
        v.extend(verts.tolist()); t.extend([(a+o, b+o, c+o) for a, b, c in tris])

    def prism(self, mat, side, w, ch=0.0015, x=0.0):
        """Side profile [(z, y)] extruded along X to width w, with chamfered edges."""
        p = [tuple(q) for q in side]; n = len(p)
        ch = min(ch, w*0.3)
        ins = inset(p, ch) if ch > 0 else p
        rings = [(x-w/2, ins), (x-w/2+ch, p), (x+w/2-ch, p), (x+w/2, ins)]
        verts = [(px, q[1], q[0]) for px, r in rings for q in r]
        tris = []
        for k in range(3):
            for i in range(n):
                a, b = k*n+i, k*n+(i+1) % n; c, d = a+n, b+n
                tris += [(a, b, d), (a, d, c)]
        cap = ear_clip(ins)
        # orient the caps opposite to each other and consistent with the side walls
        area = sum(p[i][0]*p[(i+1) % n][1] - p[(i+1) % n][0]*p[i][1] for i in range(n))
        for a, b, c in cap:
            u, v_ = np.subtract(ins[b], ins[a]), np.subtract(ins[c], ins[a])
            if (u[0]*v_[1]-u[1]*v_[0])*area < 0: b, c = c, b
            tris.append((a, c, b)); tris.append((3*n+a, 3*n+b, 3*n+c))
        self.add(mat, verts, tris)

    def box(self, mat, c, s, ch=0.001):
        x, y, z = c; sx, sy, sz = s
        ch = min(ch, sy*0.3, sz*0.3)
        self.prism(mat, [(z-sz/2, y-sy/2), (z+sz/2, y-sy/2), (z+sz/2, y+sy/2), (z-sz/2, y+sy/2)], sx, ch, x)

    def lathe(self, mat, prof, seg=32, at=(0, 0, 0), axis="z"):
        """prof = [(along, radius)] revolved round an axis through `at` (closed with end caps)."""
        verts = []; tris = []
        prof = [(prof[0][0], 0.0)] + list(prof) + [(prof[-1][0], 0.0)]
        for t, r in prof:
            for i in range(seg):
                a = 2*math.pi*i/seg; u, w = math.cos(a)*r, math.sin(a)*r
                q = {"z": (u, w, t), "x": (t, u, w), "y": (w, t, u)}[axis]
                verts.append((q[0]+at[0], q[1]+at[1], q[2]+at[2]))
        for k in range(len(prof)-1):
            for i in range(seg):
                a, b = k*seg+i, k*seg+(i+1) % seg; c, d = a+seg, b+seg
                tris += [(a, b, d), (a, d, c)]
        self.add(mat, verts, tris)

    def cyl(self, mat, z0, z1, r, y=0.0, x=0.0, seg=32, ch=0.0012):
        a, b = min(z0, z1), max(z0, z1)
        self.lathe(mat, [(a, r-ch), (a+ch, r), (b-ch, r), (b, r-ch)], seg, (x, y, 0))

    def pin(self, mat, x, y, z, r, d=0.002):
        sg = 1 if x > 0 else -1
        self.lathe(mat, [(0, r), (sg*d*0.6, r), (sg*d, r*0.7)] if sg > 0 else [(sg*d, r*0.7), (sg*d*0.6, r), (0, r)], 16, (x, y, z), "x")

def smooth(verts, tris, angle=52.0):
    v = np.array(verts); t = np.array(tris)
    fn = np.cross(v[t[:, 1]]-v[t[:, 0]], v[t[:, 2]]-v[t[:, 0]])
    ln = np.linalg.norm(fn, axis=1); keep = ln > 1e-12; t, fn, ln = t[keep], fn[keep], ln[keep]
    fu = fn/ln[:, None]
    key = {}; pid = [key.setdefault(tuple(np.round(p, 6)), len(key)) for p in v]
    adj = {}
    for f, tri in enumerate(t):
        for i in tri: adj.setdefault(pid[i], []).append(f)
    cs = math.cos(math.radians(angle)); out = {}; P = []; N = []; I = []
    for f, tri in enumerate(t):
        for i in tri:
            fs = [g for g in adj[pid[i]] if fu[g].dot(fu[f]) > cs]
            n = fn[fs].sum(0); n /= np.linalg.norm(n)
            k = (pid[i], tuple(np.round(n, 3)))
            if k not in out: out[k] = len(P); P.append(v[i]); N.append(n)
            I.append(out[k])
    return np.array(P, np.float32), np.array(N, np.float32), np.array(I, np.uint32)

def write_glb(path, parts, marks):
    """parts: {name: (Part, pivot)}; marks: {name: position}."""
    bin_ = bytearray(); views = []; accs = []; meshes = []; nodes = []; mats = []
    def acc(a, ctype, typ, target, minmax=False):
        while len(bin_) % 4: bin_.append(0)
        views.append({"buffer": 0, "byteOffset": len(bin_), "byteLength": a.nbytes, "target": target}); bin_.extend(a.tobytes())
        d = {"bufferView": len(views)-1, "componentType": ctype, "count": len(a), "type": typ}
        if minmax: d["min"] = a.min(0).tolist(); d["max"] = a.max(0).tolist()
        accs.append(d); return len(accs)-1
    total = 0
    for name, (part, pivot) in parts.items():
        prims = []
        for m, (v, t) in part.g.items():
            if m not in mats: mats.append(m)
            P, N, I = smooth(v, t); total += len(I)//3
            P = P - np.array(pivot, np.float32)
            prims.append({"attributes": {"POSITION": acc(P, 5126, "VEC3", 34962, True), "NORMAL": acc(N, 5126, "VEC3", 34962)},
                          "indices": acc(I, 5125, "SCALAR", 34963), "material": mats.index(m)})
        meshes.append({"name": name, "primitives": prims})
        nodes.append({"name": name, "mesh": len(meshes)-1, "translation": list(map(float, pivot))})
    for name, p in marks.items(): nodes.append({"name": name, "translation": list(map(float, p))})
    j = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": list(range(len(nodes)))}], "nodes": nodes, "meshes": meshes,
         "materials": [{"name": m, "pbrMetallicRoughness": {}} for m in mats], "accessors": accs, "bufferViews": views,
         "buffers": [{"byteLength": len(bin_)}]}
    js = json.dumps(j).encode(); js += b" "*((4-len(js) % 4) % 4)
    while len(bin_) % 4: bin_.append(0)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, 28+len(js)+len(bin_)))
        f.write(struct.pack("<II", len(js), 0x4E4F534A)+js+struct.pack("<II", len(bin_), 0x004E4942)+bytes(bin_))
    print("%-28s %6d tris" % (os.path.relpath(path, ROOT), total))

# ------------------------------------------------------------------ cartridges
def cartridge(kind, live=True, at=(0, 0, 0)):
    p = Part()
    if kind == "12g":
        r = 0.0103
        p.lathe("brass", [(0.030, r*1.06), (0.028, r*1.06), (0.0265, r*0.98), (0.016, r), (0.014, r)], 32, at)
        p.lathe("shell", [(0.014, r*0.985), (-0.033, r*0.985), (-0.037, r*0.80)] if False else [(-0.037, r*0.80), (-0.033, r*0.985), (0.0145, r*0.985)], 32, at)
        p.lathe("steel_bright", [(0.030, 0.0028), (0.0312, 0.0026)], 16, at)
        return p
    r, L, neck, tip = (0.0048, 0.019, None, 0.0105) if kind == "9mm" else (0.0048, 0.045, 0.0032, 0.0125)
    z1 = L/2
    body = [(z1, r*1.0), (z1-0.0012, r), (z1-0.0016, r*0.82), (z1-0.0028, r*0.82), (z1-0.0034, r)]
    if neck is None: body += [(-z1, r*0.97)]
    else: body += [(-z1+0.012, r*0.93), (-z1+0.007, neck), (-z1, neck)]
    p.lathe("brass", list(reversed(body)), 32, at)
    p.lathe("steel_bright", [(z1, r*0.42), (z1+0.0005, r*0.36)], 16, at)
    if live:
        br = neck if neck else r*0.93
        og = [(-z1-tip*(1-i/8.0), br*math.sqrt(max(1-((8-i)/8.0)**2.2, 0.02))) for i in range(9)]
        p.lathe("copper", og, 32, at)
    return p

# ------------------------------------------------------------------ weapons
def rails(p, z0, z1, y, w=0.020):
    n = int((z1-z0)/0.010)
    for i in range(n):
        p.box("steel", (0, y, z0+0.005+i*0.010), (w, 0.0045, 0.0055), 0.0008)

def pistol():
    body, slide, trig, mag, ham = Part(), Part(), Part(), Part(), Part()
    # polymer frame + grip
    body.prism("polymer", [(-0.128, 0.040), (0.040, 0.040), (0.052, 0.046), (0.058, 0.040), (0.048, 0.028), (0.042, -0.010),
                           (0.052, -0.058), (0.046, -0.066), (0.004, -0.066), (-0.006, -0.040), (-0.016, 0.006), (-0.026, 0.020), (-0.070, 0.022), (-0.076, 0.026), (-0.126, 0.026)], 0.029, 0.004)
    body.prism("polymer", [(-0.068, 0.023), (-0.062, -0.006), (-0.052, -0.012), (-0.012, -0.012), (-0.010, -0.006), (-0.050, -0.005), (-0.058, 0.001), (-0.061, 0.023)], 0.011, 0.0015)  # trigger guard
    for s in (-1, 1):
        body.prism("rubber", [(0.002, 0.020), (0.032, 0.020), (0.040, -0.052), (0.008, -0.052)], 0.0025, 0.0008, s*0.0148)   # grip panels
        body.pin("steel_bright", s*0.0145, 0.032, -0.050, 0.0028)
        body.pin("steel_bright", s*0.0145, 0.033, -0.008, 0.0028)
        body.box("steel", (s*0.0152, 0.008, -0.013), (0.0025, 0.007, 0.007))          # mag release
        body.box("steel", (s*0.0150, 0.036, -0.030), (0.002, 0.0045, 0.022))          # slide stop
    for i in range(3): body.box("polymer", (0, 0.0245, -0.085-i*0.012), (0.024, 0.004, 0.006))  # accessory rail
    body.cyl("steel_bright", -0.138, -0.02, 0.0072, y=0.0545)                          # barrel
    body.cyl("bore", -0.1385, -0.134, 0.0047, y=0.0545, ch=0.0002)
    body.cyl("steel", -0.135, -0.11, 0.0042, y=0.0420)                                 # recoil-spring guide
    # slide (moves back on firing)
    slide.prism("steel", [(-0.134, 0.0405), (0.050, 0.0405), (0.054, 0.046), (0.052, 0.064), (0.044, 0.069), (-0.126, 0.069), (-0.134, 0.061)], 0.0300, 0.0035)
    for s in (-1, 1):
        for i in range(8): slide.box("steel", (s*0.0152, 0.054, 0.012+i*0.0046), (0.0016, 0.022, 0.0022), 0.0005)
        for i in range(4): slide.box("steel", (s*0.0152, 0.052, -0.120+i*0.0046), (0.0012, 0.017, 0.0022), 0.0004)
    slide.box("bore", (0.0128, 0.062, -0.022), (0.0052, 0.0145, 0.034))               # ejection port
    slide.box("steel_bright", (0.0148, 0.060, -0.0215), (0.0016, 0.0085, 0.030))
    slide.box("steel", (0, 0.0725, -0.122), (0.0036, 0.0075, 0.006))                   # front sight
    slide.pin("tritium", 0.0001, 0.0735, -0.119, 0.0011, 0.0005)
    for s in (-1, 1): slide.box("steel", (s*0.0052, 0.073, 0.040), (0.0055, 0.0085, 0.008))
    trig.prism("steel", [(-0.038, 0.024), (-0.031, 0.024), (-0.033, 0.010), (-0.030, -0.002), (-0.036, -0.002), (-0.040, 0.010)], 0.0065, 0.0012)
    ham.box("steel", (0, 0.052, 0.056), (0.007, 0.014, 0.006))
    mag.prism("steel", [(0.010, -0.010), (0.034, -0.010), (0.044, -0.064), (0.016, -0.064)], 0.020, 0.002)
    mag.prism("polymer", [(0.001, -0.066), (0.049, -0.066), (0.052, -0.074), (0.003, -0.074)], 0.031, 0.0025)
    return ({"body": (body, (0, 0, 0)), "slide": (slide, (0, 0, 0)), "trigger": (trig, (0, 0.022, -0.035)), "hammer": (ham, (0, 0.048, 0.055)), "mag": (mag, (0, -0.03, 0.022))},
            {"muzzle": (0, 0.0545, -0.142), "eject": (0.018, 0.063, -0.022), "grip_r": (0, -0.012, 0.012), "grip_l": (-0.008, -0.026, 0.0), "magwell": (0, -0.074, 0.03)})

def trigger_group(body, trig, zc=-0.040):
    body.prism("steel", [(zc-0.030, 0.022), (zc-0.026, -0.016), (zc-0.014, -0.022), (zc+0.026, -0.022), (zc+0.030, -0.016), (zc-0.012, -0.015), (zc-0.020, -0.008), (zc-0.022, 0.022)], 0.012, 0.0015)
    trig.prism("steel", [(zc-0.002, 0.024), (zc+0.006, 0.024), (zc+0.003, 0.008), (zc+0.006, -0.005), (zc, -0.005), (zc-0.005, 0.008)], 0.007, 0.0012)

def pistol_grip(p, mat="polymer"):
    p.prism(mat, [(-0.022, 0.026), (0.026, 0.026), (0.036, 0.018), (0.034, 0.006), (0.052, -0.066), (0.046, -0.074), (0.014, -0.072), (0.008, -0.050), (-0.006, 0.0), (-0.020, 0.014)], 0.030, 0.006)
    for s in (-1, 1):
        for i in range(6): p.box("rubber", (s*0.0152, -0.006-i*0.0095, 0.012+i*0.0025), (0.0016, 0.0042, 0.028), 0.0005)

def smg():
    body, bolt, trig, mag = Part(), Part(), Part(), Part()
    pistol_grip(body); trigger_group(body, trig)
    body.prism("steel", [(-0.215, 0.040), (0.095, 0.040), (0.105, 0.050), (0.105, 0.082), (0.090, 0.092), (-0.205, 0.092), (-0.215, 0.080)], 0.040, 0.007)   # receiver
    body.prism("polymer", [(-0.090, 0.022), (0.060, 0.022), (0.060, 0.042), (-0.094, 0.042)], 0.034, 0.003)                  # lower
    body.prism("polymer", [(-0.135, -0.006), (-0.090, -0.006), (-0.084, 0.042), (-0.140, 0.042)], 0.030, 0.003)             # mag well
    body.prism("polymer", [(-0.335, 0.036), (-0.215, 0.030), (-0.210, 0.078), (-0.330, 0.078), (-0.342, 0.066), (-0.342, 0.046)], 0.050, 0.012)  # handguard
    for s in (-1, 1):
        for i in range(5): body.box("bore", (s*0.0246, 0.062, -0.318+i*0.022), (0.002, 0.011, 0.012))
        for z in (-0.075, 0.072): body.pin("steel_bright", s*0.020, 0.052, z, 0.0042)
        body.box("steel_bright", (s*0.0172, 0.031, 0.002), (0.002, 0.008, 0.014))     # selector
    body.cyl("steel", -0.355, -0.20, 0.0165, y=0.093 - 0.001)                            # cocking tube
    body.cyl("steel", -0.415, -0.33, 0.0085, y=0.060)                                    # barrel
    body.cyl("steel", -0.418, -0.385, 0.0118, y=0.060)
    body.cyl("bore", -0.4185, -0.414, 0.0052, y=0.060, ch=0.0002)
    body.box("steel", (0, 0.100, -0.345), (0.014, 0.022, 0.016))                         # front sight hood
    body.box("steel", (0, 0.118, -0.345), (0.0032, 0.016, 0.004))
    for s in (-1, 1): body.box("steel", (s*0.0085, 0.116, -0.345), (0.003, 0.020, 0.010))
    body.cyl("steel", 0.050, 0.075, 0.012, y=0.103)                                      # rear drum sight
    body.cyl("bore", 0.0498, 0.052, 0.0035, y=0.106, ch=0.0002)
    rails(body, -0.180, 0.030, 0.0945)
    body.box("bore", (0.0192, 0.074, -0.070), (0.003, 0.016, 0.050))                     # ejection port
    for s in (-1, 1):                                                                    # collapsible stock
        body.cyl("steel_bright", 0.095, 0.235, 0.0052, y=0.074, x=s*0.020)
    body.prism("rubber", [(0.228, 0.010), (0.252, 0.006), (0.256, 0.094), (0.232, 0.092)], 0.052, 0.006)
    bolt.box("steel_bright", (0.0196, 0.074, -0.070), (0.0028, 0.012, 0.044))
    bolt.cyl("steel", -0.272, -0.262, 0.004, y=0.098, x=-0.022)
    bolt.box("steel", (-0.028, 0.098, -0.267), (0.016, 0.007, 0.007))
    # curved magazine
    mag.prism("steel", [(-0.130, 0.020), (-0.096, 0.020), (-0.099, -0.060), (-0.108, -0.130), (-0.122, -0.180), (-0.156, -0.172), (-0.143, -0.125), (-0.134, -0.060)], 0.022, 0.0028)
    for s in (-1, 1): mag.prism("steel_bright", [(-0.122, -0.020), (-0.117, -0.020), (-0.122, -0.090), (-0.134, -0.155), (-0.139, -0.154), (-0.127, -0.090)], 0.0012, 0.0003, s*0.0113)
    mag.prism("polymer", [(-0.125, -0.180), (-0.159, -0.170), (-0.163, -0.182), (-0.127, -0.193)], 0.027, 0.002)
    return ({"body": (body, (0, 0, 0)), "bolt": (bolt, (0, 0, 0)), "trigger": (trig, (0, 0.022, -0.040)), "mag": (mag, (0, -0.06, -0.12))},
            {"muzzle": (0, 0.060, -0.422), "eject": (0.026, 0.076, -0.070), "grip_r": (0, -0.012, 0.010), "grip_l": (0, 0.033, -0.275), "magwell": (0, -0.03, -0.115)})

def shotgun():
    body, pump, trig = Part(), Part(), Part()
    trigger_group(body, trig)
    body.prism("steel", [(-0.175, 0.024), (0.030, 0.024), (0.038, 0.034), (0.038, 0.066), (0.000, 0.088), (-0.170, 0.090), (-0.180, 0.080)], 0.042, 0.006)   # receiver
    # wooden stock with pistol wrist
    body.prism("wood", [(0.030, 0.066), (0.030, 0.028), (0.006, 0.006), (0.030, -0.040), (0.058, -0.034), (0.090, 0.000), (0.150, -0.004),
                        (0.330, -0.060), (0.348, -0.050), (0.350, 0.040), (0.330, 0.048), (0.150, 0.040), (0.090, 0.048)], 0.038, 0.012)
    body.prism("rubber", [(0.347, -0.058), (0.365, -0.056), (0.368, 0.044), (0.349, 0.046)], 0.042, 0.006)
    body.cyl("steel", -0.660, -0.17, 0.0122, y=0.074)                                    # barrel
    body.cyl("bore", -0.6605, -0.652, 0.0092, y=0.074, ch=0.0002)
    body.cyl("steel", -0.555, -0.17, 0.0125, y=0.043)                                    # tube magazine
    body.cyl("steel_bright", -0.585, -0.555, 0.0138, y=0.043)
    body.box("steel", (0, 0.059, -0.545), (0.012, 0.054, 0.018))                         # barrel band
    body.pin("brass", 0.0001, 0.0885, -0.645, 0.0026, 0.001)
    body.cyl("brass", -0.648, -0.642, 0.0026, y=0.0885, ch=0.0006)                       # bead sight
    for i in range(12): body.box("steel", (0, 0.0905, -0.155+i*0.012), (0.008, 0.003, 0.0075), 0.0006)
    body.box("bore", (0.0200, 0.068, -0.085), (0.0028, 0.024, 0.072))                    # ejection port
    body.box("bore", (0, 0.0238, -0.110), (0.024, 0.002, 0.070))                         # loading port
    for s in (-1, 1):
        for z in (0.008, -0.045): body.pin("steel_bright", s*0.0208, 0.040, z, 0.0042)
    pump.prism("wood", [(-0.455, 0.022), (-0.270, 0.022), (-0.262, 0.032), (-0.262, 0.056), (-0.458, 0.056), (-0.466, 0.040)], 0.052, 0.012)
    for i in range(11):
        for s in (-1, 1): pump.box("wood", (s*0.0262, 0.039, -0.435+i*0.0155), (0.0032, 0.028, 0.0075), 0.0012)
    for s in (-1, 1): pump.box("steel_bright", (s*0.0185, 0.040, -0.215), (0.0028, 0.008, 0.100))     # action bars
    pump.box("steel_bright", (0.0205, 0.068, -0.085), (0.0018, 0.019, 0.064))             # bolt
    return ({"body": (body, (0, 0, 0)), "pump": (pump, (0, 0, 0)), "trigger": (trig, (0, 0.022, -0.040))},
            {"muzzle": (0, 0.074, -0.664), "eject": (0.026, 0.070, -0.085), "grip_r": (0, -0.006, 0.022), "grip_l": (0, 0.024, -0.362), "magwell": (0, 0.020, -0.110)})

def rifle():
    body, bolt, trig, mag = Part(), Part(), Part(), Part()
    pistol_grip(body); trigger_group(body, trig)
    body.prism("steel", [(-0.135, 0.058), (0.070, 0.058), (0.078, 0.066), (0.072, 0.092), (-0.135, 0.092)], 0.034, 0.004)      # upper
    body.prism("steel", [(-0.135, 0.024), (-0.075, 0.020), (0.048, 0.024), (0.070, 0.040), (0.070, 0.059), (-0.135, 0.059)], 0.032, 0.003)  # lower
    body.prism("steel", [(-0.140, -0.012), (-0.078, -0.012), (-0.076, 0.030), (-0.138, 0.030)], 0.033, 0.003)                  # mag well
    body.prism("polymer", [(-0.390, 0.046), (-0.138, 0.044), (-0.136, 0.092), (-0.390, 0.092)], 0.044, 0.011)                  # handguard
    for s in (-1, 1):
        for i in range(8): body.box("bore", (s*0.0216, 0.069, -0.368+i*0.029), (0.0022, 0.010, 0.019))
        for z in (-0.122, 0.052): body.pin("steel_bright", s*0.016, 0.047, z, 0.0038)
        body.box("steel_bright", (s*0.0170, 0.036, 0.004), (0.002, 0.007, 0.016))
        body.box("steel", (s*0.0170, 0.020, -0.066), (0.002, 0.010, 0.012))
    rails(body, -0.385, 0.068, 0.0945)
    rails(body, -0.370, -0.200, 0.0425)
    body.cyl("steel", -0.520, -0.38, 0.0090, y=0.070)                                    # barrel
    body.box("steel", (0, 0.094, -0.430), (0.016, 0.052, 0.022))                         # gas block / front sight
    body.box("steel", (0, 0.130, -0.430), (0.003, 0.022, 0.004))
    for s in (-1, 1): body.box("steel", (s*0.009, 0.128, -0.430), (0.003, 0.024, 0.012))
    body.cyl("steel", -0.562, -0.515, 0.0122, y=0.070)                                   # flash hider
    for k in range(6):
        a = k*math.pi/3; body.box("bore", (math.cos(a)*0.0115, 0.070+math.sin(a)*0.0115, -0.541), (0.0035, 0.0035, 0.026), 0.0004)
    body.cyl("bore", -0.5625, -0.556, 0.0055, y=0.070, ch=0.0002)
    # red-dot sight
    body.box("steel", (0, 0.103, -0.040), (0.026, 0.013, 0.060))
    for s in (-1, 1): body.box("polymer", (s*0.018, 0.129, -0.040), (0.006, 0.044, 0.052), 0.002)
    body.box("polymer", (0, 0.153, -0.040), (0.042, 0.007, 0.052), 0.002)
    body.pin("tritium", 0.0001, 0.129, -0.052, 0.0016, 0.0005)
    body.box("steel", (0, 0.118, 0.050), (0.018, 0.038, 0.012))                          # rear flip sight
    body.cyl("bore", 0.0558, 0.0565, 0.0032, y=0.129, ch=0.0001)
    body.box("bore", (0.0164, 0.076, -0.055), (0.003, 0.017, 0.060))                     # ejection port
    body.cyl("steel", 0.020, 0.045, 0.007, y=0.074, x=0.020)                             # forward assist
    body.cyl("steel", 0.070, 0.215, 0.0145, y=0.068)                                     # buffer tube
    body.prism("polymer", [(0.130, 0.082), (0.150, 0.092), (0.268, 0.092), (0.272, -0.004), (0.252, -0.006), (0.196, 0.042), (0.135, 0.050)], 0.040, 0.008)
    body.prism("rubber", [(0.270, -0.006), (0.286, -0.004), (0.284, 0.094), (0.266, 0.093)], 0.044, 0.006)
    bolt.box("steel_bright", (0.0170, 0.076, -0.055), (0.0024, 0.013, 0.052))
    bolt.box("steel", (0, 0.090, 0.082), (0.044, 0.009, 0.013))                          # charging handle
    mag.prism("steel", [(-0.134, 0.015), (-0.082, 0.015), (-0.086, -0.055), (-0.096, -0.105), (-0.112, -0.148), (-0.163, -0.132), (-0.147, -0.090), (-0.137, -0.045)], 0.023, 0.003)
    for s in (-1, 1):
        for d in (0.010, 0.028): mag.prism("steel", [(-0.130+d, -0.015), (-0.124+d, -0.015), (-0.134+d, -0.080), (-0.150+d, -0.128), (-0.156+d, -0.126), (-0.140+d, -0.078)], 0.0016, 0.0004, s*0.012)
    mag.prism("polymer", [(-0.111, -0.149), (-0.165, -0.132), (-0.171, -0.145), (-0.115, -0.164)], 0.028, 0.002)
    return ({"body": (body, (0, 0, 0)), "bolt": (bolt, (0, 0, 0)), "trigger": (trig, (0, 0.022, -0.040)), "mag": (mag, (0, -0.05, -0.11))},
            {"muzzle": (0, 0.070, -0.568), "eject": (0.024, 0.078, -0.055), "grip_r": (0, -0.012, 0.010), "grip_l": (0, 0.046, -0.290), "magwell": (0, -0.04, -0.112)})

# ------------------------------------------------------------------ textures
def vnoise(n, cells, rng, stretch=1):
    cx, cy = cells, max(1, cells//stretch)
    g = rng.random((cy, cx)).astype(np.float32)
    xs = np.arange(n)*cx/n; ys = np.arange(n)*cy/n
    xi = xs.astype(int); yi = ys.astype(int); xf = (xs-xi).astype(np.float32); yf = (ys-yi).astype(np.float32)
    xf = xf*xf*(3-2*xf); yf = yf*yf*(3-2*yf)
    a = g[np.ix_(yi % cy, xi % cx)]; b = g[np.ix_(yi % cy, (xi+1) % cx)]
    c = g[np.ix_((yi+1) % cy, xi % cx)]; d = g[np.ix_((yi+1) % cy, (xi+1) % cx)]
    return (a*(1-xf)+b*xf)*(1-yf[:, None]) + (c*(1-xf)+d*xf)*yf[:, None]

def fbm(n, base, octs, rng, stretch=1):
    s = 0; amp = 1; tot = 0
    for o in range(octs):
        s = s + amp*vnoise(n, base*2**o, rng, stretch); tot += amp; amp *= 0.55
    return s/tot

def normal_from(h, k):
    dx = (np.roll(h, -1, 1)-np.roll(h, 1, 1))*k; dy = (np.roll(h, -1, 0)-np.roll(h, 1, 0))*k
    n = np.dstack([-dx, dy, np.ones_like(h)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    return ((n*0.5+0.5)*255).astype(np.uint8)

def scratches(n, count, rng):
    s = np.zeros((n, n), np.float32)
    for _ in range(count):
        x, y = rng.random()*n, rng.random()*n; a = rng.normal(0, 0.5); L = rng.random()**2*n*0.09
        t = np.arange(0, L)
        s[((y+np.sin(a)*t) % n).astype(int), ((x+np.cos(a)*t) % n).astype(int)] = rng.random()
    return s

def save_tex(name, col, rough, height, k):
    d = os.path.join(ROOT, "weapons", "tex"); os.makedirs(d, exist_ok=True)
    imgs = {"albedo": Image.fromarray(np.clip(col, 0, 255).astype(np.uint8)),
            "rough": Image.fromarray(np.clip(rough*255, 0, 255).astype(np.uint8)).resize((1024, 1024), Image.LANCZOS),
            "normal": Image.fromarray(normal_from(height, k)).resize((1024, 1024), Image.LANCZOS)}
    for kind, im in imgs.items():
        fn = "%s_%s.jpg" % (name, kind)
        im.save(os.path.join(d, fn), quality=90)
        # VRAM-compressed with mipmaps, so the phone's memory stays small
        with open(os.path.join(d, fn+".import"), "w") as f:
            f.write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://game/weapons/tex/%s"\n\n[params]\n\ncompress/mode=2\ncompress/normal_map=%d\nmipmaps/generate=true\n' % (fn, 1 if kind == "normal" else 0))

def textures():
    n = 2048; rng = np.random.default_rng(7)
    gray = lambda v, t=(1, 1, 1): np.dstack([v*t[0], v*t[1], v*t[2]])
    # gunmetal: mottled blueing, fine machining grain, bright wear scratches
    f = fbm(n, 6, 7, rng); g = vnoise(n, 1024, rng, 24); s = scratches(n, 2600, rng)
    wear = np.clip((fbm(n, 5, 5, rng)-0.62)*4, 0, 1)
    save_tex("steel", gray(46+f*26+g*10+s*105+wear*38, (0.97, 1.0, 1.06)), 0.34+f*0.16+g*0.05-s*0.18-wear*0.10, g*0.25+f*0.4-s*0.5, 1.4)
    # stippled polymer
    st = vnoise(n, 512, rng); f = fbm(n, 8, 5, rng)
    save_tex("polymer", gray(27+f*9+st*7), 0.62+f*0.14+st*0.08, st+0.3*f, 2.2)
    # walnut with grain and pores
    warp = fbm(n, 4, 5, rng); yy = np.linspace(0, 1, n, endpoint=False, dtype=np.float32)[:, None]
    ring = 0.5+0.5*np.sin((yy*22+warp*5.0)*2*np.pi); ring = ring**2.5
    pore = np.clip((vnoise(n, 900, rng, 10)-0.68)*4, 0, 1); f = fbm(n, 16, 4, rng)
    base = 1.0-0.45*ring-0.25*pore+0.25*(f-0.5)
    save_tex("wood", gray(base, (132, 74, 36)), 0.34+pore*0.25+ring*0.06, -pore-ring*0.25, 1.6)

# ------------------------------------------------------------------ build
if __name__ == "__main__":
    os.makedirs(os.path.join(ROOT, "weapons"), exist_ok=True); os.makedirs(os.path.join(ROOT, "ammo"), exist_ok=True)
    for name, fn in (("pistol", pistol), ("smg", smg), ("shotgun", shotgun), ("rifle", rifle)):
        parts, marks = fn()
        write_glb(os.path.join(ROOT, "weapons", name+".glb"), parts, marks)
    for kind in ("9mm", "556", "12g"):
        k = "9mm" if kind == "9mm" else ("12g" if kind == "12g" else "556")
        write_glb(os.path.join(ROOT, "ammo", "round_%s.glb" % k), {"round": (cartridge(k, True), (0, 0, 0))}, {})
        write_glb(os.path.join(ROOT, "ammo", "case_%s.glb" % k), {"case": (cartridge(k, False), (0, 0, 0))}, {})
    textures()
