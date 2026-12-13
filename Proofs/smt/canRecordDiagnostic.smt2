; id: canRecordDiagnostic
; claim: formal contract and trap-freedom proof for Diagnostics.canRecordDiagnostic(recordedCount:capacity:)
; expect: sat unsat
(set-logic QF_BV)
(declare-const |recordedCount| (_ BitVec 64))
(declare-const |capacity| (_ BitVec 64))

; obligation: canRecordDiagnostic_non_vacuity (preconditions of `Diagnostics.canRecordDiagnostic(recordedCount:capacity:)` are satisfiable (non-vacuous))
(push)
(assert (and (bvsge |recordedCount| (_ bv0 64)) (bvsge |capacity| (_ bv0 64))))
(check-sat)
(pop)

; obligation: canRecordDiagnostic_ensures_1 (postcondition `implies(result, recordedCount < capacity)` holds on all exit paths)
(push)
(assert (and (and (bvsge |recordedCount| (_ bv0 64)) (bvsge |capacity| (_ bv0 64))) (not (=> (bvslt |recordedCount| |capacity|) (bvslt |recordedCount| |capacity|)))))
(check-sat)
(pop)
