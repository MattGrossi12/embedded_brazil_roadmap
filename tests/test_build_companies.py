import csv
import importlib.util
import json
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("build_companies", ROOT / "tools" / "build_companies.py")
build = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(build)


HEAD = ["ID_Unico", "Empresa", "Razao_Social", "UF", "Cidade_Sede", "Municipios_Consolidados", "Categoria_Embarcados"]


class BuildCompaniesTests(unittest.TestCase):
    def run_csv(self, rows, header=HEAD):
        td = tempfile.TemporaryDirectory(dir=ROOT / "tests")
        self.addCleanup(td.cleanup)
        csv_path = Path(td.name) / "input.csv"
        with csv_path.open("w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, fieldnames=header, extrasaction="ignore")
            w.writeheader()
            w.writerows(rows)
        out = ROOT / "tests" / Path(td.name).name / "companies.json"
        old = build.OUT
        build.OUT = out
        try:
            code = build.main([str(csv_path)])
            doc = json.loads(out.read_text(encoding="utf-8")) if out.exists() else None
        finally:
            build.OUT = old
        return code, doc

    def row(self, **changes):
        r = {k: "" for k in HEAD}
        r.update({"Razao_Social": "Razão", "UF": "SP", "Cidade_Sede": "Campinas", "Categoria_Embarcados": "Produto próprio"})
        r.update(changes)
        return r

    def test_quoted_newline_and_parenthesized_city(self):
        code, doc = self.run_csv([self.row(ID_Unico="a", Empresa="A", Cidade_Sede="Manaus (polo; conferir endereço)", UF="AM", Razao_Social="linha 1\nlinha 2")])
        self.assertEqual(code, 0)
        self.assertEqual(doc["companies"][0]["city"], "Manaus")
        self.assertEqual(doc["companies"][0]["legalName"], "linha 1 linha 2")

    def test_consolidated_slash_and_special_uf(self):
        code, doc = self.run_csv([self.row(ID_Unico="a", Empresa="A", Cidade_Sede="", Municipios_Consolidados="Pecém / Caucaia", UF="CE"), self.row(ID_Unico="b", Empresa="B", UF="SEM_UF")])
        self.assertEqual(code, 0)
        # Pecém is a district name; the fallback candidate Caucaia is the IBGE municipality.
        self.assertEqual(doc["companies"][0]["city"], "Caucaia")
        self.assertNotIn("uf", doc["companies"][1])

    def test_missing_required_column_returns_one(self):
        code, doc = self.run_csv([self.row(ID_Unico="a")], header=[x for x in HEAD if x != "Categoria_Embarcados"])
        self.assertEqual(code, 1)
        self.assertIsNone(doc)

    def test_duplicate_id_is_ignored(self):
        code, doc = self.run_csv([self.row(ID_Unico="same", Empresa="A"), self.row(ID_Unico="same", Empresa="B")])
        self.assertEqual(code, 0)
        self.assertEqual(doc["total"], 1)

    def test_multivalue_area_and_bom(self):
        td = tempfile.TemporaryDirectory(dir=ROOT / "tests")
        self.addCleanup(td.cleanup)
        p = Path(td.name) / "bom.csv"
        with p.open("w", encoding="utf-8-sig", newline="") as f:
            w = csv.DictWriter(f, fieldnames=HEAD)
            w.writeheader()
            w.writerow(self.row(ID_Unico="a", Empresa="A", Categoria_Embarcados="Produto próprio;ICT/Instituto de P&D"))
        out = ROOT / "tests" / Path(td.name).name / "companies.json"
        old = build.OUT
        build.OUT = out
        try:
            self.assertEqual(build.main([str(p)]), 0)
            areas = json.loads(out.read_text(encoding="utf-8"))["companies"][0]["areas"]
        finally:
            build.OUT = old
        self.assertEqual(areas, ["produto_proprio", "ict"])


if __name__ == "__main__":
    unittest.main()
