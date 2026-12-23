from glb_check import glb, geometry
from pathlib import Path
import unittest

V=[(0,0,0),(1,0,0),(0,1,0),(0,0,1)]
T=[(0,2,1),(0,1,3),(1,2,3),(2,0,3)]
class Tests(unittest.TestCase):
    def test_tetra(self): self.assertEqual(geometry(V,T)['closed_components'],1)
    def test_gap(self):
        with self.assertRaisesRegex(ValueError,'open/nonmanifold'): geometry(V,T[:-1])
    def test_flipped_face(self):
        with self.assertRaisesRegex(ValueError,'inconsistent winding'): geometry(V,T[:-1]+[T[-1][::-1]])
    def test_inward(self):
        with self.assertRaisesRegex(ValueError,'inward or zero-volume'): geometry(V,[t[::-1] for t in T])
    def test_duplicate(self):
        with self.assertRaisesRegex(ValueError,'duplicate'): geometry(V,T+[T[0]])
    def test_bowtie(self):
        verts=V+[(-1,0,0),(0,-1,0),(0,0,-1)]
        faces=T+[(0,4,5),(0,6,4),(4,6,5),(5,6,0)]
        with self.assertRaisesRegex(ValueError,'nonmanifold vertex'): geometry(verts,faces)
    def test_prior_pilot(self):
        p='/tmp/cc-pier-master/SP_Fountain_Punt_Hull_Pilot.glb'
        metrics=glb(Path(p))
        self.assertEqual((metrics['triangles'],metrics['closed_components']),(188,1))
if __name__ == '__main__': unittest.main()
