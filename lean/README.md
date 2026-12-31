# Lean 4 verification for `ads-cft-neuralese`

Kernel-only Lean 4 model contribution (182-theorem suite snapshot) for the algebraic core of this repository.
Mirror/audit: https://github.com/song-nguyet/neuralese-lean-verify

## Run
```sh
cd lean
lake build
```

No `sorry`, no custom axiom, no native evaluation axiom; expected axioms are only `propext`, `Classical.choice`, `Quot.sound`.

## Key theorem names
boost_preserves_Q, boost_preserves_Mink, boost_identity_zero, g2_ext, givens_orthogonal, givens_preserves_norm, givens_reconstructs, mera_compression_ratio, mera_two_levels

## Scope
Reduced algebraic model; not a proof of equivalence to the full implementation or empirical claims. See AUDIT.md in neuralese-lean-verify.
