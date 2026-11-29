import copy
import unittest
from unittest.mock import patch
import restore_tiles as rt

SAVED = [
    {'class': 'edge', 'position': [12, 38], 'size': [1203, 1030]},
    {'class': 'claude', 'position': [1229, 38], 'size': [679, 508]},
    {'class': 'chat', 'position': [1229, 560], 'size': [679, 508]},
]

def live():
    return [{'class': w['class'], 'workspace': {'name':'1'}, 'address': f'0x{i+1:x}', 'mapped': True,
             'floating': False, 'fullscreen': 0, 'at': list(w['position']), 'size': list(w['size'])}
            for i,w in enumerate(SAVED)]

class RestoreTilesTest(unittest.TestCase):
    def test_shape_rejects_overlapping_and_floating(self):
        self.assertEqual([w['class'] for w in rt.shape(list(reversed(SAVED)))], ['edge','claude','chat'])
        invalid=copy.deepcopy(SAVED); invalid[1]['position'][0]=100
        self.assertIsNone(rt.shape(invalid))
        invalid=copy.deepcopy(SAVED); invalid[0]['floating']=True
        self.assertIsNone(rt.shape(invalid))

    def test_no_mutations_if_extra_or_missing(self):
        current=live()
        with patch.object(rt, 'dispatch') as call:
            self.assertEqual(rt.reconstruct('1', SAVED, current[:-1]), 'missing or additional tiled windows')
            call.assert_not_called()

    def test_live_window_without_class_is_a_mismatch(self):
        current=live(); del current[0]['class']
        with patch.object(rt, 'dispatch') as call:
            self.assertEqual(rt.reconstruct('1', SAVED, current), 'missing or additional tiled windows')
            call.assert_not_called()

    def test_rebuild_in_order_and_resize(self):
        current=live(); commands=[]
        def dispatch(code): commands.append(code)
        with patch.object(rt, 'dispatch', side_effect=dispatch), patch.object(rt, 'query', return_value=current):
            self.assertEqual(rt.reconstruct('1', list(reversed(SAVED)), current), 'restored')
        self.assertEqual(sum('special:wsrestoretiles' in c for c in commands),3)
        moves=[c for c in commands if "workspace='1',follow=false" in c]
        self.assertEqual([c.split('address:')[1].split("'")[0] for c in moves], ['0x1','0x2','0x3'])
        self.assertTrue(any('resize({x=1203,y=1030' in c for c in commands))
        self.assertTrue(any('resize({x=679,y=508' in c for c in commands))

    def test_restores_staged_windows_on_failure(self):
        commands=[]
        def dispatch(code):
            commands.append(code)
            if len(commands) == 2: raise RuntimeError('failure')
        with patch.object(rt,'dispatch',side_effect=dispatch):
            with self.assertRaises(RuntimeError): rt.reconstruct('1',SAVED,live())
        self.assertIn("workspace='1'", commands[-1])
        self.assertIn('address:0x1',commands[-1])

if __name__ == '__main__': unittest.main()
