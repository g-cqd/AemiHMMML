; id: clampBytes
; claim: formal contract and trap-freedom proof for MarkupLimits.clampBytes(_:to:)
; expect: sat unsat unsat
(set-logic QF_BV)
(declare-const |value| (_ BitVec 64))
(declare-const |ceiling| (_ BitVec 64))

; obligation: clampBytes_non_vacuity (preconditions of `MarkupLimits.clampBytes(_:to:)` are satisfiable (non-vacuous))
(push)
(assert (bvsge |ceiling| (_ bv0 64)))
(check-sat)
(pop)

; obligation: clampBytes_ensures_1 (postcondition `result >= 0` holds on all exit paths)
(push)
(assert (or (and (and (bvsge |ceiling| (_ bv0 64)) (bvslt |value| (_ bv0 64))) (not (bvsge (_ bv0 64) (_ bv0 64)))) (and (and (and (bvsge |ceiling| (_ bv0 64)) (not (bvslt |value| (_ bv0 64)))) (bvsgt |value| |ceiling|)) (not (bvsge |ceiling| (_ bv0 64)))) (and (and (and (bvsge |ceiling| (_ bv0 64)) (not (bvslt |value| (_ bv0 64)))) (not (bvsgt |value| |ceiling|))) (not (bvsge |value| (_ bv0 64))))))
(check-sat)
(pop)

; obligation: clampBytes_ensures_2 (postcondition `result <= ceiling` holds on all exit paths)
(push)
(assert (or (and (and (bvsge |ceiling| (_ bv0 64)) (bvslt |value| (_ bv0 64))) (not (bvsle (_ bv0 64) |ceiling|))) (and (and (and (bvsge |ceiling| (_ bv0 64)) (not (bvslt |value| (_ bv0 64)))) (bvsgt |value| |ceiling|)) (not (bvsle |ceiling| |ceiling|))) (and (and (and (bvsge |ceiling| (_ bv0 64)) (not (bvslt |value| (_ bv0 64)))) (not (bvsgt |value| |ceiling|))) (not (bvsle |value| |ceiling|)))))
(check-sat)
(pop)
