import csv
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class DataConsistencyTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.doc = json.loads((ROOT / 'site/data/companies.json').read_text(encoding='utf-8'))
        cls.geo = {}
        for p in (ROOT / 'site/data/geo/uf').glob('*.json'):
            d = json.loads(p.read_text(encoding='utf-8'))
            cls.geo[d['uf']] = {u['id'] for u in d['units']}

    def test_units_exist_in_corresponding_uf(self):
        missing = [(c['id'], c.get('uf'), c.get('unit')) for c in self.doc['companies'] if c.get('unit') and c.get('unit') not in self.geo.get(c.get('uf'), set())]
        self.assertEqual(missing, [])

    def test_total_matches_csv(self):
        with (ROOT / 'database.csv').open(encoding='utf-8-sig', newline='') as f:
            rows = list(csv.DictReader(f))
        self.assertEqual(len(self.doc['companies']), len(rows))

    def test_ids_unique(self):
        ids = [c['id'] for c in self.doc['companies']]
        self.assertEqual(len(ids), len(set(ids)))


if __name__ == '__main__':
    unittest.main()
