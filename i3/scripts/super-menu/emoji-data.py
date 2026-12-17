#!/usr/bin/env python3
# Gera o TSV de emojis do submenu Emoji do super menu.
#
# Lê os dicionários do IBus (pt e en), junta descrição/anotações localizadas,
# acrescenta versões sem acento para busca, puxa os shortcodes do Slack/GitHub
# (`emoji-shortcodes.tsv`, extraído de github.com/iamcal/emoji-data) e escreve
# emoji<TAB>descrição<TAB>shortcode<TAB>meta no stdout. O emoji.sh cacheia o
# resultado em ~/.cache/super-menu/emoji.tsv — o dicionário do IBus é binário
# e não é lido pelo rofi diretamente.
#
# Uso: python3 emoji-data.py > ~/.cache/super-menu/emoji.tsv

import os
import re
import unicodedata

import gi

gi.require_version("IBus", "1.0")
from gi.repository import IBus  # noqa: E402

DIR = os.path.dirname(os.path.abspath(__file__))
DICT_PT = "/usr/share/ibus/dicts/emoji-pt.dict"
DICT_EN = "/usr/share/ibus/dicts/emoji-en.dict"
SHORTCODES = os.path.join(DIR, "emoji-shortcodes.tsv")


def carrega_shortcodes():
    mapa = {}
    if not os.path.exists(SHORTCODES):
        return mapa
    with open(SHORTCODES, encoding="utf-8") as arquivo:
        for linha in arquivo:
            emoji, _, codigos = linha.rstrip("\n").partition("\t")
            if emoji and codigos:
                mapa[emoji] = codigos.split()
    return mapa


def limpa(texto):
    """Remove tabs/quebras/separadores do protocolo do rofi."""
    return re.sub(r"[\x00-\x1f\x7f]+", " ", str(texto)).strip()


def sem_acento(texto):
    return "".join(
        c for c in unicodedata.normalize("NFKD", texto) if not unicodedata.combining(c)
    )


def carrega(caminho):
    dados = {}
    for item in IBus.EmojiData.load(caminho) or []:
        emoji = limpa(item.get_emoji())
        if not emoji:
            continue
        dados[emoji] = {
            "descricao": limpa(item.get_description() or ""),
            "anotacoes": [limpa(a) for a in (item.get_annotations() or []) if limpa(a)],
            "categoria": limpa(item.get_category() or ""),
        }
    return dados


def main():
    pt = carrega(DICT_PT)
    en = carrega(DICT_EN)
    shortcodes = carrega_shortcodes()

    # Ordem do dicionário pt (já agrupada por categoria); itens só em inglês
    # entram no fim. O IBus guarda as variantes de tom de pele como entradas
    # separadas — ficam no picker, com a descrição indicando a variante.
    ordem = list(pt.keys()) + [e for e in en.keys() if e not in pt]

    for emoji in ordem:
        p = pt.get(emoji)
        i = en.get(emoji)
        descricao = (p and p["descricao"]) or (i and i["descricao"]) or ""
        if not descricao:
            continue

        codigos = shortcodes.get(emoji, [])
        palavras = list(codigos)
        for origem in (p, i):
            if not origem:
                continue
            for texto in [origem["descricao"], origem["categoria"], *origem["anotacoes"]]:
                for parte in [texto, sem_acento(texto)]:
                    for palavra in parte.split():
                        palavra = limpa(palavra).lower()
                        if palavra and palavra not in palavras:
                            palavras.append(palavra)

        # Na lista visível só o primeiro shortcode; todos vão para a busca.
        print(
            "\t".join(
                (emoji, descricao, codigos[0] if codigos else "", " ".join(palavras))
            )
        )


if __name__ == "__main__":
    main()
