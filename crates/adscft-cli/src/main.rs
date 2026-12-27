use std::env;
use std::fs;
use std::path::PathBuf;
use std::time::Instant;

use adscft_core::hyperbolic_ryu_takayanagi::run_ryu_takayanagi_suite;
use adscft_core::mera_holography::run_mera_holographic_decomposition;

fn run_verification(out_dir: PathBuf) -> Result<(), String> {
    let t0 = Instant::now();
    fs::create_dir_all(&out_dir).map_err(|e| e.to_string())?;

    let rt = run_ryu_takayanagi_suite();
    let mera = run_mera_holographic_decomposition();
    let ms = t0.elapsed().as_secs_f64() * 1000.0;

    let report = format!(
        "{{\n  \"engine\": \"ADS-CFT-NEURALESE v1.0.0 Zero-Dependency Rust Hyperbolic Bulk & MERA Holographic Core\",\n  \"runtime_ms\": {:.2},\n  \"ads3_cft2_ryu_takayanagi\": {{\n    \"central_charge_c\": {:.2},\n    \"uv_cutoff_eps\": {:.6},\n    \"psu11_isometry_max_error\": {:.15},\n    \"rt_geodesic_vs_cft_max_error\": {:.8},\n    \"s_ab\": {:.6},\n    \"s_bc\": {:.6},\n    \"s_abc\": {:.6},\n    \"s_b\": {:.6},\n    \"strong_subadditivity_margin\": {:.6},\n    \"strong_subadditivity_satisfied\": {}\n  }},\n  \"mera_tensor_network\": {{\n    \"uv_boundary_sites\": {},\n    \"ir_bulk_sites\": {},\n    \"mera_depth_layers\": {},\n    \"max_isometry_unitarity_error\": {:.16},\n    \"boundary_reconstruction_error\": {:.16},\n    \"mera_bulk_ir_ratio_x\": {:.2},\n    \"mera_detail_scalars_stored\": {},\n    \"mera_total_coefficients_stored\": {},\n    \"mera_storage_compression_x\": {:.2}\n  }}\n}}\n",
        ms,
        rt.central_charge_c,
        rt.uv_cutoff_eps,
        rt.psu11_isometry_max_error,
        rt.rt_geodesic_vs_cft_max_error,
        rt.s_interval_ab,
        rt.s_interval_bc,
        rt.s_interval_abc,
        rt.s_interval_b,
        rt.strong_subadditivity_margin,
        rt.strong_subadditivity_satisfied,
        mera.uv_boundary_sites,
        mera.ir_bulk_sites,
        mera.mera_depth_layers,
        mera.max_isometry_unitarity_error,
        mera.boundary_reconstruction_error,
        mera.mera_bulk_ir_ratio_x,
        mera.mera_detail_scalars_stored,
        mera.mera_total_coefficients_stored,
        mera.mera_storage_compression_x
    );

    fs::write(out_dir.join("adscft_telemetry.json"), &report).map_err(|e| e.to_string())?;
    println!("{report}");
    Ok(())
}

fn main() {
    let args: Vec<String> = env::args().collect();
    let dir = args
        .get(2)
        .map(PathBuf::from)
        .unwrap_or_else(|| PathBuf::from("artifacts"));
    if let Err(e) = run_verification(dir) {
        eprintln!("Error: {e}");
        std::process::exit(1);
    }
}
