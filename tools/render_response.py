"""Render the documentation figure from the shipped Simulink CSV (stdlib only)."""
import csv
import math
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / "docs" / "assets"


def render(csv_path):
    with csv_path.open(encoding="utf-8-sig", newline="") as source:
        points = [(float(r["time_s"]), float(r["reference_mps"]), float(r["speed_mps"]))
                  for r in csv.DictReader(source)]
    if (len(points) < 2 or any(not math.isfinite(v) for row in points for v in row)
            or any(b[0] <= a[0] for a, b in zip(points, points[1:]))):
        raise ValueError("Expected finite speed logs on a strictly increasing time axis.")
    start, end = points[0][0], points[-1][0]
    low = 4 * math.floor(min(0, *(min(r, v) for _, r, v in points)) / 4)
    high = max(low + 4, 4 * math.ceil(max(max(r, v) for _, r, v in points) / 4))
    x = lambda t: 66 + 558 * (t - start) / (end - start)
    y = lambda v: 192 - 136 * (v - low) / (high - low)
    ticks_t = [start + (end - start) * i / 6 for i in range(7)]
    ticks_v = [low + (high - low) * i / 3 for i in range(4)]
    grid = [f'<path d="M66 {y(v):.2f}H624"/>' for v in ticks_v]
    grid += [f'<path d="M{x(t):.2f} 39V192" stroke-dasharray="2 5"/>' for t in ticks_t]
    labels = [f'<text x="55" y="{y(v)+5:.2f}" text-anchor="end">{v:g}</text>' for v in ticks_v]
    labels += [f'<text x="{x(t):.2f}" y="215" text-anchor="middle">{t:g}</text>' for t in ticks_t]
    reference = [f'M{x(start):.2f} {y(points[0][1]):.2f}']
    actual = []
    last_ref = points[0][1]
    for i, (t, target, v) in enumerate(points):
        if target != last_ref:
            reference.append(f'H{x(t):.2f}V{y(target):.2f}')
            last_ref = target
        actual.append(f'{"L" if i else "M"}{x(t):.2f} {y(v):.2f}')
    reference.append(f'H{x(end):.2f}')
    peak = max(v for _, _, v in points)
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="672" height="244" viewBox="0 0 672 244" role="img" aria-labelledby="title desc">
<title id="title">目标与实际速度随时间的变化</title>
<desc id="desc">{len(points)} 个采样点，时间 {start:g} 至 {end:g} s，实际峰值 {peak:.3f} m/s。虚线代表阶跃指令，实线代表车辆速度。</desc>
<rect width="672" height="244" fill="#faf8ef"/>
<g stroke="#d1d6c9" stroke-width="1">{"".join(grid)}</g>
<g font-family="Consolas,monospace" font-size="15" fill="#41574e"><text x="32" y="24">m/s</text>{"".join(labels)}<text x="645" y="215">s</text></g>
<path id="reference" d="{" ".join(reference)}" fill="none" stroke="#aa4a20" stroke-width="2.2" stroke-dasharray="7 5" stroke-linejoin="round"/>
<path id="vehicle" d="{" ".join(actual)}" fill="none" stroke="#17614c" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"/>
</svg>
'''


if __name__ == "__main__":
    (ASSETS / "longitudinal-response.svg").write_bytes(
        render(ASSETS / "longitudinal-run.csv").encode("utf-8"))
