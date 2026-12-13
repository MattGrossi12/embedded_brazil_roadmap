"""Consolida os JSONL de pesquisa (dados_brutos_claude/*.jsonl), deduplica,
agrupa unidades da mesma empresa num raio de 50 km e gera a planilha
empresas_sistemas_embarcados_brasil_claude.xlsx.
"""
import glob
import json
import math
import os
import re
import sys
import unicodedata
from collections import defaultdict, Counter

from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.table import Table, TableStyleInfo

BASE = os.path.dirname(os.path.abspath(__file__))
RAW = os.environ.get("RAW_DIR", os.path.join(BASE, "dados_brutos_claude"))
OUT = os.environ.get("OUT_FILE", os.path.join(BASE, "empresas_sistemas_embarcados_brasil_claude.xlsx"))
RAIO_KM = 50.0

REGIAO = {
    **dict.fromkeys(["AC", "AP", "AM", "PA", "RO", "RR", "TO"], "Norte"),
    **dict.fromkeys(["AL", "BA", "CE", "MA", "PB", "PE", "PI", "RN", "SE"], "Nordeste"),
    **dict.fromkeys(["DF", "GO", "MT", "MS"], "Centro-Oeste"),
    **dict.fromkeys(["ES", "MG", "RJ", "SP"], "Sudeste"),
    **dict.fromkeys(["PR", "RS", "SC"], "Sul"),
}
UFS = sorted(REGIAO)

# Apelidos manuais: chave normalizada -> chave canônica (preenchido após revisar os dados)
ALIAS = {}
ALIAS_FILE = os.path.join(BASE, "dados_brutos_claude", "aliases_claude.json")
if os.path.exists(ALIAS_FILE):
    ALIAS = json.load(open(ALIAS_FILE, encoding="utf-8"))

SUFIXOS = r"\b(ltda|ltd|s\.?a\.?|sa|eireli|me|epp|s/a|inc|corp|do brasil|brasil|industria|comercio|ind|com|e)\b"


def strip_acc(s):
    return "".join(c for c in unicodedata.normalize("NFKD", s) if not unicodedata.combining(c))


def chave_empresa(nome):
    s = strip_acc(nome or "").lower()
    s = re.sub(r"\(.*?\)", " ", s)
    s = s.replace("&", " ")
    s = re.sub(r"[^a-z0-9/ .-]", " ", s)
    s = re.sub(SUFIXOS, " ", s)
    s = re.sub(r"[^a-z0-9]", "", s)
    return ALIAS.get(s, s)


def chave_cidade(c):
    return re.sub(r"[^a-z]", "", strip_acc(c or "").lower())


def hav(a, b):
    lat1, lon1, lat2, lon2 = map(math.radians, (a[0], a[1], b[0], b[1]))
    d = math.sin((lat2 - lat1) / 2) ** 2 + math.cos(lat1) * math.cos(lat2) * math.sin((lon2 - lon1) / 2) ** 2
    return 6371.0 * 2 * math.asin(math.sqrt(d))


CONF_RANK = {"Alta": 3, "Média": 2, "Media": 2, "Baixa": 1}
TIPO_RANK = {"Matriz": 0, "Fábrica": 1, "Centro de P&D": 2, "Filial": 3, "Escritório": 4}
PORTE_RANK = {"Multinacional": 5, "Grande": 4, "Média": 3, "Pequena": 2, "Micro": 1, "Desconhecido": 0}


def carregar():
    regs, ruins = [], 0
    for fn in sorted(glob.glob(os.path.join(RAW, "*.jsonl"))):
        origem = os.path.basename(fn)
        with open(fn, encoding="utf-8", errors="replace") as f:
            for ln in f:
                ln = ln.strip().rstrip(",")
                if not ln or ln in ("[", "]"):
                    continue
                try:
                    r = json.loads(ln)
                except Exception:
                    ruins += 1
                    continue
                if not isinstance(r, dict) or not r.get("empresa") or not r.get("cidade"):
                    ruins += 1
                    continue
                r["_arquivo"] = origem
                regs.append(r)
    return regs, ruins


def limpar(regs):
    out = []
    for r in regs:
        r = {k: (v.strip() if isinstance(v, str) else v) for k, v in r.items()}
        r["uf"] = (r.get("uf") or "").upper()[:2]
        if r["uf"] not in REGIAO:
            continue
        try:
            r["lat"], r["lon"] = float(r.get("lat")), float(r.get("lon"))
        except Exception:
            r["lat"] = r["lon"] = None
        if r["lat"] is not None and not (-34.5 < r["lat"] < 5.5 and -74.5 < r["lon"] < -34.0):
            r["lat"] = r["lon"] = None
        r["confianca"] = {"Media": "Média"}.get(r.get("confianca"), r.get("confianca") or "Baixa")
        r["_ek"] = chave_empresa(r["empresa"])
        r["_ck"] = (chave_cidade(r["cidade"]), r["uf"])
        out.append(r)
    # coordenada canônica por município = mediana das informadas; corrige desvios > 30 km
    por_cid = defaultdict(list)
    for r in out:
        if r["lat"] is not None:
            por_cid[r["_ck"]].append((r["lat"], r["lon"]))
    med = {}
    for k, pts in por_cid.items():
        la = sorted(p[0] for p in pts)[len(pts) // 2]
        lo = sorted(p[1] for p in pts)[len(pts) // 2]
        med[k] = (la, lo)
    corrigidos = sem = 0
    for r in out:
        m = med.get(r["_ck"])
        if m is None:
            sem += 1
            continue
        if r["lat"] is None or hav((r["lat"], r["lon"]), m) > 30:
            corrigidos += 1
        r["lat"], r["lon"] = m
    return [r for r in out if r["lat"] is not None], corrigidos, sem


def dedup_sites(regs):
    """Mesma empresa + mesmo município = um site."""
    g = defaultdict(list)
    for r in regs:
        g[(r["_ek"], r["_ck"])].append(r)
    sites = []
    for _, rs in g.items():
        rs.sort(key=lambda x: (-CONF_RANK.get(x["confianca"], 0), TIPO_RANK.get(x.get("tipo_unidade"), 9)))
        base = dict(rs[0])
        for campo in ("razao_social", "cnpj", "cnae", "site", "descricao", "segmento", "categoria"):
            if not base.get(campo):
                base[campo] = next((x.get(campo) for x in rs if x.get(campo)), "")
        base["tipo_unidade"] = min((x.get("tipo_unidade") or "Filial" for x in rs), key=lambda t: TIPO_RANK.get(t, 9))
        base["fonte"] = " | ".join(dict.fromkeys(x.get("fonte") for x in rs if x.get("fonte")))
        base["_arquivo"] = ", ".join(sorted({x["_arquivo"] for x in rs}))
        sites.append(base)
    return sites


def agrupar(sites):
    """Por empresa: âncora = site prioritário (Matriz > Fábrica > P&D > Filial);
    todos os sites ainda livres a <= 50 km da âncora entram na mesma unidade.
    (Agrupamento por âncora evita encadeamentos que ultrapassem 50 km.)"""
    por_emp = defaultdict(list)
    for s in sites:
        por_emp[s["_ek"]].append(s)
    unidades = []
    for ek, ss in por_emp.items():
        livres = sorted(ss, key=lambda s: (TIPO_RANK.get(s.get("tipo_unidade"), 9), -CONF_RANK.get(s["confianca"], 0), s["cidade"]))
        while livres:
            anc = livres[0]
            grupo = [s for s in livres if hav((anc["lat"], anc["lon"]), (s["lat"], s["lon"])) <= RAIO_KM]
            livres = [s for s in livres if s not in grupo]
            unidades.append((anc, grupo))
    return unidades


def juntar(vals, sep="; "):
    itens = []
    for v in vals:
        for p in re.split(r"\s*[;,]\s*", v or ""):
            if p and p not in itens:
                itens.append(p)
    return sep.join(itens)


def nome_exibicao(ss):
    c = Counter(s["empresa"] for s in ss)
    return max(c, key=lambda n: (c[n], -len(n)))


def main():
    regs, ruins = carregar()
    regs, corrigidos, sem = limpar(regs)
    sites = dedup_sites(regs)
    unidades = agrupar(sites)

    nomes = {}
    for ek in {s["_ek"] for s in sites}:
        nomes[ek] = nome_exibicao([s for s in sites if s["_ek"] == ek])

    linhas = []
    for anc, grupo in unidades:
        linhas.append({
            "empresa": nomes[anc["_ek"]],
            "cidade": anc["cidade"], "uf": anc["uf"], "regiao": REGIAO[anc["uf"]],
            "lat": round(anc["lat"], 3), "lon": round(anc["lon"], 3),
            "n_sites": len(grupo),
            "cidades": "; ".join(dict.fromkeys(f'{s["cidade"]}/{s["uf"]}' for s in grupo)),
            "tipos": juntar([s.get("tipo_unidade") for s in grupo]),
            "categoria": juntar([s.get("categoria") for s in grupo]),
            "segmento": juntar([s.get("segmento") for s in grupo]),
            "descricao": next((s["descricao"] for s in grupo if s.get("descricao")), ""),
            "site": next((s["site"] for s in grupo if s.get("site")), ""),
            "porte": max((s.get("porte") or "Desconhecido" for s in grupo), key=lambda p: PORTE_RANK.get(p, 0)),
            "razao_social": next((s["razao_social"] for s in grupo if s.get("razao_social")), ""),
            "cnpj": next((s["cnpj"] for s in grupo if s.get("cnpj")), ""),
            "confianca": max((s["confianca"] for s in grupo), key=lambda c: CONF_RANK.get(c, 0)),
            "fontes": " | ".join(dict.fromkeys(f for s in grupo for f in (s.get("fonte") or "").split(" | ") if f)),
            "_grupo": grupo, "_ek": anc["_ek"],
        })
    linhas.sort(key=lambda l: (l["regiao"], l["uf"], strip_acc(l["empresa"]).lower(), l["cidade"]))
    for i, l in enumerate(linhas, 1):
        l["id"] = f"U{i:04d}"
    n_unid_emp = Counter(l["_ek"] for l in linhas)

    # ---------------- planilha ----------------
    wb = Workbook()
    F = "Arial"
    hdr_font = Font(name=F, bold=True, color="FFFFFF", size=10)
    hdr_fill = PatternFill("solid", fgColor="1F4E78")
    body = Font(name=F, size=10)
    thin = Side(style="thin", color="BFBFBF")

    def cabecalho(ws, cols, widths, row=1):
        for j, (c, w) in enumerate(zip(cols, widths), 1):
            cell = ws.cell(row=row, column=j, value=c)
            cell.font, cell.fill = hdr_font, hdr_fill
            cell.alignment = Alignment(wrap_text=True, vertical="center", horizontal="center")
            cell.border = Border(bottom=thin)
            ws.column_dimensions[get_column_letter(j)].width = w
        ws.row_dimensions[row].height = 30
        ws.freeze_panes = ws.cell(row=row + 1, column=3)

    def tabela(ws, nome, ncols, nrows, row0=1):
        ref = f"A{row0}:{get_column_letter(ncols)}{row0 + nrows}"
        t = Table(displayName=nome, ref=ref)
        t.tableStyleInfo = TableStyleInfo(name="TableStyleLight9", showRowStripes=True)
        ws.add_table(t)

    # 1) Unidades agrupadas
    ws = wb.active
    ws.title = "Unidades_Agrupadas"
    cols = ["ID Unidade", "Empresa", "Cidade-sede da unidade", "UF", "Região", "Latitude", "Longitude",
            "Nº de sites agrupados (≤50 km)", "Municípios agrupados", "Tipo(s) de unidade", "Categoria",
            "Segmento(s)", "Descrição (embarcados)", "Site", "Porte", "Razão social", "CNPJ",
            "Confiança", "Nº de unidades da empresa no Brasil", "Fontes"]
    widths = [10, 30, 22, 5, 13, 9, 9, 12, 34, 18, 26, 30, 60, 32, 13, 32, 19, 10, 12, 60]
    cabecalho(ws, cols, widths)
    for i, l in enumerate(linhas, 2):
        vals = [l["id"], l["empresa"], l["cidade"], l["uf"], l["regiao"], l["lat"], l["lon"], l["n_sites"],
                l["cidades"], l["tipos"], l["categoria"], l["segmento"], l["descricao"], l["site"], l["porte"],
                l["razao_social"], l["cnpj"], l["confianca"], n_unid_emp[l["_ek"]], l["fontes"]]
        for j, v in enumerate(vals, 1):
            c = ws.cell(row=i, column=j, value=v)
            c.font = body
            c.alignment = Alignment(vertical="top", wrap_text=j in (9, 13))
        if l["site"]:
            ws.cell(row=i, column=14).hyperlink = l["site"]
    tabela(ws, "UnidadesAgrupadas", len(cols), len(linhas))
    n_lin = len(linhas) + 1

    # 2) Sites detalhados
    ws2 = wb.create_sheet("Sites_Detalhados")
    cols2 = ["ID Unidade", "Empresa (como encontrada)", "Município", "UF", "Região", "Latitude", "Longitude",
             "Distância até a sede da unidade (km)", "Tipo de unidade", "Categoria", "Segmento", "Descrição",
             "Site", "Porte", "Razão social", "CNPJ", "CNAE", "Confiança", "Fonte", "Arquivo de origem"]
    widths2 = [10, 30, 22, 5, 13, 9, 9, 12, 16, 26, 30, 60, 32, 13, 32, 19, 12, 10, 60, 28]
    cabecalho(ws2, cols2, widths2)
    r = 2
    for l in linhas:
        anc = l["_grupo"][0]
        for s in l["_grupo"]:
            vals = [l["id"], s["empresa"], s["cidade"], s["uf"], REGIAO[s["uf"]], round(s["lat"], 3), round(s["lon"], 3),
                    round(hav((l["lat"], l["lon"]), (s["lat"], s["lon"])), 1), s.get("tipo_unidade", ""),
                    s.get("categoria", ""), s.get("segmento", ""), s.get("descricao", ""), s.get("site", ""),
                    s.get("porte", ""), s.get("razao_social", ""), s.get("cnpj", ""), s.get("cnae", ""), s["confianca"],
                    s.get("fonte", ""), s["_arquivo"]]
            for j, v in enumerate(vals, 1):
                c = ws2.cell(row=r, column=j, value=v)
                c.font = body
                c.alignment = Alignment(vertical="top")
            r += 1
    tabela(ws2, "SitesDetalhados", len(cols2), r - 2)

    # 3) Resumo (fórmulas sobre a aba principal)
    ws3 = wb.create_sheet("Resumo")
    rng_uf = f"Unidades_Agrupadas!$D$2:$D${n_lin}"
    rng_reg = f"Unidades_Agrupadas!$E$2:$E${n_lin}"
    rng_n = f"Unidades_Agrupadas!$H$2:$H${n_lin}"
    rng_cat = f"Unidades_Agrupadas!$K$2:$K${n_lin}"
    rng_conf = f"Unidades_Agrupadas!$R$2:$R${n_lin}"
    rng_emp = f"Unidades_Agrupadas!$B$2:$B${n_lin}"
    ws3["A1"] = "Resumo — Empresas de sistemas embarcados no Brasil (pesquisa Claude)"
    ws3["A1"].font = Font(name=F, bold=True, size=13)
    kpis = [
        ("Unidades (após agrupamento ≤50 km)", f"=COUNTA({rng_emp})"),
        ("Sites/endereços individuais encontrados", f"=SUM({rng_n})"),
        ("Empresas distintas", f"=SUMPRODUCT(1/COUNTIF({rng_emp},{rng_emp}))"),
        ("Unidades com confiança Alta", f'=COUNTIF({rng_conf},"Alta")'),
    ]
    for i, (k, f) in enumerate(kpis, 3):
        ws3.cell(row=i, column=1, value=k).font = Font(name=F, bold=True, size=10)
        c = ws3.cell(row=i, column=2, value=f)
        c.font, c.number_format = body, "#,##0"

    def bloco(row, titulo, itens, rng, col=1):
        ws3.cell(row=row, column=col, value=titulo).font = Font(name=F, bold=True, size=11)
        for j, h in enumerate(["Item", "Unidades", "% do total", "Sites"], col):
            c = ws3.cell(row=row + 1, column=j, value=h)
            c.font, c.fill = hdr_font, hdr_fill
        r0 = row + 2
        for i, it in enumerate(itens):
            rr = r0 + i
            ws3.cell(row=rr, column=col, value=it).font = body
            L = get_column_letter(col)
            ws3.cell(row=rr, column=col + 1, value=f'=COUNTIF({rng},"*"&{L}{rr}&"*")' if rng == rng_cat else f"=COUNTIF({rng},{L}{rr})").font = body
            c = ws3.cell(row=rr, column=col + 2, value=f"=IFERROR({get_column_letter(col+1)}{rr}/$B$3,0)")
            c.font, c.number_format = body, "0.0%"
            ws3.cell(row=rr, column=col + 3, value=f'=SUMIF({rng},{L}{rr},{rng_n})' if rng != rng_cat else f'=SUMIF({rng},"*"&{L}{rr}&"*",{rng_n})').font = body
        return r0 + len(itens)

    end = bloco(9, "Por região", ["Sudeste", "Sul", "Nordeste", "Norte", "Centro-Oeste"], rng_reg)
    end = bloco(end + 2, "Por UF", UFS, rng_uf)
    cats = ["Desenvolvimento (firmware/hardware)", "Fabricação/EMS", "Produto próprio", "Design house de CI", "ICT/Instituto de P&D"]
    end = bloco(end + 2, "Por categoria (uma unidade pode ter mais de uma)", cats, rng_cat)
    ws3.cell(row=end + 1, column=1, value="Obs.: categorias usam correspondência parcial (COUNTIF com curinga); a soma pode passar de 100%.").font = Font(name=F, italic=True, size=9)
    ws3.column_dimensions["A"].width = 44
    for c in "BCD":
        ws3.column_dimensions[c].width = 13

    # 4) Metodologia
    ws4 = wb.create_sheet("Metodologia")
    texto = [
        ("Metodologia", True),
        ("Pesquisa web em duas rodadas com agentes Claude em paralelo. 1ª rodada (7 agentes): SP capital/Grande SP; SP interior; MG; RJ+ES; Sul; Nordeste; Norte+Centro-Oeste. 2ª rodada (11 agentes): SP metrópole; SP RM Campinas/Jundiaí/Piracicaba; SP demais interior; MG; RJ+ES; PR; SC; RS; Nordeste; Centro-Oeste; Norte. Arquivos *_r2_claude.jsonl = 2ª rodada.", False),
        ("Tetos de empresas definidos pelo usuário para a 2ª rodada: São Paulo 5000; MG+RJ+ES 700 (somados); Sul 2000; Nordeste 700; Centro-Oeste 500; Norte 300. São limites máximos, não metas.", False),
        ("Escopo: empresas que desenvolvem e/ou produzem sistemas embarcados: firmware/software embarcado, projeto de hardware eletrônico, fabricação/EMS de placas, produtos próprios com eletrônica embarcada (IoT, automação, automotivo, agro, médico, telecom, energia, defesa, segurança eletrônica), design houses de CI e ICTs/institutos de P&D que desenvolvem embarcados para a indústria. Distribuidores, revendas e integradores sem desenvolvimento foram excluídos.", False),
        ("Fontes: sites oficiais, listas de associados (ABINEE, ABISEMI, SINDVEL, ACATE etc.), parques tecnológicos e incubadoras, Lei de Informática/SUFRAMA, unidades EMBRAPII, vagas de emprego e notícias. A URL usada para confirmar cada registro está na coluna Fonte.", False),
        ("Deduplicação: nomes normalizados (sem acentos, sem sufixos jurídicos como Ltda/S.A./Brasil). Registros da mesma empresa no mesmo município viram um único site.", False),
        ("Coordenadas: centro aproximado do município. Quando agentes diferentes informaram o mesmo município, usou-se a mediana; valores a mais de 30 km da mediana foram corrigidos.", False),
        (f"Agrupamento de {RAIO_KM:.0f} km: para cada empresa, o site prioritário (Matriz > Fábrica > Centro de P&D > Filial > Escritório) vira a âncora da unidade, e todos os sites da mesma empresa a até {RAIO_KM:.0f} km da âncora (distância em linha reta, fórmula de haversine) entram nessa mesma unidade. Os sites que sobram formam novas unidades pelo mesmo critério. O uso de âncora evita encadeamentos (A-B-C) que somariam mais de 50 km.", False),
        ("Abas: Unidades_Agrupadas = tabela principal (1 linha por unidade agrupada); Sites_Detalhados = cada endereço/município encontrado, com o ID da unidade a que pertence e a distância até a sede da unidade; Resumo = contagens por região, UF e categoria (fórmulas).", False),
        ("Confiança: Alta = atuação em embarcados confirmada em site oficial ou fonte confiável; Média = indícios fortes; Baixa = indício fraco. Vale validar os registros Média/Baixa antes de usar.", False),
        ("Limitações: não é um censo. Micro e pequenas empresas sem presença online e unidades não divulgadas podem ter ficado de fora. Porte e CNPJ só foram preenchidos quando encontrados.", False),
        ("Cobertura: na 1ª rodada a cota de buscas web da sessão acabou no meio da pesquisa; a 2ª rodada priorizou as lacunas (UFs sem empresas, interior, Centro-Oeste, Norte fora de Manaus) e diretórios por CNAE. Registros vindos só de CNAE estão com confiança Baixa.", False),
        ("UFs sem nenhuma unidade encontrada nesta rodada: " + ", ".join(u for u in UFS if u not in {l["uf"] for l in linhas}) + ". Ausência aqui indica falta de cobertura da pesquisa, não ausência de empresas.", False),
        (f"Qualidade dos dados: {ruins} linha(s) inválida(s) descartada(s); {corrigidos} coordenada(s) corrigida(s) pela mediana do município.", False),
    ]
    ws4.column_dimensions["A"].width = 130
    for i, (t, b) in enumerate(texto, 1):
        c = ws4.cell(row=i, column=1, value=t)
        c.font = Font(name=F, bold=b, size=12 if b else 10)
        c.alignment = Alignment(wrap_text=True, vertical="top")

    from openpyxl.workbook.properties import CalcProperties
    wb.calculation = CalcProperties(fullCalcOnLoad=True)
    wb.save(OUT)
    multi = sum(1 for l in linhas if l["n_sites"] > 1)
    print(json.dumps({
        "registros_validos": len(regs), "linhas_invalidas": ruins, "coords_corrigidas": corrigidos,
        "sites": len(sites), "unidades": len(linhas), "empresas": len(nomes),
        "unidades_com_mais_de_1_site": multi, "saida": OUT,
        "por_uf": Counter(l["uf"] for l in linhas).most_common(),
    }, ensure_ascii=False, indent=1))


if __name__ == "__main__":
    main()
