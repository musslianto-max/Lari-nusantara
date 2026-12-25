# Mengambil peta sekitar stasiun dari OpenStreetMap (lisensi ODbL, (c) OpenStreetMap contributors)
import json, time, urllib.parse, urllib.request

P = json.load(open("peta/permintaan.json"))
SERVER = ["https://overpass-api.de/api/interpreter", "https://overpass.kumi.systems/api/interpreter"]


def tanya(q):
    for i in range(6):
        s = SERVER[i % 2]
        try:
            r = urllib.request.Request(s, urllib.parse.urlencode({"data": q}).encode(), {"User-Agent": "LariIndonesia/1.0 (github.com/musslianto-max/lari-nusantara)"})
            return json.load(urllib.request.urlopen(r, timeout=150))
        except Exception as e:
            print("gagal", s, e)
            time.sleep(15)
    raise SystemExit("server peta tidak menjawab")


k = ",".join(map(str, P["kotak"]))
st = tanya(f'[out:json][timeout:60];nwr[~"^(railway|public_transport)$"~"station"][name~"{P["cari"]}",i]({k});out center tags;')["elements"]
for e in st:
    print(e["type"], e["id"], e["tags"].get("name"), e.get("center") or (e.get("lat"), e.get("lon")))
if not st:
    raise SystemExit("stasiun tidak ditemukan")
e = st[0]
c = e.get("center", e)
a = f'(around:{P["radius"]},{c["lat"]},{c["lon"]})'
d = tanya(f'[out:json][timeout:120];(way{a}[building];relation{a}[building];way{a}["building:part"];way{a}[railway];node{a}[railway];way{a}[highway];way{a}[public_transport];way{a}[waterway];way{a}[natural];way{a}[landuse];way{a}[leisure];node{a}[natural=tree];node{a}[shop];node{a}[amenity];);out body geom;')
d["stasiun"] = st
json.dump(d, open(f'peta/{P["nama"]}.json', "w"), ensure_ascii=False, separators=(",", ":"))
print(len(d["elements"]), "unsur")
