"""Monta o rascunho do pacote de lições a partir do JMdict e do Tatoeba.

Uso (rode fora da pasta dos dados, com -I):

    py -3 -I tool/lesson_pack/build_pack.py --data <pasta-dos-downloads> --out <rascunho.json>

O script baixa os arquivos que faltam em --data, escolhe as palavras e
expressões com as marcas de frequência do JMdict, ordena pelo número de
frases do Tatoeba em que cada uma aparece (os índices japoneses do Tatoeba
ligam cada frase às palavras do JMdict) e escolhe uma frase curta para cada
uma, de preferência com tradução em português. O rascunho tem os
significados em inglês; as traduções para o português são escritas depois,
no pacote final (assets/lessons/pack_ja_v1.json). O script recusa --data e
--out dentro do repositório: os dados baixados ficam fora do git.
"""

from __future__ import annotations

import argparse
import bz2
import gzip
import json
import re
import sys
import tarfile
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

SOURCES = {
    "JMdict_e.gz": "http://ftp.edrdg.org/pub/Nihongo/JMdict_e.gz",
    "jpn_sentences.tsv.bz2": "https://downloads.tatoeba.org/exports/per_language/jpn/jpn_sentences.tsv.bz2",
    "por_sentences.tsv.bz2": "https://downloads.tatoeba.org/exports/per_language/por/por_sentences.tsv.bz2",
    "eng_sentences.tsv.bz2": "https://downloads.tatoeba.org/exports/per_language/eng/eng_sentences.tsv.bz2",
    "links.tar.bz2": "https://downloads.tatoeba.org/exports/links.tar.bz2",
    "jpn_indices.tar.bz2": "https://downloads.tatoeba.org/exports/jpn_indices.tar.bz2",
}

# Marcas de frequência do JMdict usadas na escolha (design.md).
FREQ_MARKS = {"news1", "ichi1", "spec1"}
NF = re.compile(r"^nf(\d\d)$")
# Classes que não viram palavra de lição sozinhas: sufixos, prefixos, contadores...
SKIP_POS = {"suf", "pref", "ctr", "n-suf", "n-pref", "unc"}
# Gramática (partículas, auxiliares, cópula): fora, mesmo junto com outra classe.
GRAMMAR_POS = {"prt", "aux", "aux-v", "aux-adj", "cop"}
SKIP_MISC = {"arch", "obs", "vulg", "X", "derog", "rare", "sens"}
EXPRESSION_POS = {"exp", "int"}  # expressões entram marcadas no rascunho
REPO = Path(__file__).resolve().parents[2]
XML_ENTITIES = {"amp", "lt", "gt", "quot", "apos"}
MAX_SENTENCE = 20  # caracteres; frases curtas e simples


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


def read_jmdict(path: Path) -> list[dict]:
    """Entradas do JMdict com as entidades trocadas pelo código (n, v5r, uk...)."""
    with gzip.open(path, "rt", encoding="utf-8") as f:
        text = f.read()
    # Sem o DTD, as entidades não expandem: cada &n; vira o código "n".
    text = re.sub(r"<!DOCTYPE.*?\]>", "", text, count=1, flags=re.S)
    text = re.sub(r"&([\w-]+);", lambda m: m.group(0) if m.group(1) in XML_ENTITIES else m.group(1), text)
    root = ET.fromstring(text)
    entries = []
    for e in root.iter("entry"):
        entries.append({
            "seq": int(e.findtext("ent_seq")),
            "k": [{"text": k.findtext("keb"), "pri": [p.text for p in k.findall("ke_pri")],
                   "inf": [i.text for i in k.findall("ke_inf")]} for k in e.findall("k_ele")],
            "r": [{"text": r.findtext("reb"), "pri": [p.text for p in r.findall("re_pri")],
                   "nokanji": r.find("re_nokanji") is not None,
                   "restr": [x.text for x in r.findall("re_restr")]} for r in e.findall("r_ele")],
            "senses": [{"pos": [p.text for p in s.findall("pos")], "misc": [m.text for m in s.findall("misc")],
                        "gloss": [g.text for g in s.findall("gloss")]} for s in e.findall("sense")],
        })
    return entries


def marks_of(pri: list[str]) -> tuple[int, set[str]]:
    nf = min((int(m.group(1)) for p in pri if (m := NF.match(p))), default=99)
    return nf, set(pri) & (FREQ_MARKS | {"spec2", "news2", "ichi2", "gai1"})


def candidate(entry: dict) -> dict | None:
    if not entry["senses"]:
        return None
    first = entry["senses"][0]
    pos = first["pos"]
    if not pos or all(p in SKIP_POS for p in pos) or set(pos) & GRAMMAR_POS or set(first["misc"]) & SKIP_MISC:
        return None

    # O JMdict lista primeiro a forma e a leitura mais comuns.
    kanji = [k for k in entry["k"] if not ({"iK", "oK", "ateji", "rK", "sK", "io"} & set(k["inf"]))]
    best_k = kanji[0] if kanji else None
    readings = [r for r in entry["r"] if not r["nokanji"] and (best_k is None or not r["restr"] or best_k["text"] in r["restr"])]
    if not readings:
        return None
    best_r = readings[0]

    pri = (best_k["pri"] if best_k else []) + best_r["pri"]
    nf, marks = marks_of(pri)
    if nf == 99 and not marks & FREQ_MARKS:
        return None
    usually_kana = "uk" in first["misc"] or best_k is None
    writing = best_r["text"] if usually_kana else best_k["text"]
    if len(writing) < 2 and usually_kana:
        return None
    return {
        "seq": entry["seq"],
        "escrita": writing,
        "kana": best_r["text"],
        "classe": pos,
        "marcas": sorted(marks | ({f"nf{nf:02d}"} if nf < 99 else set())),
        "nf": nf,
        "expressao": bool(set(pos) & EXPRESSION_POS),
        "significados": [g for s in entry["senses"][:3] for g in s["gloss"]][:6],
    }


def read_indices(path: Path) -> list[tuple[int, list[tuple[str, str | None, int | None, bool]]]]:
    """Índices japoneses do Tatoeba: por frase, (palavra, leitura, nº JMdict, bom exemplo)."""
    token = re.compile(r"^([^(\[{~]+)(?:\(([^)]*)\))?(?:\[\d+\])?(?:\{[^}]*\})?(~)?$")
    out = []
    with tarfile.open(path, mode="r|bz2") as tar:
        for member in tar:
            if not member.isfile() or not member.name.endswith("jpn_indices.csv"):
                continue
            for raw in tar.extractfile(member):
                parts = raw.decode("utf-8").rstrip("\n").split("\t")
                if len(parts) < 3 or not parts[0].isdigit():
                    continue
                words = []
                for t in parts[2].split(" "):
                    m = token.match(t)
                    if not m:
                        continue
                    head, inside, good = m.group(1), m.group(2), m.group(3) is not None
                    seq = int(inside[1:]) if inside and inside.startswith("#") and inside[1:].isdigit() else None
                    reading = inside if inside and seq is None else None
                    words.append((head, reading, seq, good))
                out.append((int(parts[0]), words))
            break
    return out


def usage(entries: list[dict], indices) -> dict[int, dict[int, bool]]:
    """Por entrada do JMdict, as frases em que ela aparece (frase -> bom exemplo)."""
    by_seq = {e["seq"]: e for e in entries}
    by_form: dict[str, list[dict]] = {}
    for e in entries:
        for form in {k["text"] for k in e["k"]} | {r["text"] for r in e["r"]}:
            by_form.setdefault(form, []).append(e)

    def strength(e: dict) -> tuple:
        pri = [p for k in e["k"] for p in k["pri"]] + [p for r in e["r"] for p in r["pri"]]
        nf, marks = marks_of(pri)
        return (len(marks), -nf, -e["seq"])

    seen: dict[int, dict[int, bool]] = {}
    for sid, words in indices:
        for head, reading, seq, good in words:
            if seq is not None:
                found = [by_seq[seq]] if seq in by_seq else []
            else:
                found = by_form.get(head, [])
                if reading:
                    found = [e for e in found if reading in {r["text"] for r in e["r"]}]
                # Palavra escrita em kana: vale a entrada que se escreve em kana (は partícula, não 葉).
                if found and not any(_is_kanji(ch) for ch in head):
                    plain = [e for e in found if not e["k"] or set(e["senses"][0]["pos"]) & GRAMMAR_POS]
                    usually_kana = [e for e in found if "uk" in e["senses"][0]["misc"]]
                    found = plain or usually_kana or found
            if not found:
                continue
            e = max(found, key=strength)
            sentences = seen.setdefault(e["seq"], {})
            sentences[sid] = sentences.get(sid, False) or good
    return seen


def _is_kanji(ch: str) -> bool:
    return "一" <= ch <= "鿿" or ch == "々"


def select(entries: list[dict], used: dict[int, dict[int, bool]], count: int,
           skip: frozenset[tuple[str, str]] = frozenset()) -> tuple[list[dict], list[dict]]:
    """As [count] entradas com marca de frequência que mais aparecem no Tatoeba, e a reserva.

    A reserva traz as 200 seguintes e todas as expressões com pelo menos 5 frases,
    para a montagem trocar padrões de gramática por expressões do dia a dia.
    As palavras de [skip] (escrita, kana) saem antes da escolha, da lista e da reserva.
    """
    cands = [c for e in entries if (c := candidate(e))]
    for c in cands:
        c["frases_tatoeba"] = len(used.get(c["seq"], {}))
    cands.sort(key=lambda c: (-c["frases_tatoeba"], c["nf"], c["seq"]))
    chosen, reserve, seen = [], [], set()
    for c in cands:
        if c["escrita"] in seen:
            continue
        seen.add(c["escrita"])
        if (c["escrita"], c["kana"]) in skip:
            continue
        if len(chosen) < count:
            chosen.append(c)
        elif len(reserve) < 200 or (c["expressao"] and c["frases_tatoeba"] >= 5):
            reserve.append(c)
    return chosen, reserve


def read_sentences(path: Path, keep=lambda sid, text: True) -> dict[int, str]:
    out = {}
    with bz2.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            parts = line.rstrip("\n").split("\t")
            if len(parts) < 3:
                continue
            sid, text = int(parts[0]), parts[2]
            if keep(sid, text):
                out[sid] = text
    return out


def read_links(path: Path, japanese: set[int]) -> dict[int, list[int]]:
    """Ligações a partir das frases japonesas curtas; o tar é lido sem extrair."""
    links: dict[int, list[int]] = {}
    with tarfile.open(path, mode="r|bz2") as tar:
        for member in tar:
            if not member.isfile() or not member.name.endswith("links.csv"):
                continue
            f = tar.extractfile(member)
            for raw in f:
                a, _, b = raw.decode("utf-8").rstrip("\n").partition("\t")
                if a.isdigit() and int(a) in japanese and b.isdigit():
                    links.setdefault(int(a), []).append(int(b))
            break
    return links


def attach_examples(chosen: list[dict], used: dict[int, dict[int, bool]], data: Path) -> None:
    """Frase curta em que a palavra aparece: com português primeiro, depois com inglês."""
    jpn = read_sentences(data / "jpn_sentences.tsv.bz2", lambda sid, t: len(t) <= MAX_SENTENCE)
    links = read_links(data / "links.tar.bz2", set(jpn))
    wanted = {t for ts in links.values() for t in ts}
    por = read_sentences(data / "por_sentences.tsv.bz2", lambda sid, t: sid in wanted)
    eng = read_sentences(data / "eng_sentences.tsv.bz2", lambda sid, t: sid in wanted)
    for c in chosen:
        options = []
        for sid, good in used.get(c["seq"], {}).items():
            if sid not in jpn:
                continue
            pt = min((t for t in links.get(sid, []) if t in por), default=None)
            en = min((t for t in links.get(sid, []) if t in eng), default=None)
            if pt is None and en is None:
                continue
            # Português antes de inglês; bom exemplo (~) antes; frase curta antes.
            options.append(((pt is None, not good, len(jpn[sid]), sid), sid, pt, en))
        if not options:
            continue
        options.sort()
        _, sid, pt, en = options[0]
        c["exemplo_id"], c["exemplo"] = sid, jpn[sid]
        c["exemplo_pt"] = por[pt] if pt is not None else None
        c["exemplo_en"] = eng[en] if en is not None else None
        c["outras_frases"] = [
            {"id": o[1], "frase": jpn[o[1]], "pt": por.get(o[2]) if o[2] else None, "en": eng.get(o[3]) if o[3] else None}
            for o in options[1:4]
        ]


def read_skip(paths: list[Path]) -> frozenset[tuple[str, str]]:
    """Pares (escrita, kana) das palavras dos pacotes prontos passados em --skip."""
    pairs = set()
    for path in paths:
        pack = json.loads(path.read_text(encoding="utf-8"))
        for lesson in pack["licoes"]:
            for w in lesson["palavras"]:
                pairs.add((w["escrita"], w["kana"]))
    return frozenset(pairs)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--data", type=Path, required=True, help="pasta dos downloads, fora do repositório")
    parser.add_argument("--out", type=Path, required=True, help="arquivo do rascunho, fora do repositório")
    parser.add_argument("--count", type=int, default=300)
    parser.add_argument("--skip", type=Path, action="append", default=[],
                        help="pacote pronto cujas palavras (escrita e kana) ficam de fora; repetível")
    args = parser.parse_args()
    for path in (args.data, args.out):
        if path.resolve().is_relative_to(REPO):
            parser.error(f"{path} fica dentro do repositório; use uma pasta fora dele")

    download(args.data)
    entries = read_jmdict(args.data / "JMdict_e.gz")
    used = usage(entries, read_indices(args.data / "jpn_indices.tar.bz2"))
    chosen, reserve = select(entries, used, args.count, read_skip(args.skip))
    attach_examples(chosen + reserve, used, args.data)
    for i, c in enumerate(chosen + reserve, 1):
        c["ordem"] = i
        del c["nf"]
    draft = {"itens": chosen, "reserva": reserve}
    args.out.write_text(json.dumps(draft, ensure_ascii=False, indent=1), encoding="utf-8")
    with_pt = sum(1 for c in chosen if c.get("exemplo_pt"))
    with_any = sum(1 for c in chosen if c.get("exemplo"))
    print(f"{len(chosen)} itens; {with_any} com frase, {with_pt} com tradução em português", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
