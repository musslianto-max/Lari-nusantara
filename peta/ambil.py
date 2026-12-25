# Mengambil peta sekitar stasiun dari OpenStreetMap (lisensi ODbL, (c) OpenStreetMap contributors)
import json, math, time, urllib.error, urllib.parse, urllib.request
import xml.etree.ElementTree as ET

P = json.load(open("peta/permintaan.json"))
KEPALA = {"User-Agent": "LariIndonesia/1.0 (github.com/musslianto-max/lari-nusantara)"}


def buka(u):
    for i in range(4):
        try:
            return urllib.request.urlopen(urllib.request.Request(u, headers=KEPALA), timeout=120).read()
        except urllib.error.HTTPError as e:
            print("gagal", e.code, u)
            if e.code == 400:
                raise
        except Exception as e:
            print("gagal", e, u)
        time.sleep(10)
    raise SystemExit("server peta tidak menjawab")


c = None
for cari in P["cari"]:
    t = json.loads(buka("https://nominatim.openstreetmap.org/search?" + urllib.parse.urlencode({"q": cari, "format": "jsonv2", "limit": 10, "countrycodes": "id"})))
    time.sleep(1.5)
    for e in t:
        print("temuan", cari, "|", e["osm_type"], e["osm_id"], e.get("category"), e["type"], e["lat"], e["lon"], e["display_name"][:90])
    c = next((e for e in t if e.get("category") == "railway" or e["type"] in ("station", "train_station")), None)
    if c:
        break
if c is None:
    raise SystemExit("stasiun tidak ditemukan")
lat, lon = float(c["lat"]), float(c["lon"])
dy = P["radius"] / 111320.0
dx = dy / math.cos(math.radians(lat))
N, W, R = {}, {}, {}


def petak(x0, y0, x1, y1, dalam=0):
    try:
        akar = ET.fromstring(buka(f"https://api.openstreetmap.org/api/0.6/map?bbox={x0:.6f},{y0:.6f},{x1:.6f},{y1:.6f}"))
    except urllib.error.HTTPError:
        if dalam > 2:
            raise
        xm, ym = (x0 + x1) / 2, (y0 + y1) / 2
        for k in ((x0, y0, xm, ym), (xm, y0, x1, ym), (x0, ym, xm, y1), (xm, ym, x1, y1)):
            petak(*k, dalam + 1)
        return
    for e in akar:
        tag = {q.get("k"): q.get("v") for q in e.findall("tag")}
        if e.tag == "node":
            N[e.get("id")] = (float(e.get("lat")), float(e.get("lon")), tag)
        elif e.tag == "way":
            W[e.get("id")] = ([q.get("ref") for q in e.findall("nd")], tag)
        elif e.tag == "relation":
            R[e.get("id")] = ([(q.get("type"), q.get("ref"), q.get("role")) for q in e.findall("member")], tag)


petak(lon - dx, lat - dy, lon + dx, lat + dy)
geo = lambda i: [[round(N[n][0], 7), round(N[n][1], 7)] for n in W[i][0] if n in N]
hasil = {"sumber": "(c) OpenStreetMap contributors, ODbL 1.0", "pusat": [lat, lon], "stasiun": c, "titik": [], "garis": [], "gabungan": []}
for i, (a, o, tag) in N.items():
    if tag:
        hasil["titik"].append({"id": int(i), "p": [a, o], "t": tag})
for i, (n, tag) in W.items():
    if tag:
        hasil["garis"].append({"id": int(i), "g": geo(i), "t": tag})
for i, (m, tag) in R.items():
    if "building" in tag or tag.get("type") == "multipolygon":
        hasil["gabungan"].append({"id": int(i), "t": tag, "a": [{"r": r, "g": geo(f)} for j, f, r in m if j == "way" and f in W]})
json.dump(hasil, open(f'peta/{P["nama"]}.json', "w"), ensure_ascii=False, separators=(",", ":"))
print(len(hasil["titik"]), "titik", len(hasil["garis"]), "garis", len(hasil["gabungan"]), "gabungan; unsur tersimpan")
