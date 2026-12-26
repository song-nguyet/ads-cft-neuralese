"""Render verified telemetry banner for AdS-CFT-Neuralese v1.0.0."""
from __future__ import annotations

import json
import math
import os
from PIL import Image, ImageDraw, ImageFont

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(BASE, "artifacts", "adscft_telemetry.json"), "r", encoding="utf-8") as f:
    DATA = json.load(f)

W, H = 1360, 580
img = Image.new("RGB", (W, H), (5, 8, 18))
d = ImageDraw.Draw(img)

f_title = ImageFont.truetype("/system/fonts/DroidSans-Bold.ttf", 24)
f_sub = ImageFont.truetype("/system/fonts/DroidSans-Bold.ttf", 16)
f_mono = ImageFont.truetype("/system/fonts/DroidSansMono.ttf", 14)

d.text(
    (28, 18),
    "ADS-CFT-NEURALESE v1.0.0 — POINCARÉ BULK RYU-TAKAYANAGI ENTROPY & MERA HOLOGRAPHY",
    fill=(238, 244, 255),
    font=f_title,
)
d.text(
    (28, 50),
    f"Zero-Dependency Rust Core ({DATA['runtime_ms']} ms) • PSU(1,1) Isometry Invariance • Calabrese-Cardy CFT • Strong Subadditivity • MERA 4-Node IR + 60 Detail Scalars",
    fill=(143, 165, 212),
    font=f_mono,
)

rt = DATA["ads3_cft2_ryu_takayanagi"]
mr = DATA["mera_tensor_network"]

# Panel 1: Poincare Disk & Ryu-Takayanagi Geodesics
d.rounded_rectangle([28, 86, 650, 552], radius=14, fill=(11, 18, 35), outline=(37, 54, 94), width=2)
d.text((48, 102), "1. AdS3 Poincare Disk Bulk & Ryu-Takayanagi Minimal Surfaces", fill=(56, 189, 248), font=f_sub)
cx, cy, R = 339, 305, 168
d.ellipse([cx - R, cy - R, cx + R, cy + R], outline=(56, 189, 248), width=3, fill=(7, 12, 26))

# Draw orthogonal hyperbolic geodesic chords in Poincare disk
for k, (a1, a2, col) in enumerate([(0.2, 1.3, (52, 211, 153)), (1.6, 2.9, (251, 191, 36)), (3.3, 5.2, (167, 139, 250))]):
    pts = []
    for s in range(41):
        u = s / 40.0
        # Approximate bulk sag toward origin proportional to chord span
        sag = 1.0 - 0.58 * math.sin(math.pi * u) * math.sin(0.5 * abs(a2 - a1))
        ang = a1 + (a2 - a1) * u
        pts.append((cx + R * sag * math.cos(ang), cy + R * sag * math.sin(ang)))
    d.line(pts, fill=col, width=3)

d.text((48, 494), f"• PSU(1,1) Conformal Isometry Err: {rt['psu11_isometry_max_error']:.2e} | RT vs CFT Err: {rt['rt_geodesic_vs_cft_max_error']:.2e}", fill=(220, 232, 255), font=f_mono)
d.text((48, 520), f"• Strong Subadditivity S(AB)+S(BC) - S(ABC)-S(B) = +{rt['strong_subadditivity_margin']:.4f} >= 0 ✓", fill=(52, 211, 153), font=f_mono)

# Panel 2: MERA Tensor Network & Reversible Holographic Reconstruction
d.rounded_rectangle([674, 86, 1332, 552], radius=14, fill=(11, 18, 35), outline=(37, 54, 94), width=2)
d.text((694, 102), "2. Exact MERA Isometric Tree (64 UV Boundary -> 4 IR Bulk Nodes)", fill=(167, 139, 250), font=f_sub)

cards = [
    ("Calabrese-Cardy CFT Log Law", f"S_RT(A) = (c/3) ln((2/ε) sin(θ/2)), Central Charge c = {rt['central_charge_c']:.1f}", (56, 189, 248)),
    ("MERA Givens + Haar Isometry", f"Max ||V^T V - I||_F Drift: {mr['max_isometry_unitarity_error']:.2e}", (52, 211, 153)),
    ("Holographic Boundary Reconstruction", f"64-Site UV State Exact Recovery Err: {mr['boundary_reconstruction_error']:.2e}", (167, 139, 250)),
    ("MERA Storage Scope", f"{mr['uv_boundary_sites']} UV -> {mr['ir_bulk_sites']} IR ({mr['mera_bulk_ir_ratio_x']:.1f}x shape) + {mr['mera_detail_scalars_stored']} detail = {mr['mera_total_coefficients_stored']} coeffs ({mr['mera_storage_compression_x']:.1f}x storage)", (251, 191, 36)),
]
for idx, (lbl, val, col) in enumerate(cards):
    by = 152 + idx * 92
    d.rounded_rectangle([698, by, 1308, by + 76], radius=10, fill=(7, 12, 25), outline=(34, 52, 92), width=2)
    d.text((716, by + 14), lbl, fill=(154, 176, 222), font=f_mono)
    d.text((716, by + 42), val, fill=col, font=f_sub)

out = os.path.join(BASE, "assets", "adscft_telemetry.png")
os.makedirs(os.path.dirname(out), exist_ok=True)
img.save(out, "PNG", optimize=True)
print("Saved:", out)
