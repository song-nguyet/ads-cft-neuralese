use std::fs;
use std::path::Path;

#[test]
fn telemetry_discloses_mera_storage_scope() {
    let path = Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../../artifacts/adscft_telemetry.json");
    let text = fs::read_to_string(&path).expect("committed telemetry artifact must be readable");
    assert!(text.contains("\"mera_bulk_ir_ratio_x\": 16.00"));
    assert!(text.contains("\"mera_detail_scalars_stored\": 60"));
    assert!(text.contains("\"mera_total_coefficients_stored\": 64"));
    assert!(text.contains("\"mera_storage_compression_x\": 1.00"));
    assert!(!text.contains("kv_cache_compression_x"));
    assert!(!text.contains("area_law_compression_ratio_x"));
}
