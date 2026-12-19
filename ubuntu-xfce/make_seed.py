#!/usr/bin/env python3
"""Pravi seed.iso (cloud-init 'cidata' disk) iz user-data i meta-data."""
import pycdlib, io, os
here = os.path.dirname(os.path.abspath(__file__))
iso = pycdlib.PyCdlib()
iso.new(interchange_level=3, joliet=3, rock_ridge="1.09", vol_ident="cidata")
for name in ("user-data", "meta-data"):
    data = open(os.path.join(here, name), "rb").read()
    iso_name = "/" + name.replace("-", "_").upper() + ".;1"
    iso.add_fp(io.BytesIO(data), len(data), iso_name,
               rr_name=name, joliet_path="/" + name)
iso.write(os.path.join(here, "seed.iso"))
iso.close()
print("seed.iso napravljen")
