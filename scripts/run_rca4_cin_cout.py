#!/usr/bin/env python3
"""Đo delay Cin -> Cout của Ripple Carry Adder 4 bit (ngspice, SKY130), mặc định 1 điều kiện tt/1.8 V/27 C.

Cin chỉ điều khiển được Cout khi MỌI bit đều "propagate" (A_i xor B_i = 1).
Trong 256 tổ hợp (A, B) có đúng 16 tổ hợp như vậy: B = ~A, với A = 0..15.
Với mỗi tổ hợp, script kích Cin 0->1 (đo Cout lên) rồi Cin 1->0 (đo Cout xuống).

Cin = PULSE(0 VDD 0 50p 50p 2n 4n). Mỗi tổ hợp chiếm đúng 1 chu kỳ 4 ns của Cin:
   t = 0     : Cin 0 -> 1   => đo Cout lên
   t = 2.05n : Cin 1 -> 0   => đo Cout xuống
   t = 3n    : đổi A, B sang tổ hợp kế tiếp (lúc này Cin đã xuống 0, Cout đứng yên ở 0)

Chạy:  python3 run_rca4_cin_cout.py
Kết quả: rca4_cin_cout_results.csv (+ thư mục logs_rca4/ chứa log và netlist)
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
# File netlist của RCA 4 bit (schematic hoặc PEX), có .subckt ... .ends
DUT_PATH = "/home/dat02/projects/cmos-full-adder-sky130/transmission_gate/layout/fulladder_4bit.spice"
OUTPUT_CSV = "rca4_cin_cout_results_tg_sch.csv"
LOG_DIR = Path("logs_rca4")

MAX_WORKERS = 2          # netlist PEX ăn nhiều RAM; nếu bị kill (-9) thì giảm về 1
TIMEOUT_S = 900

# Chỉ đo 1 điều kiện: tt, VDD = 1.8 V, 27 C (muốn quét PVT thì thêm giá trị vào các list này)
CORNERS = ["tt"]
VDDS = [1.8]
TEMPS = [27]
# True: chỉ chạy 9 điều kiện tối thiểu (tt/ff/ss, VDD, nhiệt độ) thay vì 45
SUBSET_9 = False
MIN9 = [("tt", 1.80, 27), ("ff", 1.80, 27), ("ss", 1.80, 27),
        ("tt", 1.62, 27), ("tt", 1.98, 27), ("tt", 1.80, -40), ("tt", 1.80, 125),
        ("ss", 1.62, 125), ("ff", 1.98, -40)]

# Netlist kiểu LVS của xschem (có dòng *.PININFO, transistor chỉ có L, W, nf) thiếu ad/as/pd/ps/nrd/nrs,
# nên ngspice bỏ qua điện dung tiếp giáp => mạch chạy nhanh hơn bản mô phỏng trong xschem.
# True: tự thêm các tham số này (công thức của symbol sky130 trong xschem) vào bản sao của netlist.
PATCH_DIFF_PARAMS = True
SUBCKT_NAME = "fulladder_4bit"   # tên subckt mạch 4 bit (None = tự tìm)
LOAD_CAP_F = 10e-15     # tụ tải 10 fF ở Cout và các Sum (đơn vị FARAD)

# Cin = PULSE(0 VDD 0 TR TR PW PERIOD); mỗi tổ hợp (A, B) chiếm đúng 1 chu kỳ của Cin
TR_NS = 0.05             # thời gian lên/xuống (50 ps)
PW_NS = 2.0              # độ rộng xung Cin (2 ns)
PERIOD_NS = 4.0          # chu kỳ Cin (4 ns). RCA 4 bit chậm: nếu thấy "failed" thì tăng PW và PERIOD
AB_CHANGE_NS = 3.0       # A, B đổi tại (k-1)*PERIOD + 3 ns, khi Cin đã xuống xong (2.1 ns)
NBIT = 4
COMBOS = [(a, (~a) & 0xF) for a in range(16)]   # B = ~A: mọi bit đều propagate
T_STOP_NS = len(COMBOS) * PERIOD_NS             # 64 ns
assert 2 * TR_NS + PW_NS < AB_CHANGE_NS < PERIOD_NS, "A, B phải đổi sau khi Cin đã xuống và trước chu kỳ kế"


# ===================== TÌM SUBCKT VÀ NỐI CHÂN =====================
def classify_pin(p: str):
    k = p.lower()
    m = re.fullmatch(r"(a|b|s|sum)[\[<_]?(\d)[\]>]?", k)
    if m:
        kind = "s" if m.group(1) in ("s", "sum") else m.group(1)
        return f"{kind}{int(m.group(2))}"
    if k in ("cin", "ci", "c_in", "c0"):
        return "cin"
    if k in ("cout", "co", "c_out", "c4"):
        return "cout"
    if k in ("vdd", "vpwr", "vcc", "vpb"):
        return "vdd"
    if k in ("vss", "gnd", "vgnd", "gnd!", "vnb"):
        return "0"
    return None


def find_subckt(path: str):
    text = Path(path).read_text(errors="replace")
    text = re.sub(r"\n\+", " ", text)
    subs = re.findall(r"^\.subckt\s+(\S+)\s*(.*)$", text, re.I | re.M)
    if not subs:
        raise SystemExit(f"Không thấy .subckt nào trong {path}")
    if SUBCKT_NAME:
        cands = [s for s in subs if s[0].lower() == SUBCKT_NAME.lower()]
    else:
        # chọn subckt có nhiều chân dạng A0, A1, ... nhất (tức là mạch 4 bit, không phải cell 1 bit)
        def score(s):
            return sum(1 for p in s[1].split() if re.fullmatch(r"a[\[<_]?\d[\]>]?", p, re.I))
        best = max(score(s) for s in subs)
        cands = [s for s in subs if score(s) == best][-1:]
    if not cands:
        raise SystemExit(f"Không thấy subckt '{SUBCKT_NAME}'. Có: {[s[0] for s in subs]}")
    name, pins = cands[-1][0], cands[-1][1].split()
    return name, [p for p in pins if "=" not in p]


def dut_line():
    name, pins = find_subckt(DUT_PATH)
    nodes, dangling = [], []
    for i, p in enumerate(pins):
        n = classify_pin(p)
        if n is None:
            n = f"nc_{i}"
            dangling.append(p)
        nodes.append(n)
    need = {f"a{i}" for i in range(NBIT)} | {f"b{i}" for i in range(NBIT)} | {"cin", "cout"}
    if need - set(nodes):
        raise SystemExit(f"Subckt '{name}' thiếu chân {sorted(need - set(nodes))}. Các chân: {pins}")
    return f"Xdut {' '.join(nodes)} {name}", nodes, dangling


# ===================== SINH NETLIST =====================
_XTOR = re.compile(r"^(X\S+(?:\s+\S+){4}\s+sky130_fd_pr__\S+)(\s+.*)?$", re.I)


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


def dut_include():
    """Đường dẫn file DUT sẽ .include (bản đã vá nếu cần) và số transistor đã vá."""
    if not PATCH_DIFF_PARAMS:
        return DUT_PATH, 0
    new, n = patch_diffusion(Path(DUT_PATH).read_text(errors="replace"))
    if n == 0:
        return DUT_PATH, 0
    LOG_DIR.mkdir(exist_ok=True)
    out = (LOG_DIR / "dut_with_diffusion.spice").resolve()
    if not out.exists() or out.read_text(errors="replace") != new:
        out.write_text(new)
    return str(out), n


def fmt(x: float) -> str:
    return f"{x:.4f}".rstrip("0").rstrip(".")


def ab_values():
    """Giá trị từng bit của A, B theo từng tổ hợp (mỗi tổ hợp 1 chu kỳ)."""
    L = {}
    for i in range(NBIT):
        L[f"a{i}"] = [(a >> i) & 1 for a, _ in COMBOS]
        L[f"b{i}"] = [(b >> i) & 1 for _, b in COMBOS]
    return L


def pwl_source(sig: str, vals, vdd: float) -> str:
    """PWL cho A/B: giữ nguyên trong mỗi tổ hợp, đổi tại (k-1)*PERIOD + AB_CHANGE khi Cin đang ở mức thấp."""
    pts, prev = [(0.0, vals[0])], vals[0]
    for k in range(1, len(vals)):
        if vals[k] != prev:
            t = (k - 1) * PERIOD_NS + AB_CHANGE_NS
            pts += [(t, prev), (t + TR_NS, vals[k])]
            prev = vals[k]
    pts.append((T_STOP_NS, prev))
    items = [f"{t:.3f}n {vdd if v else 0}" for t, v in pts]
    rows = [" ".join(items[i:i + 8]) for i in range(0, len(items), 8)]
    return f"V{sig} {sig} 0 PWL(\n+ " + "\n+ ".join(rows) + ")"


def cin_source(vdd: float) -> str:
    tr = f"{round(TR_NS * 1000)}p"
    return f"Vcin cin 0 PULSE(0 {vdd} 0 {tr} {tr} {fmt(PW_NS)}n {fmt(PERIOD_NS)}n)"


def meas_block() -> str:
    out = ["* ---- Delay Cin -> Cout: cạnh lên và cạnh xuống của Cin trong từng tổ hợp ----"]
    for k, (a, b) in enumerate(COMBOS):
        tag = f"{a:04b}_{b:04b}"                       # A_B, bit cao nhất ở bên trái
        t_r = k * PERIOD_NS                            # Cin bắt đầu lên
        t_f = k * PERIOD_NS + TR_NS + PW_NS            # Cin bắt đầu xuống
        out.append(f".meas tran d_cincout_lh_{tag} TRIG AT={fmt(t_r + TR_NS / 2)}n "
                   f"TARG v(cout) VAL='vdd/2' RISE=1 TD={fmt(t_r)}n")
        out.append(f".meas tran d_cincout_hl_{tag} TRIG AT={fmt(t_f + TR_NS / 2)}n "
                   f"TARG v(cout) VAL='vdd/2' FALL=1 TD={fmt(t_f)}n")
    return "\n".join(out)


def build_netlist(corner: str, vdd: float, temp: int) -> str:
    sources = cin_source(vdd) + "\n" + "\n".join(pwl_source(n, v, vdd) for n, v in ab_values().items())
    dut, nodes, _ = dut_line()
    load = ""
    if LOAD_CAP_F > 0:
        loads = ["cout"] + [n for n in nodes if re.fullmatch(r"s\d", n)]
        load = "".join(f"Cl_{n} {n} 0 {LOAD_CAP_F}\n" for n in loads)
    return f"""* RCA4 Cin->Cout: corner={corner}, vdd={vdd}, temp={temp}
.lib {LIB_PATH} {corner}
.include {dut_include()[0]}
.param vdd = {vdd}
.temp {temp}
Vdd vdd 0 DC {vdd}
{sources}
{dut}
{load}.tran 10p {fmt(T_STOP_NS)}n
.save v(cin) v(cout) v(a0) v(b0)
{meas_block()}
.control
run
quit
.endc
.end
"""


# ===================== ĐỌC KẾT QUẢ =====================
MEAS_NAMES = [f"d_cincout_{e}_{a:04b}_{b:04b}" for a, b in COMBOS for e in ("lh", "hl")]
NUM_PATTERN = re.compile(r"^\s*([a-zA-Z0-9_]+)\s*=\s*([+-]?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)", re.M)


def parse_measurements(log_text: str):
    found = {n: None for n in MEAS_NAMES}
    for m in NUM_PATTERN.finditer(log_text):
        key = m.group(1).lower()
        if key in found:
            found[key] = float(m.group(2))
    failed = len(re.findall(r"^\s*d_cincout\S*\s+failed", log_text, re.M | re.I))
    return found, failed


def run_single_case(idx: int, corner: str, vdd: float, temp: int) -> dict:
    case_id = f"{corner}_vdd{vdd}_t{temp}"
    netlist = build_netlist(corner, vdd, temp)
    LOG_DIR.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix=f"rca4_{idx:02d}_") as tmp:
        sp = Path(tmp) / "sim.sp"
        sp.write_text(netlist, encoding="utf-8")
        try:
            proc = subprocess.run([NGSPICE_BIN, "-b", str(sp)], cwd=tmp,
                                  capture_output=True, text=True, timeout=TIMEOUT_S)
            rc, log = proc.returncode, (proc.stdout or "") + "\n" + (proc.stderr or "")
        except subprocess.TimeoutExpired as e:
            rc, log = -999, f"TIMEOUT sau {TIMEOUT_S}s\n{e.stdout or ''}"
    (LOG_DIR / f"{case_id}.log").write_text(log, encoding="utf-8")
    (LOG_DIR / f"{case_id}.sp").write_text(netlist, encoding="utf-8")

    meas, failed = parse_measurements(log)
    ok = {k: v for k, v in meas.items() if v is not None}
    lh = {k: v for k, v in ok.items() if "_lh_" in k}
    hl = {k: v for k, v in ok.items() if "_hl_" in k}
    worst_name = max(ok, key=ok.get) if ok else None
    row = {
        "case_idx": idx, "case_id": case_id, "corner": corner, "vdd": vdd, "temp": temp,
        "returncode": rc, "n_failed": failed, "n_ok": len(ok),
        "cin_cout_lh_max_s": max(lh.values()) if lh else None,
        "cin_cout_hl_max_s": max(hl.values()) if hl else None,
        "cin_cout_worst_s": ok[worst_name] if worst_name else None,
        "cin_cout_avg_s": sum(ok.values()) / len(ok) if ok else None,
        "worst_case_meas": worst_name,
    }
    row.update(meas)
    return row


def ps(x):
    return x * 1e12 if x is not None else float("nan")


def main():
    cases = MIN9 if SUBSET_9 else list(itertools.product(CORNERS, VDDS, TEMPS))
    total = len(cases)
    dut, _, dangling = dut_line()
    print(f"DUT: {dut}")
    inc, npatched = dut_include()
    if npatched:
        print(f"Đã thêm ad/as/pd/ps/nrd/nrs cho {npatched} transistor (bản sao: {inc})")
    if dangling:
        print(f"Cảnh báo: các chân sau không nhận diện được, để hở: {dangling}")
    print(f"{total} ca, {MAX_WORKERS} tiến trình song song, chu kỳ Cin {PERIOD_NS} ns, mô phỏng {T_STOP_NS:g} ns/ca\n")

    results = []
    with ProcessPoolExecutor(max_workers=MAX_WORKERS) as ex:
        futs = [ex.submit(run_single_case, i + 1, c, v, t) for i, (c, v, t) in enumerate(cases)]
        for fut in as_completed(futs):
            r = fut.result()
            results.append(r)
            if r["returncode"] != 0:
                status = f"ERR({r['returncode']})"
            elif r["n_failed"]:
                status = f"{r['n_failed']} meas failed"
            else:
                status = "OK"
            print(f"[{r['case_idx']:02d}/{total}] {r['corner']:2s} VDD={r['vdd']:.2f} T={r['temp']:4d}C | {status:15s}"
                  f"| lh_max={ps(r['cin_cout_lh_max_s']):7.1f} ps"
                  f"| hl_max={ps(r['cin_cout_hl_max_s']):7.1f} ps"
                  f"| worst={ps(r['cin_cout_worst_s']):7.1f} ps")

    results.sort(key=lambda r: r["case_idx"])
    fields = ["case_idx", "case_id", "corner", "vdd", "temp", "returncode", "n_failed", "n_ok",
              "cin_cout_lh_max_s", "cin_cout_hl_max_s", "cin_cout_worst_s", "cin_cout_avg_s",
              "worst_case_meas", *MEAS_NAMES]
    with open(OUTPUT_CSV, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows(results)

    bad = [r["case_id"] for r in results if r["returncode"] != 0 or r["n_failed"] or r["n_ok"] < len(MEAS_NAMES)]
    print(f"\nĐã lưu {OUTPUT_CSV}. Log từng ca nằm trong {LOG_DIR}/")
    if bad:
        print("Các ca cần kiểm tra (lỗi/failed/thiếu phép đo):", ", ".join(bad))


if __name__ == "__main__":
    main()