"""Vergleich für KickUp A0. Benötigt Python 3 und ngspice im Suchpfad."""
from pathlib import Path
import re
import subprocess
import tempfile

model = Path(__file__).with_name("puffer.cir").read_text()


def simulate(c_mf, pulse_ms, resistance, inductance_mh, supply=20):
    values = dict(cbuf=f"{c_mf}m", ton=f"{pulse_ms}m", rcoil=resistance,
                  lcoil=f"{inductance_mh}m", supply=supply)
    circuit = model
    for key, value in values.items():
        circuit, hits = re.subn(rf"\b{key}=\S+", f"{key}={value}", circuit)
        if hits != 1:
            raise ValueError(f"Parameter {key} fehlt oder ist mehrfach definiert")
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / "puffer.cir"
        path.write_text(circuit)
        output = subprocess.run(["ngspice", "-b", str(path)], text=True,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, check=True).stdout
    results = dict(re.findall(r"^(vstart|vmin|vnext|imax|ecap)\s+=\s+(\S+)", output, re.M))
    return [float(results[name]) for name in ("vstart", "vmin", "vnext", "imax", "ecap")]


if __name__ == "__main__":
    print("C_mF ms   Ohm   mH Bus_V  Start_V    Min_V  125ms_V   Peak_A    E_C_J")
    cases = [(c, t, 3.5, 1, 20) for c in (4.7, 10, 33) for t in (1, 6, 12)]
    cases += [(10, 12, r, l, u) for r in (3, 4) for l in (0.25, 4) for u in (19, 21)]
    for case in cases:
        row = simulate(*case)
        print("%4g %2d %5g %4g %5g" % case, *(f"{v:8.3f}" for v in row))
