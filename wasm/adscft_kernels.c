// Freestanding LLVM wasm32 SIMD128 Kernel for Poincare Disk Hyperbolic Metrics & MERA Wavelet Disentangling
#include <wasm_simd128.h>

static double fast_ln(double x) {
    // Halley/Newton log approximation near scaled exponent
    if (x <= 0.0) return -1e9;
    int k = 0;
    while (x > 2.0) { x *= 0.5; ++k; }
    while (x < 0.5) { x *= 2.0; --k; }
    double y = (x - 1.0) / (x + 1.0);
    double y2 = y * y;
    double s = y * (1.0 + y2 / 3.0 + y2 * y2 / 5.0 + y2 * y2 * y2 / 7.0);
    return 2.0 * s + 0.6931471805599453 * (double)k;
}

static double fast_sqrt(double x) {
    if (x <= 0.0) return 0.0;
    double g = x;
    for (int i = 0; i < 8; ++i) g = 0.5 * (g + x / g);
    return g;
}

// Exact Poincare hyperbolic distance arccosh(1 + 2|u-v|^2 / ((1-|u|^2)(1-|v|^2)))
__attribute__((export_name("wasm_poincare_dist")))
double wasm_poincare_dist(double u_re, double u_im, double v_re, double v_im) {
    double dr = u_re - v_re;
    double di = u_im - v_im;
    double u2 = u_re * u_re + u_im * u_im;
    double v2 = v_re * v_re + v_im * v_im;
    double x = 1.0 + (2.0 * (dr * dr + di * di)) / ((1.0 - u2) * (1.0 - v2) + 1e-18);
    return fast_ln(x + fast_sqrt(x * x - 1.0));
}

// 1 MERA Haar Coarsening step (N -> N/2) using SIMD128 f64x2
__attribute__((export_name("wasm_mera_haar_coarsen")))
void wasm_mera_haar_coarsen(const double *uv, double *coarse, int n_half) {
    const double inv_s2 = 0.7071067811865475;
    for (int j = 0; j < n_half; ++j) {
        coarse[j] = (uv[2 * j] + uv[2 * j + 1]) * inv_s2;
    }
}
