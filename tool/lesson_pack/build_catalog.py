"""Monta o rascunho do catálogo de conteúdo pronto: kana e os 100 kanji mais frequentes.

Uso (rode fora da pasta dos dados, com -I):

    py -3 -I tool/lesson_pack/build_catalog.py --data <pasta-dos-downloads> --out <rascunho.json>

O quadro de kana é fixo (104 hiragana e os mesmos em katakana). Os kanji são
os de frequência 1 a 100 do KANJIDIC2, com as leituras on e kun, as duas
primeiras acepções em português e uma palavra de exemplo do JMdict: a de 2 ou
mais caracteres que contém o kanji e aparece em mais frases do Tatoeba. O
rascunho traz os significados da palavra em inglês; a tradução para o
português é escrita na montagem (assets/catalog/catalog_ja_v1.json). O script
recusa --data e --out dentro do repositório: os dados baixados ficam fora do git.
"""

from __future__ import annotations

import argparse
import gzip
import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

# Com -I a pasta do script não entra no sys.path; o import de build_pack precisa dela.
sys.path.insert(0, str(Path(__file__).resolve().parent))

import build_pack  # noqa: E402

KANJIDIC = ("kanjidic2.xml.gz", "http://ftp.edrdg.org/pub/Nihongo/kanjidic2.xml.gz")
KANJI_COUNT = 100

# Quadro de kana na ordem do design (KANA-04): 46 básicos, 25 com ゛゜, 33 combinações.
BASIC = list("あいうえおかきくけこさしすせそたちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわをん")
VOICED = list("がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽ")
COMBINED = [k + y for k in "きしちにひみりぎじびぴ" for y in "ゃゅょ"]
HIRAGANA = BASIC + VOICED + COMBINED

# Primeira sílaba sonora -> surda, para tirar a forma com rendaku ("び" sai quando há "ひ").
UNVOICED = dict(zip("がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽ",
                    "かきくけこさしすせそたちつてとはひふへほはひふへほ"))


def to_katakana(text: str) -> str:
    return "".join(chr(ord(c) + 0x60) if "ぁ" <= c <= "ゖ" else c for c in text)


def unique(items: list[str]) -> list[str]:
    seen: set[str] = set()
    return [x for x in items if not (x in seen or seen.add(x))]


def normalize_kun(readings: list[str]) -> list[str]:
    """Tira hífens, junta o okurigana, tira repetidas e as formas com rendaku."""
    forms = unique([r.replace("-", "").replace(".", "") for r in readings])
    return [f for f in forms if not (f[0] in UNVOICED and UNVOICED[f[0]] + f[1:] in forms)]


def lower_first(text: str) -> str:
    """Primeira letra minúscula ("País" -> "país"); sigla fica como está ("EUA")."""
    return text if text[1:2].isupper() else text[:1].lower() + text[1:]


def is_word(text: str) -> bool:
    """Só kanji e kana: tira exemplos com algarismos ou letras (１０００円)."""
    return all(build_pack._is_kanji(c) or "ぁ" <= c <= "ヿ" for c in text)


def read_kanjidic(path: Path) -> list[dict]:
    """Os kanji com <freq> 1 a KANJI_COUNT, em ordem de frequência."""
    with gzip.open(path, "rb") as f:
        root = ET.parse(f).getroot()
    out = []
    for ch in root.iter("character"):
        freq = ch.findtext("misc/freq")
        if not freq or int(freq) > KANJI_COUNT:
            continue
        group = ch.find("reading_meaning/rmgroup")
        readings = group.findall("reading") if group is not None else []
        meanings_pt = [m.text for m in group.findall("meaning") if m.get("m_lang") == "pt"] if group is not None else []
        meanings_en = [m.text for m in group.findall("meaning") if m.get("m_lang") is None] if group is not None else []
        out.append({
            "kanji": ch.findtext("literal"),
            "frequencia": int(freq),
            "significado": "; ".join(lower_first(m) for m in meanings_pt[:2]),
            "significados_en": meanings_en,
            "on": unique([r.text.replace("-", "") for r in readings if r.get("r_type") == "ja_on"]),
            "kun": normalize_kun([r.text for r in readings if r.get("r_type") == "ja_kun"]),
        })
    out.sort(key=lambda k: k["frequencia"])
    return out


def attach_examples(kanji: list[dict], entries: list[dict], used: dict[int, dict[int, bool]]) -> None:
    """A palavra de 2+ caracteres com o kanji que aparece em mais frases do Tatoeba."""
    cands = [c for e in entries if (c := build_pack.candidate(e)) and len(c["escrita"]) >= 2 and is_word(c["escrita"])]
    for c in cands:
        c["frases_tatoeba"] = len(used.get(c["seq"], {}))
    cands.sort(key=lambda c: (-c["frases_tatoeba"], c["nf"], c["seq"]))
    for k in kanji:
        best = next((c for c in cands if k["kanji"] in c["escrita"]), None)
        if best is None:
            continue
        k["exemplo"] = {
            "escrita": best["escrita"],
            "kana": best["kana"],
            "significados": best["significados"],
            "frases_tatoeba": best["frases_tatoeba"],
        }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--data", type=Path, required=True, help="pasta dos downloads, fora do repositório")
    parser.add_argument("--out", type=Path, required=True, help="arquivo do rascunho, fora do repositório")
    args = parser.parse_args()
    for path in (args.data, args.out):
        if path.resolve().is_relative_to(build_pack.REPO):
            parser.error(f"{path} fica dentro do repositório; use uma pasta fora dele")

    build_pack.SOURCES.setdefault(*KANJIDIC)
    build_pack.download(args.data)
    kanji = read_kanjidic(args.data / KANJIDIC[0])
    entries = build_pack.read_jmdict(args.data / "JMdict_e.gz")
    used = build_pack.usage(entries, build_pack.read_indices(args.data / "jpn_indices.tar.bz2"))
    attach_examples(kanji, entries, used)

    draft = {"hiragana": HIRAGANA, "katakana": [to_katakana(k) for k in HIRAGANA], "kanji": kanji}
    args.out.write_text(json.dumps(draft, ensure_ascii=False, indent=1), encoding="utf-8")
    missing = [k["kanji"] for k in kanji if "exemplo" not in k or not k["significado"]]
    print(f"{len(HIRAGANA)} kana; {len(kanji)} kanji; sem exemplo ou significado: {missing}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
