import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CAPITALS = {
    "AC": "Rio Branco", "AL": "Maceió", "AM": "Manaus", "AP": "Macapá", "BA": "Salvador",
    "CE": "Fortaleza", "DF": "Brasília", "ES": "Vitória", "GO": "Goiânia", "MA": "São Luís",
    "MG": "Belo Horizonte", "MS": "Campo Grande", "MT": "Cuiabá", "PA": "Belém",
    "PB": "João Pessoa", "PE": "Recife", "PI": "Teresina", "PR": "Curitiba",
    "RJ": "Rio de Janeiro", "RN": "Natal", "RO": "Porto Velho", "RR": "Boa Vista",
    "RS": "Porto Alegre", "SC": "Florianópolis", "SE": "Aracaju", "SP": "São Paulo",
    "TO": "Palmas",
}


class GeoTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.docs = {}
        for p in (ROOT / "site/data/geo/uf").glob("*.json"):
            d = json.loads(p.read_text(encoding="utf-8"))
            cls.docs[d["uf"]] = d

    def test_every_capital_has_its_own_unit(self):
        self.assertEqual(set(self.docs), set(CAPITALS))
        for uf, name in CAPITALS.items():
            caps = [u for u in self.docs[uf]["units"] if u.get("capital")]
            self.assertEqual(len(caps), 1, uf)
            self.assertEqual(caps[0]["core"], name, uf)
            # A capital é cidade própria ou núcleo de um agrupamento (quando
            # recebe um pedaço solto de vizinho); nunca some dentro de outro.
            self.assertIn(name, [n for _, n in caps[0]["munis"]], uf)

    def test_each_municipality_in_exactly_one_unit(self):
        seen = {}
        for uf, d in self.docs.items():
            for u in d["units"]:
                for code, _ in u["munis"]:
                    self.assertNotIn(code, seen, f"{code} em {seen.get(code)} e {u['id']}")
                    seen[code] = u["id"]
        self.assertGreater(len(seen), 5500)


if __name__ == "__main__":
    unittest.main()
