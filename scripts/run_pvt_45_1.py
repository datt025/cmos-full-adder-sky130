#!/usr/bin/env python3
"""PVT sweep (5 corner x 3 VDD x 3 nhiệt độ = 45 ca) cho full adder, netlist PEX, ngspice.

Chạy:  python3 run_pvt_45.py
Kết quả: pvt_45_results.csv (+ thư mục logs/ chứa log từng ca)
"""
import csv
import itertools
import os
import re
import subprocess
import tempfile
from concurrent.futures import ProcessPoolExecutor, as_completed
from pathlib import Path

# ===================== CẤU HÌNH =====================
NGSPICE_BIN = "ngspice"
LIB_PATH = "/usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice"
PEX_PATH = "/home/dat02/projects/cmos-full-adder-sky130/static_cmos/layout/fulladder.spice"
OUTPUT_CSV = "pvt_45_results_static_sch.csv"
LOG_DIR = Path("logs_static_sch")

# Mỗi ngspice với netlist PEX ăn nhiều RAM: nếu vẫn bị kill (-9) thì giảm về 1.
MAX_WORKERS = 2
RETRY_FAILED_SERIAL = True   # ca nào lỗi (vd ERR -9) thì chạy lại tuần tự sau khi xong cả đợt
TIMEOUT_S = 900

CORNERS = ["tt", "ff", "ss", "sf", "fs"]
VDDS = [1.8, 1.62, 1.98]
TEMPS = [27, 125, -40]

# Netlist kiểu LVS của xschem (có dòng *.PININFO, transistor chỉ có L, W, nf) thiếu ad/as/pd/ps/nrd/nrs,
# nên ngspice bỏ qua điện dung tiếp giáp => mạch chạy nhanh hơn bản mô phỏng trong xschem.
# True: tự thêm các tham số này (công thức của symbol sky130 trong xschem) vào bản sao của netlist.
# Transistor nào đã có ad= (netlist PEX, netlist mô phỏng của xschem) thì giữ nguyên.
PATCH_DIFF_PARAMS = True

# Subcircuit trong file PEX: None = tự tìm; hoặc ghi tên, ví dụ "fulladder"
SUBCKT_NAME = None
# Tụ tải ở sum và cout (F). 0 = không tải. Phải GIỐNG NHAU giữa hai kiến trúc.
LOAD_CAP_F = 10e-15

# Chu kỳ mỗi vector. Các mốc thời gian trong MEAS_BLOCK viết cho T = 2 ns.
# Nếu corner xấu (ss, 1.62 V, 125C) bị "failed", tăng lên 4.0 hoặc 5.0:
# script tự nhân các mốc thời gian trong .meas và .tran theo tỉ lệ.
T_NS = 2.0
TR_NS = 0.05          # thời gian lên/xuống của nguồn PWL
BASE_T_NS = 2.0       # chu kỳ mà MEAS_BLOCK gốc được viết

SEQ = {   # chuỗi 56 chuyển trạng thái (57 vector)
    "a":   "000000010101010000010101010001010101010101011111111111110",
    "b":   "000101000001010101000001011110101111101011110001010101110",
    "cin": "010001000100011011101110110100010001101110110100011011010",
}
N_VEC = len(SEQ["a"])

# Tên chân trong subckt (không phân biệt hoa/thường) -> tín hiệu testbench
PIN_ALIASES = {
    "a": "a", "b": "b",
    "cin": "cin", "ci": "cin", "c_in": "cin",
    "sum": "sum", "s": "sum",
    "cout": "cout", "co": "cout", "c_out": "cout",
    "vdd": "vdd", "vpwr": "vdd", "vcc": "vdd", "vpb": "vdd",
    "vss": "0", "gnd": "0", "vgnd": "0", "gnd!": "0", "vnb": "0",
}

# ===================== PHÉP ĐO (giữ nguyên) =====================
MEAS_BLOCK = """
* ---- Công suất (sau khi đổi tên Vdd nếu cần) ----
.meas tran iavg AVG i(Vdd) FROM=0 TO=114n
.meas tran pavg PARAM='-iavg*vdd'
.meas tran etot INTEG i(Vdd) FROM=0 TO=114n

* ---- Delay: Sum ----
.meas tran d_sum_LH_000_001 TRIG AT=2.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=2n
.meas tran d_sum_HL_001_000 TRIG AT=4.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=4n
.meas tran d_sum_LH_000_010 TRIG AT=6.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=6n
.meas tran d_sum_HL_010_000 TRIG AT=8.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=8n
.meas tran d_sum_LH_000_100 TRIG AT=14.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=14n
.meas tran d_sum_HL_100_000 TRIG AT=16.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=16n
.meas tran d_sum_LH_000_111 TRIG AT=26.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=26n
.meas tran d_sum_HL_001_011 TRIG AT=34.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=34n
.meas tran d_sum_LH_011_001 TRIG AT=36.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=36n
.meas tran d_sum_HL_001_101 TRIG AT=42.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=42n
.meas tran d_sum_LH_101_001 TRIG AT=44.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=44n
.meas tran d_sum_HL_001_110 TRIG AT=46.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=46n
.meas tran d_sum_LH_110_001 TRIG AT=48.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=48n
.meas tran d_sum_HL_010_011 TRIG AT=54.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=54n
.meas tran d_sum_LH_011_010 TRIG AT=56.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=56n
.meas tran d_sum_HL_010_101 TRIG AT=62.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=62n
.meas tran d_sum_LH_101_010 TRIG AT=64.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=64n
.meas tran d_sum_HL_010_110 TRIG AT=66.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=66n
.meas tran d_sum_LH_110_010 TRIG AT=68.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=68n
.meas tran d_sum_HL_111_011 TRIG AT=72.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=72n
.meas tran d_sum_LH_011_100 TRIG AT=74.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=74n
.meas tran d_sum_HL_100_011 TRIG AT=76.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=76n
.meas tran d_sum_LH_011_111 TRIG AT=86.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=86n
.meas tran d_sum_HL_100_101 TRIG AT=90.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=90n
.meas tran d_sum_LH_101_100 TRIG AT=92.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=92n
.meas tran d_sum_HL_100_110 TRIG AT=94.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=94n
.meas tran d_sum_LH_110_100 TRIG AT=96.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=96n
.meas tran d_sum_HL_111_101 TRIG AT=100.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=100n
.meas tran d_sum_LH_101_111 TRIG AT=106.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=106n
.meas tran d_sum_HL_111_110 TRIG AT=108.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=108n
.meas tran d_sum_LH_110_111 TRIG AT=110.025n TARG v(sum) VAL='vdd/2' RISE=1 TD=110n
.meas tran d_sum_HL_111_000 TRIG AT=112.025n TARG v(sum) VAL='vdd/2' FALL=1 TD=112n

* ---- Delay: Cout ----
.meas tran d_cout_LH_000_011 TRIG AT=10.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=10n
.meas tran d_cout_HL_011_000 TRIG AT=12.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=12n
.meas tran d_cout_LH_000_101 TRIG AT=18.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=18n
.meas tran d_cout_HL_101_000 TRIG AT=20.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=20n
.meas tran d_cout_LH_000_110 TRIG AT=22.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=22n
.meas tran d_cout_HL_110_000 TRIG AT=24.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=24n
.meas tran d_cout_LH_000_111 TRIG AT=26.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=26n
.meas tran d_cout_HL_111_001 TRIG AT=28.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=28n
.meas tran d_cout_LH_001_011 TRIG AT=34.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=34n
.meas tran d_cout_HL_011_001 TRIG AT=36.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=36n
.meas tran d_cout_LH_001_101 TRIG AT=42.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=42n
.meas tran d_cout_HL_101_001 TRIG AT=44.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=44n
.meas tran d_cout_LH_001_110 TRIG AT=46.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=46n
.meas tran d_cout_HL_110_001 TRIG AT=48.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=48n
.meas tran d_cout_LH_001_111 TRIG AT=50.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=50n
.meas tran d_cout_HL_111_010 TRIG AT=52.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=52n
.meas tran d_cout_LH_010_011 TRIG AT=54.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=54n
.meas tran d_cout_HL_011_010 TRIG AT=56.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=56n
.meas tran d_cout_LH_010_101 TRIG AT=62.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=62n
.meas tran d_cout_HL_101_010 TRIG AT=64.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=64n
.meas tran d_cout_LH_010_110 TRIG AT=66.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=66n
.meas tran d_cout_HL_110_010 TRIG AT=68.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=68n
.meas tran d_cout_LH_010_111 TRIG AT=70.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=70n
.meas tran d_cout_HL_011_100 TRIG AT=74.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=74n
.meas tran d_cout_LH_100_011 TRIG AT=76.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=76n
.meas tran d_cout_HL_111_100 TRIG AT=88.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=88n
.meas tran d_cout_LH_100_101 TRIG AT=90.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=90n
.meas tran d_cout_HL_101_100 TRIG AT=92.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=92n
.meas tran d_cout_LH_100_110 TRIG AT=94.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=94n
.meas tran d_cout_HL_110_100 TRIG AT=96.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=96n
.meas tran d_cout_LH_100_111 TRIG AT=98.025n TARG v(cout) VAL='vdd/2' RISE=1 TD=98n
.meas tran d_cout_HL_111_000 TRIG AT=112.025n TARG v(cout) VAL='vdd/2' FALL=1 TD=112n
"""

MEAS_NAMES = [n.lower() for n in re.findall(r"^\.meas\s+tran\s+(\S+)", MEAS_BLOCK, flags=re.MULTILINE)]
NUM_PATTERN = re.compile(r"^\s*([a-zA-Z0-9_]+)\s*=\s*([+-]?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)", re.MULTILINE)


# ===================== SINH NETLIST =====================
def find_subckt(pex_path: str):
    """Trả về (tên subckt, danh sách chân) từ file PEX."""
    text = Path(pex_path).read_text(errors="replace")
    text = re.sub(r"\n\+", " ", text)                      # nối dòng tiếp "+"
    subs = re.findall(r"^\.subckt\s+(\S+)\s*(.*)$", text, re.I | re.M)
    if not subs:
        raise SystemExit(f"Không thấy .subckt nào trong {pex_path}")
    if SUBCKT_NAME:
        cands = [s for s in subs if s[0].lower() == SUBCKT_NAME.lower()]
    else:
        cands = [s for s in subs if "full" in s[0].lower() or "adder" in s[0].lower()] or subs[-1:]
    if not cands:
        raise SystemExit(f"Không thấy subckt '{SUBCKT_NAME}'. Có: {[s[0] for s in subs]}")
    name, pins = cands[-1][0], cands[-1][1].split()
    pins = [p for p in pins if "=" not in p]               # bỏ tham số kiểu w=...
    return name, pins


def dut_line() -> str:
    name, pins = find_subckt(PEX_PATH)
    nodes = []
    for p in pins:
        key = p.lower()
        if key not in PIN_ALIASES:
            raise SystemExit(
                f"Chân '{p}' của subckt '{name}' chưa biết nối vào đâu. "
                f"Thêm vào PIN_ALIASES. Các chân: {pins}")
        nodes.append(PIN_ALIASES[key])
    missing = {"a", "b", "cin", "sum", "cout"} - set(nodes)
    if missing:
        raise SystemExit(f"Subckt '{name}' thiếu chân: {missing}. Các chân: {pins}")
    return f"Xdut {' '.join(nodes)} {name}"


def pwl_source(sig: str, bits: str, vdd: float) -> str:
    pts, prev = [(0.0, int(bits[0]))], bits[0]
    for k, b in enumerate(bits[1:], 1):
        if b != prev:
            t = k * T_NS
            pts += [(t, int(prev)), (t + TR_NS, int(b))]
            prev = b
    pts.append((N_VEC * T_NS, int(prev)))
    items = [f"{t:.3f}n {vdd if v else 0}" for t, v in pts]
    rows = [" ".join(items[i:i + 8]) for i in range(0, len(items), 8)]
    return f"V{sig} {sig} 0 PWL(\n+ " + "\n+ ".join(rows) + ")"


_XTOR = re.compile(r"^(X\S+(?:\s+\S+){4}\s+sky130_fd_pr__\S+)(\s+.*)?$", re.I)
_KEEP_OUTSIDE = (".global", ".option", ".param", ".include", ".model")


def patch_diffusion(text: str):
    """Thêm ad/as/pd/ps/nrd/nrs/sa/sb/sd/mult cho transistor sky130 thiếu chúng. Trả về (text mới, số dòng đã vá)."""
    out, n = [], 0
    for ln in text.splitlines():
        m = _XTOR.match(ln)
        params = (m.group(2) or "") if m else ""
        w = re.search(r"\bW=([0-9.eE+-]+)", params, re.I)
        nf = re.search(r"\bnf=([0-9.]+)", params, re.I)
        if m and w and "ad=" not in params.lower() and (nf is None or float(nf.group(1)) == 1):
            W = float(w.group(1))
            ad, pd, nr = W * 0.29, 2 * (W + 0.29), 0.29 / W
            extra = (f" ad={ad:.15g} as={ad:.15g} pd={pd:.15g} ps={pd:.15g}"
                     f" nrd={nr:.15g} nrs={nr:.15g} sa=0 sb=0 sd=0")
            if "mult=" not in params.lower():
                extra += " mult=1"
            ln = ln.rstrip() + extra
            n += 1
        out.append(ln)
    return "\n".join(out) + "\n", n


def keep_cell_only(text: str):
    """Nếu file là cả testbench (có .tran/.meas/.control): chỉ giữ các khối .subckt ... .ends
    (cộng .global/.option/.param/.include/.model). Bỏ nguồn, tải, .lib, .tran, .meas, .end của testbench,
    vì script tự khai báo các thứ đó (nếu giữ lại sẽ trùng nguồn và .lib sẽ ghi đè corner)."""
    if not re.search(r"^\s*\.(tran|meas|measure|control)\b", text, re.I | re.M):
        return text, False
    out, depth = [], 0
    for ln in text.splitlines():
        low = ln.strip().lower()
        if low.startswith(".subckt"):
            depth += 1
        if depth > 0 or low.startswith(_KEEP_OUTSIDE):
            out.append(ln)
        if low.startswith(".ends") and depth > 0:
            depth -= 1
    return "\n".join(out) + "\n", True


def dut_include():
    """Đường dẫn file DUT sẽ .include (bản đã làm sạch/vá nếu cần), số transistor đã vá, có cắt testbench không."""
    text, trimmed = keep_cell_only(Path(PEX_PATH).read_text(errors="replace"))
    n = 0
    if PATCH_DIFF_PARAMS:
        text, n = patch_diffusion(text)
    if not trimmed and n == 0:
        return PEX_PATH, 0, False
    LOG_DIR.mkdir(exist_ok=True)
    out = (LOG_DIR / "dut_clean.spice").resolve()
    if not text.endswith("\n"):
        text += "\n"
    if not out.exists() or out.read_text(errors="replace") != text:
        out.write_text(text)
    return str(out), n, trimmed


def fmt(x: float) -> str:
    return f"{x:.4f}".rstrip("0").rstrip(".")


def scaled_meas() -> str:
    """Nhân các mốc thời gian trong .meas theo T_NS / BASE_T_NS."""
    if abs(T_NS - BASE_T_NS) < 1e-12:
        return MEAS_BLOCK.strip()
    s = T_NS / BASE_T_NS
    def at(m):      # AT = k*T + TR/2
        k = round((float(m.group(1)) - TR_NS / 2) / BASE_T_NS)
        return f"AT={fmt(k * T_NS + TR_NS / 2)}n"
    def td(m):
        return f"{m.group(1)}={fmt(float(m.group(2)) * s)}n"
    out = re.sub(r"AT=([0-9.]+)n", at, MEAS_BLOCK)
    out = re.sub(r"\b(TD|FROM|TO)=([0-9.]+)n", td, out)
    return out.strip()


def build_netlist(corner: str, vdd: float, temp: int) -> str:
    sources = "\n".join(pwl_source(n, s, vdd) for n, s in SEQ.items())
    load = ""
    if LOAD_CAP_F > 0:
        load = f"Cl_sum sum 0 {LOAD_CAP_F}\nCl_cout cout 0 {LOAD_CAP_F}\n"
    return f"""* PVT: corner={corner}, vdd={vdd}, temp={temp}
.lib {LIB_PATH} {corner}
.include {dut_include()[0]}
.param vdd = {vdd}
.temp {temp}
Vdd vdd 0 DC {vdd}
{sources}
{dut_line()}
{load}.tran 10p {fmt(N_VEC * T_NS)}n
.save v(a) v(b) v(cin) v(sum) v(cout) i(Vdd)
{scaled_meas()}
.control
run
quit
.endc
.end
"""


# ===================== ĐỌC KẾT QUẢ =====================
def parse_measurements(log_text: str):
    found = {name: None for name in MEAS_NAMES}
    for m in NUM_PATTERN.finditer(log_text):
        key = m.group(1).lower()
        if key in found:
            found[key] = float(m.group(2))
    failed = len(re.findall(r"^\s*(?:d_\S+|iavg|pavg|etot)\s+failed", log_text, re.M | re.I))
    return found, failed


def only_cin_changes(name: str) -> bool:
    m = re.match(r"d_cout_(?:lh|hl)_([01]{3})_([01]{3})$", name)
    return bool(m) and m.group(1)[:2] == m.group(2)[:2]


def run_single_case(idx: int, corner: str, vdd: float, temp: int) -> dict:
    case_id = f"{corner}_vdd{vdd}_t{temp}"
    netlist = build_netlist(corner, vdd, temp)
    LOG_DIR.mkdir(exist_ok=True)

    with tempfile.TemporaryDirectory(prefix=f"pvt_{idx:02d}_") as tmp:
        sp = Path(tmp) / "sim.sp"
        sp.write_text(netlist, encoding="utf-8")
        try:
            proc = subprocess.run([NGSPICE_BIN, "-b", str(sp)], cwd=tmp,
                                  capture_output=True, text=True, timeout=TIMEOUT_S)
            rc, log = proc.returncode, (proc.stdout or "") + "\n" + (proc.stderr or "")
        except subprocess.TimeoutExpired as e:
            rc, log = -999, f"TIMEOUT sau {TIMEOUT_S}s\n{e.stdout or ''}"

    # luôn lưu log + netlist để xem lại khi có lỗi
    (LOG_DIR / f"{case_id}.log").write_text(log, encoding="utf-8")
    (LOG_DIR / f"{case_id}.sp").write_text(netlist, encoding="utf-8")

    meas, failed = parse_measurements(log)
    val = lambda pre, f=lambda k: True: [v for k, v in meas.items()
                                          if k.startswith(pre) and f(k) and v is not None]
    sum_d, cout_d = val("d_sum_"), val("d_cout_")
    cin_cout = val("d_cout_", only_cin_changes)
    all_d = sum_d + cout_d
    pavg = meas.get("pavg")
    charge = meas.get("etot")
    dmax = max(all_d) if all_d else None

    row = {
        "case_idx": idx, "case_id": case_id, "corner": corner, "vdd": vdd, "temp": temp,
        "returncode": rc, "n_failed": failed, "n_delay_ok": len(all_d),
        "delay_worst_s": dmax,
        "sum_delay_max_s": max(sum_d) if sum_d else None,
        "sum_delay_avg_s": sum(sum_d) / len(sum_d) if sum_d else None,
        "cout_delay_max_s": max(cout_d) if cout_d else None,
        "cout_delay_avg_s": sum(cout_d) / len(cout_d) if cout_d else None,
        "cin_cout_delay_max_s": max(cin_cout) if cin_cout else None,
        "pavg_w": pavg,
        "energy_j": (-charge * vdd) if charge is not None else None,
        "pdp_j": (pavg * dmax) if (pavg is not None and dmax is not None) else None,
    }
    row.update(meas)
    return row


def nan_or(x, scale):
    return x * scale if x is not None else float("nan")


def print_row(r, total):
    if r["returncode"] != 0:
        status = f"ERR({r['returncode']})"
    elif r["n_failed"]:
        status = f"{r['n_failed']} meas failed"
    else:
        status = "OK"
    print(f"[{r['case_idx']:02d}/{total}] {r['corner']:2s} VDD={r['vdd']:.2f} T={r['temp']:4d}C | {status:16s}"
          f"| delay={nan_or(r['delay_worst_s'], 1e12):7.1f} ps"
          f"| Cin->Cout={nan_or(r['cin_cout_delay_max_s'], 1e12):6.1f} ps"
          f"| P={nan_or(r['pavg_w'], 1e6):8.2f} uW"
          f"| PDP={nan_or(r['pdp_j'], 1e15):7.2f} fJ")


def parse_only(argv):
    """--only corner,vdd,temp (có thể lặp lại): chỉ chạy lại các ca đó rồi gộp vào CSV có sẵn."""
    only, it = [], iter(argv)
    for a in it:
        if a == "--only":
            c, v, t = next(it).split(",")
            only.append((c.strip().lower(), float(v), int(float(t))))
    return only


def main():
    import sys
    only = parse_only(sys.argv[1:])
    all_cases = list(itertools.product(CORNERS, VDDS, TEMPS))
    total = len(all_cases)
    selected = [(i + 1, c, v, t) for i, (c, v, t) in enumerate(all_cases)
                if not only or (c, float(v), int(t)) in only]
    if only and not selected:
        raise SystemExit(f"Không ca nào khớp --only {only}. Các ca có: {all_cases}")

    print(f"DUT: {dut_line()}")
    inc, npatched, trimmed = dut_include()
    if trimmed:
        print(f"Cảnh báo: {PEX_PATH} là cả testbench; chỉ giữ các khối .subckt (bản sao: {inc})")
    if npatched:
        print(f"Đã thêm ad/as/pd/ps/nrd/nrs cho {npatched} transistor (bản sao: {inc})")
    print(f"{len(selected)}/{total} ca, {MAX_WORKERS} tiến trình song song, T = {T_NS} ns\n")

    results = []
    with ProcessPoolExecutor(max_workers=MAX_WORKERS) as ex:
        futs = [ex.submit(run_single_case, i, c, v, t) for i, c, v, t in selected]
        for fut in as_completed(futs):
            r = fut.result()
            results.append(r)
            print_row(r, total)

    # ca nào bị kill (ERR -9 do hết RAM...) thì chạy lại từng ca một, không song song
    if RETRY_FAILED_SERIAL:
        for k, r in enumerate(results):
            if r["returncode"] != 0:
                print(f"\n[chạy lại tuần tự] {r['case_id']} (lần trước: ERR({r['returncode']}))")
                r2 = run_single_case(r["case_idx"], r["corner"], r["vdd"], r["temp"])
                results[k] = r2
                print_row(r2, total)

    results.sort(key=lambda r: r["case_idx"])
    fields = ["case_idx", "case_id", "corner", "vdd", "temp", "returncode", "n_failed", "n_delay_ok",
              "delay_worst_s", "sum_delay_max_s", "sum_delay_avg_s", "cout_delay_max_s",
              "cout_delay_avg_s", "cin_cout_delay_max_s", "pavg_w", "energy_j", "pdp_j", *MEAS_NAMES]

    rows = results
    if only and Path(OUTPUT_CSV).exists():          # gộp vào CSV cũ, thay đúng các ca vừa chạy lại
        with open(OUTPUT_CSV, newline="", encoding="utf-8") as f:
            old = {row["case_id"]: row for row in csv.DictReader(f)}
        for r in results:
            old[r["case_id"]] = r
        rows = sorted(old.values(), key=lambda r: int(r["case_idx"]))
        print(f"\nĐã gộp {len(results)} ca vừa chạy vào {OUTPUT_CSV} ({len(rows)} dòng)")
    with open(OUTPUT_CSV, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields, extrasaction="ignore", restval="")
        w.writeheader()
        w.writerows(rows)

    bad = [r["case_id"] for r in results if r["returncode"] != 0 or r["n_failed"] or r["n_delay_ok"] < 64]
    print(f"\nĐã lưu {OUTPUT_CSV}. Log từng ca nằm trong {LOG_DIR}/")
    if bad:
        print("Các ca cần kiểm tra (lỗi/failed/thiếu phép đo):", ", ".join(bad))


if __name__ == "__main__":
    main()
