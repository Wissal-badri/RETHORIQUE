"""Construit le dictionnaire hors ligne de Rhétorique à partir du Wiktionnaire.

Source : extraction kaikki.org du Wiktionnaire français (licence CC BY-SA 4.0)
  https://kaikki.org/frwiktionary/Français/kaikki.org-dictionary-Français.jsonl.gz

Usage :
  python tool/build_dictionnaire.py <chemin du .jsonl.gz> assets/dico

Sortie :
  assets/dico/index.txt.gz   « forme normalisée<TAB>mot affiché », une ligne par mot, trié
  assets/dico/xx.json.gz     une « tranche » par préfixe normalisé de 2 lettres :
                             { "forme normalisée": [entrées…] }
"""

import gzip
import json
import os
import re
import sys
import unicodedata
from collections import defaultdict

MAX_SENSES = 10
MAX_EXAMPLE_LEN = 260
MAX_ETYM_LEN = 320
MAX_SYN = 8

POS_SKIP = {'name', 'prefix', 'suffix', 'infix', 'interfix', 'circumfix', 'symbol', 'character', 'affix'}

FORM_LABELS = {
    ('masculine', 'singular'): 'Masculin singulier',
    ('masculine', 'plural'): 'Masculin pluriel',
    ('feminine', 'singular'): 'Féminin singulier',
    ('feminine', 'plural'): 'Féminin pluriel',
    ('plural',): 'Pluriel',
    ('singular',): 'Singulier',
    ('feminine',): 'Féminin',
    ('masculine',): 'Masculin',
}

FLEXION_RE = re.compile(
    r'^(?:(?:Masculin|Féminin)\s+)?(?:singulier|pluriel|Pluriel|Singulier|Féminin|Masculin)'
    r'(?:\s+(?:singulier|pluriel))?\s+de\s+(.+?)\.?$'
)
VERB_FORM_RE = re.compile(r'(?:personne|Participe|participe|Infinitif)[^.]*\bde\s+([^\s.,]+(?:\s[^\s.,]+)?)\.?$')


def normaliser(s: str) -> str:
    s = s.lower().replace('œ', 'oe').replace('æ', 'ae').replace('’', "'")
    s = unicodedata.normalize('NFD', s)
    s = ''.join(c for c in s if unicodedata.category(c) != 'Mn')
    return s.strip()


def cle_tranche(norm: str) -> str:
    k = ''
    for c in norm:
        if 'a' <= c <= 'z':
            k += c
        if len(k) == 2:
            break
    if not k:
        return '__'
    return k.ljust(2, '_')


def ipa_principale(entry):
    for s in entry.get('sounds') or []:
        ipa = s.get('ipa')
        if ipa and ipa.startswith('\\'):
            return ipa
    for s in entry.get('sounds') or []:
        if s.get('ipa'):
            return s['ipa']
    return None


def genre(entry):
    tags = set(entry.get('tags') or [])
    if 'masculine' in tags and 'feminine' in tags:
        return 'mf'
    if 'masculine' in tags:
        return 'm'
    if 'feminine' in tags:
        return 'f'
    if 'invariable' in tags:
        return 'inv'
    return None


def formes(entry):
    out = []
    seen = set()
    for f in entry.get('forms') or []:
        form = f.get('form')
        tags = tuple(t for t in (f.get('tags') or []) if t in ('masculine', 'feminine', 'singular', 'plural'))
        if not form or form == entry['word'] or not tags:
            continue
        key = tuple(sorted(tags, key=lambda t: ('masculine', 'feminine', 'singular', 'plural').index(t)))
        label = FORM_LABELS.get(key)
        if not label or (label, form) in seen:
            continue
        seen.add((label, form))
        ipa = (f.get('ipas') or [None])[0]
        out.append([label, form, ipa] if ipa else [label, form])
    return out[:6]


def couper(txt, n):
    txt = re.sub(r'\s+', ' ', txt or '').strip()
    if len(txt) <= n:
        return txt
    cut = txt[:n].rsplit(' ', 1)[0]
    return cut + '…'


def auteur(ref):
    if not ref:
        return None
    return couper(ref.split(',')[0], 60)


def sens(entry):
    out = []
    for s in entry.get('senses') or []:
        glosses = s.get('glosses') or []
        if not glosses:
            continue
        gloss = couper(glosses[-1], 420)
        labels = [t for t in (s.get('raw_tags') or []) if len(t) < 30][:3]
        ex = None
        ref = None
        for e in s.get('examples') or []:
            t = e.get('text')
            if t and len(t) <= MAX_EXAMPLE_LEN:
                ex, ref = t, auteur(e.get('ref'))
                break
        if ex is None:
            for e in s.get('examples') or []:
                if e.get('text'):
                    ex, ref = couper(e['text'], MAX_EXAMPLE_LEN), auteur(e.get('ref'))
                    break
        item = {'d': gloss}
        if labels:
            item['l'] = labels
        if ex:
            item['x'] = ex
            if ref:
                item['r'] = ref
        out.append(item)
        if len(out) >= MAX_SENSES:
            break
    return out


def mots(entry, key):
    out = []
    for s in entry.get(key) or []:
        w = s.get('word')
        if w and w not in out:
            out.append(w)
        if len(out) >= MAX_SYN:
            break
    return out


def est_flexion(entry):
    """Renvoie (lemme, note) si l'entrée n'est qu'une forme fléchie d'un autre mot."""
    title = (entry.get('pos_title') or '').lower()
    senses = entry.get('senses') or []
    if not senses:
        return None
    lemmes = []
    for s in senses:
        fo = s.get('form_of')
        if fo:
            lemmes.append((fo[0].get('word'), (s.get('glosses') or [''])[0]))
            continue
        g = (s.get('glosses') or [''])[0]
        m = FLEXION_RE.match(g) or (VERB_FORM_RE.search(g) if title.startswith('forme') else None)
        if m:
            lemmes.append((m.group(1).strip(' «»'), g))
        else:
            return None
    if not lemmes or not lemmes[0][0]:
        return None
    return lemmes[0][0], couper(lemmes[0][1], 120)


def main():
    src, out_dir = sys.argv[1], sys.argv[2]
    os.makedirs(out_dir, exist_ok=True)
    tranches = defaultdict(lambda: defaultdict(list))
    index = set()
    n_lemmes = n_flex = 0

    with gzip.open(src, 'rt', encoding='utf-8') as fh:
        for line in fh:
            try:
                e = json.loads(line)
            except ValueError:
                continue
            if e.get('lang_code') != 'fr' or e.get('pos') in POS_SKIP:
                continue
            word = e.get('word')
            if not word or len(word) > 40:
                continue
            norm = normaliser(word)
            bucket = tranches[cle_tranche(norm)][norm]

            flex = est_flexion(e)
            if flex:
                lemme, note = flex
                if lemme != word and not any(x.get('v') == lemme for x in bucket):
                    bucket.append({'w': word, 'v': lemme, 'n': note})
                    n_flex += 1
                continue

            ss = sens(e)
            if not ss:
                continue
            item = {'w': word, 'p': e.get('pos_title') or e.get('pos')}
            g = genre(e)
            if g:
                item['g'] = g
            ipa = ipa_principale(e)
            if ipa:
                item['i'] = ipa
            ff = formes(e)
            if ff:
                item['f'] = ff
            item['s'] = ss
            syn = mots(e, 'synonyms')
            if syn:
                item['sy'] = syn
            ant = mots(e, 'antonyms')
            if ant:
                item['an'] = ant
            et = (e.get('etymology_texts') or [None])[0]
            if et:
                item['e'] = couper(et, MAX_ETYM_LEN)
            bucket.append(item)
            index.add(word)
            n_lemmes += 1

    total = 0
    for key, contenu in tranches.items():
        # Les entrées complètes passent avant les simples renvois de forme.
        for norm in contenu:
            contenu[norm].sort(key=lambda x: 'v' in x)
        data = json.dumps(contenu, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
        path = os.path.join(out_dir, f'{key}.json.gz')
        with gzip.open(path, 'wb', compresslevel=9) as out:
            out.write(data)
        total += os.path.getsize(path)

    mots_tries = sorted(index, key=lambda w: (normaliser(w), w))
    path = os.path.join(out_dir, 'index.txt.gz')
    with gzip.open(path, 'wb', compresslevel=9) as out:
        out.write('\n'.join(f'{normaliser(w)}\t{w}' for w in mots_tries).encode('utf-8'))
    total += os.path.getsize(path)

    print(f'lemmes={n_lemmes} flexions={n_flex} tranches={len(tranches)} taille={total / 1e6:.1f} Mo')


if __name__ == '__main__':
    main()
