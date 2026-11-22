"""Gera os dados da escrita com caneta (007) a partir do KanjiVG, KANJIDIC2 e JMdict.

Uso (rode fora da pasta dos dados, com -I):

    py -3 -I tool/writing_data/build_writing_data.py --data <pasta-dos-downloads> --out <pasta-de-saida>

O script baixa os arquivos que faltam em --data e escreve em --out:

- strokes_v1.bin: os traços de cada caractere do conjunto, na ordem e no sentido do KanjiVG;
- kanji_v1.json: leituras on e kun, significados em português e em inglês de cada kanji;
- words_v1.json: palavras do JMdict com as marcas de frequência (escrita, kana, significados).

O conjunto é o Jōyō e o jinmeiyō do KANJIDIC2 que o KanjiVG tem, mais os 176 kana
(hiragana U+3041-U+3096 e katakana U+30A1-U+30FA). O português vem do KANJIDIC2; sem
ele, `pt` fica vazio e o app mostra o inglês. O script recusa --data e --out dentro do
repositório: os dados baixados ficam fora do git.
"""

from __future__ import annotations

import argparse
import gzip
import json
import math
import re
import struct
import sys
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

KANJIVG_RELEASE = "r20260714"
SOURCES = {
    "kanjivg-20260714.xml.gz": f"https://github.com/KanjiVG/kanjivg/releases/download/{KANJIVG_RELEASE}/kanjivg-20260714.xml.gz",
    "kanjidic2.xml.gz": "http://ftp.edrdg.org/pub/Nihongo/kanjidic2.xml.gz",
    "JMdict_e.gz": "http://ftp.edrdg.org/pub/Nihongo/JMdict_e.gz",
}
FONTES = [
    {"nome": "KanjiVG", "licenca": "CC BY-SA 3.0", "site": "https://kanjivg.tagaini.net"},
    {"nome": "KANJIDIC2 (EDRDG)", "licenca": "CC BY-SA 4.0", "site": "https://www.edrdg.org/wiki/index.php/KANJIDIC_Project"},
    {"nome": "JMdict (EDRDG)", "licenca": "CC BY-SA 4.0", "site": "https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project"},
]
REPO = Path(__file__).resolve().parents[2]
JOYO_GRADES = {1, 2, 3, 4, 5, 6, 8}
JINMEIYO_GRADES = {9, 10}
KANA = [chr(c) for c in range(0x3041, 0x3097)] + [chr(c) for c in range(0x30A1, 0x30FB)]
STEP = 2.0  # unidades do KanjiVG entre pontos amostrados
MAX_COORD = 108
# Marcas de frequência do JMdict, as mesmas da 003 (tool/lesson_pack/build_pack.py).
FREQ_MARKS = {"news1", "ichi1", "spec1"}
NF = re.compile(r"^nf\d\d$")
XML_ENTITIES = {"amp", "lt", "gt", "quot", "apos"}
IRREGULAR_K = {"iK", "oK", "ateji", "rK", "sK", "io"}


def download(data: Path) -> None:
    data.mkdir(parents=True, exist_ok=True)
    for name, url in SOURCES.items():
        target = data / name
        if target.exists():
            continue
        print(f"baixando {url}", file=sys.stderr)
        partial = target.with_suffix(target.suffix + ".part")
        with urllib.request.urlopen(url, timeout=120) as response, open(partial, "wb") as out:
            while chunk := response.read(1 << 20):
                out.write(chunk)
        partial.rename(target)


def _parse_xml(path: Path) -> ET.Element:
    """XML sem o DTD: cada entidade (&n;) vira o próprio código."""
    with gzip.open(path, "rt", encoding="utf-8") as f:
        text = f.read()
    text = re.sub(r"<!DOCTYPE.*?\]>", "", text, count=1, flags=re.S)
    text = re.sub(r"&([\w-]+);", lambda m: m.group(0) if m.group(1) in XML_ENTITIES else m.group(1), text)
    return ET.fromstring(text)


# ---------------------------------------------------------------- KANJIDIC2

def read_kanjidic(path: Path) -> dict[str, dict]:
    out = {}
    for c in _parse_xml(path).iter("character"):
        grade = c.findtext("misc/grade")
        if grade is None or int(grade) not in JOYO_GRADES | JINMEIYO_GRADES:
            continue
        group = c.find("reading_meaning/rmgroup")
        on, kun, en, pt = [], [], [], []
        if group is not None:
            for r in group.findall("reading"):
                if r.get("r_type") == "ja_on":
                    on.append(r.text)
                elif r.get("r_type") == "ja_kun":
                    kun.append(r.text)
            for m in group.findall("meaning"):
                lang = m.get("m_lang")
                if lang is None:
                    en.append(m.text)
                elif lang == "pt":
                    pt.append(m.text)
        out[c.findtext("literal")] = {"on": on, "kun": kun, "pt": pt, "en": en}
    return out


# ---------------------------------------------------------------- KanjiVG

_TOKEN = re.compile(r"[MmLlHhVvCcSsQqTtZz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?")


def _cubic(p0, p1, p2, p3, n=24):
    for i in range(1, n + 1):
        t = i / n
        u = 1 - t
        yield (u * u * u * p0[0] + 3 * u * u * t * p1[0] + 3 * u * t * t * p2[0] + t * t * t * p3[0],
               u * u * u * p0[1] + 3 * u * u * t * p1[1] + 3 * u * t * t * p2[1] + t * t * t * p3[1])


def path_points(d: str) -> list[tuple[float, float]]:
    """Pontos densos ao longo de um caminho SVG (M, L, H, V, C, S, Q, T, Z, absolutos e relativos)."""
    tokens = _TOKEN.findall(d)
    pts: list[tuple[float, float]] = []
    i = 0
    cmd = None
    cur = (0.0, 0.0)
    start = (0.0, 0.0)
    last_ctrl = None
    last_cmd = None

    def num():
        nonlocal i
        v = float(tokens[i])
        i += 1
        return v

    while i < len(tokens):
        if tokens[i].isalpha():
            cmd = tokens[i]
            i += 1
            if cmd in "Zz":
                pts.append(start)
                cur = start
                last_cmd = "Z"
                continue
        if cmd is None:
            raise ValueError(f"caminho sem comando: {d}")
        rel = cmd.islower()
        c = cmd.upper()
        ox, oy = cur if rel else (0.0, 0.0)
        if c == "M":
            cur = (ox + num(), oy + num())
            start = cur
            pts.append(cur)
            cmd = "l" if rel else "L"
            last_ctrl = None
        elif c == "L":
            cur = (ox + num(), oy + num())
            pts.append(cur)
            last_ctrl = None
        elif c == "H":
            cur = ((cur[0] if rel else 0.0) + num(), cur[1])
            pts.append(cur)
            last_ctrl = None
        elif c == "V":
            cur = (cur[0], (cur[1] if rel else 0.0) + num())
            pts.append(cur)
            last_ctrl = None
        elif c == "C":
            p1 = (ox + num(), oy + num())
            p2 = (ox + num(), oy + num())
            p3 = (ox + num(), oy + num())
            pts.extend(_cubic(cur, p1, p2, p3))
            cur, last_ctrl = p3, p2
        elif c == "S":
            p1 = (2 * cur[0] - last_ctrl[0], 2 * cur[1] - last_ctrl[1]) if last_cmd in ("C", "S") and last_ctrl else cur
            p2 = (ox + num(), oy + num())
            p3 = (ox + num(), oy + num())
            pts.extend(_cubic(cur, p1, p2, p3))
            cur, last_ctrl = p3, p2
        elif c == "Q":
            q = (ox + num(), oy + num())
            p3 = (ox + num(), oy + num())
            pts.extend(_cubic(cur, (cur[0] + 2 / 3 * (q[0] - cur[0]), cur[1] + 2 / 3 * (q[1] - cur[1])),
                              (p3[0] + 2 / 3 * (q[0] - p3[0]), p3[1] + 2 / 3 * (q[1] - p3[1])), p3))
            cur, last_ctrl = p3, q
        elif c == "T":
            q = (2 * cur[0] - last_ctrl[0], 2 * cur[1] - last_ctrl[1]) if last_cmd in ("Q", "T") and last_ctrl else cur
            p3 = (ox + num(), oy + num())
            pts.extend(_cubic(cur, (cur[0] + 2 / 3 * (q[0] - cur[0]), cur[1] + 2 / 3 * (q[1] - cur[1])),
                              (p3[0] + 2 / 3 * (q[0] - p3[0]), p3[1] + 2 / 3 * (q[1] - p3[1])), p3))
            cur, last_ctrl = p3, q
        else:
            raise ValueError(f"comando {cmd} não suportado: {d}")
        last_cmd = c
    return pts


def resample(pts: list[tuple[float, float]], step: float = STEP) -> list[tuple[int, int]]:
    """Pontos a cada `step` unidades ao longo da curva, com o início e o fim, em bytes 0-108."""
    if not pts:
        return []
    out = [pts[0]]
    carried = 0.0
    for a, b in zip(pts, pts[1:]):
        seg = math.dist(a, b)
        pos = step - carried
        while pos <= seg:
            t = pos / seg
            out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
            pos += step
        carried = (carried + seg) % step if seg else carried
    if math.dist(out[-1], pts[-1]) > 1e-6:
        out.append(pts[-1])
    result: list[tuple[int, int]] = []
    for x, y in out:
        p = (min(MAX_COORD, max(0, round(x))), min(MAX_COORD, max(0, round(y))))
        if not result or result[-1] != p:
            result.append(p)
    return result


def read_kanjivg(path: Path) -> dict[str, list[list[tuple[int, int]]]]:
    """Traços de cada caractere do KanjiVG (só as formas principais, sem variantes)."""
    out = {}
    stroke_id = re.compile(r"-s(\d+)$")
    for k in _parse_xml(path).iter("kanji"):
        m = re.fullmatch(r"kvg:kanji_([0-9a-f]{5})", k.get("id", ""))
        if not m:
            continue
        paths = []
        for p in k.iter("path"):
            n = stroke_id.search(p.get("id", ""))
            if n is None:
                raise ValueError(f"traço sem número em {k.get('id')}")
            paths.append((int(n.group(1)), p.get("d")))
        paths.sort()
        if [n for n, _ in paths] != list(range(1, len(paths) + 1)):
            raise ValueError(f"traços fora de sequência em {k.get('id')}")
        out[chr(int(m.group(1), 16))] = [resample(path_points(d)) for _, d in paths]
    return out


# ---------------------------------------------------------------- JMdict

def read_words(path: Path) -> list[dict]:
    """Palavras com marcas de frequência: cada escrita comum, o kana e até 3 significados."""
    words = []
    seen = set()
    for e in _parse_xml(path).iter("entry"):
        senses = e.findall("sense")
        glosses = [s.findtext("gloss") for s in senses if s.findtext("gloss")][:3]
        if not glosses:
            continue
        k_eles = [k for k in e.findall("k_ele") if not IRREGULAR_K & {i.text for i in k.findall("ke_inf")}]
        r_eles = [r for r in e.findall("r_ele") if r.find("re_nokanji") is None] or e.findall("r_ele")
        first_misc = {m.text for m in senses[0].findall("misc")} if senses else set()

        def frequent(el, tag):
            return any(p.text in FREQ_MARKS or NF.match(p.text) for p in el.findall(tag))

        pairs = []
        for k in k_eles:
            if not frequent(k, "ke_pri"):
                continue
            reading = next((r for r in r_eles
                            if not r.findall("re_restr") or k.findtext("keb") in [x.text for x in r.findall("re_restr")]), None)
            if reading is not None:
                pairs.append((k.findtext("keb"), reading.findtext("reb")))
        if not k_eles or "uk" in first_misc:
            for r in r_eles:
                if frequent(r, "re_pri"):
                    pairs.append((r.findtext("reb"), r.findtext("reb")))
                    break
        for writing, kana in pairs:
            if (writing, kana) in seen:
                continue
            seen.add((writing, kana))
            words.append({"escrita": writing, "kana": kana, "significados": glosses})
    return words


# ---------------------------------------------------------------- saída

def write_strokes(path: Path, strokes: dict[str, list[list[tuple[int, int]]]]) -> None:
    """Formato (little-endian): b"DDWS", versão u8, nº de caracteres u32; por caractere,
    ponto de código u32 e nº de traços u8; por traço, nº de pontos u16 e os pontos (x u8, y u8)."""
    out = bytearray(b"DDWS")
    out += struct.pack("<BI", 1, len(strokes))
    for ch in sorted(strokes, key=ord):
        out += struct.pack("<IB", ord(ch), len(strokes[ch]))
        for stroke in strokes[ch]:
            out += struct.pack("<H", len(stroke))
            for x, y in stroke:
                out += bytes((x, y))
    path.write_bytes(bytes(out))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--data", type=Path, required=True, help="pasta dos downloads, fora do repositório")
    parser.add_argument("--out", type=Path, required=True, help="pasta dos arquivos gerados, fora do repositório")
    args = parser.parse_args()
    for path in (args.data, args.out):
        if path.resolve().is_relative_to(REPO):
            parser.error(f"{path} fica dentro do repositório; use uma pasta fora dele")

    download(args.data)
    kanjidic = read_kanjidic(args.data / "kanjidic2.xml.gz")
    kanjivg = read_kanjivg(args.data / "kanjivg-20260714.xml.gz")

    missing_kana = [k for k in KANA if k not in kanjivg]
    if missing_kana:
        raise SystemExit(f"KanjiVG sem os kana {''.join(missing_kana)}")
    kanji_set = sorted((k for k in kanjidic if k in kanjivg), key=ord)
    print(f"{len(kanjidic)} kanji Jōyō + jinmeiyō; {len(kanji_set)} no KanjiVG; {len(KANA)} kana", file=sys.stderr)

    kanji = {k: {"on": kanjidic[k]["on"], "kun": kanjidic[k]["kun"], "pt": kanjidic[k]["pt"], "en": kanjidic[k]["en"]}
             for k in kanji_set}
    no_meaning = [k for k, v in kanji.items() if not v["pt"] and not v["en"]]
    if no_meaning:
        raise SystemExit(f"kanji sem significado em português nem inglês: {''.join(no_meaning)}")
    print(f"{sum(1 for v in kanji.values() if not v['pt'])} kanji só com inglês", file=sys.stderr)

    words = read_words(args.data / "JMdict_e.gz")
    args.out.mkdir(parents=True, exist_ok=True)
    write_strokes(args.out / "strokes_v1.bin", {c: kanjivg[c] for c in kanji_set + KANA})
    (args.out / "kanji_v1.json").write_text(
        json.dumps({"versao_formato": 1, "fontes": FONTES[:2], "kanji": kanji}, ensure_ascii=False, separators=(",", ":")),
        encoding="utf-8")
    (args.out / "words_v1.json").write_text(
        json.dumps({"versao_formato": 1, "fontes": [FONTES[2]], "palavras": words}, ensure_ascii=False, separators=(",", ":")),
        encoding="utf-8")
    print(f"{len(words)} palavras", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
