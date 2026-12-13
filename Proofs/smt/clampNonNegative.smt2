; id: clampNonNegative
; claim: formal contract and trap-freedom proof for MarkupLimits.clampNonNegative(_:)
; expect: unsat
(set-logic QF_BV)
(declare-const |value| (_ BitVec 64))

; obligation: clampNonNegative_ensures_1 (postcondition `result >= 0` holds on all exit paths)
(push)
(assert (and true (not (bvsge (ite (bvslt |value| (_ bv0 64)) (_ bv0 64) |value|) (_ bv0 64)))))
(check-sat)
(pop)
