; id: totalViolations
; claim: formal contract and trap-freedom proof for Diagnostics.totalViolations(recordedCount:droppedCount:)
; expect: sat unsat unsat unsat unsat
(set-logic QF_BV)
(declare-const |recordedCount| (_ BitVec 64))
(declare-const |droppedCount| (_ BitVec 64))

; obligation: totalViolations_non_vacuity (preconditions of `Diagnostics.totalViolations(recordedCount:droppedCount:)` are satisfiable (non-vacuous))
(push)
(assert (and (and (bvsge |recordedCount| (_ bv0 64)) (bvsle |recordedCount| (_ bv1000000000 64))) (and (bvsge |droppedCount| (_ bv0 64)) (bvsle |droppedCount| (_ bv1000000000 64)))))
(check-sat)
(pop)

; obligation: totalViolations_trap-freedom_1 (checked `+` does not overflow)
(push)
(assert (and (and (and (bvsge |recordedCount| (_ bv0 64)) (bvsle |recordedCount| (_ bv1000000000 64))) (and (bvsge |droppedCount| (_ bv0 64)) (bvsle |droppedCount| (_ bv1000000000 64)))) (not (= (bvadd ((_ sign_extend 1) |recordedCount|) ((_ sign_extend 1) |droppedCount|)) ((_ sign_extend 1) ((_ extract 63 0) (bvadd ((_ sign_extend 1) |recordedCount|) ((_ sign_extend 1) |droppedCount|))))))))
(check-sat)
(pop)

; obligation: totalViolations_ensures_1 (postcondition `result >= recordedCount` holds on all exit paths)
(push)
(assert (and (and (and (bvsge |recordedCount| (_ bv0 64)) (bvsle |recordedCount| (_ bv1000000000 64))) (and (bvsge |droppedCount| (_ bv0 64)) (bvsle |droppedCount| (_ bv1000000000 64)))) (not (bvsge (bvadd |recordedCount| |droppedCount|) |recordedCount|))))
(check-sat)
(pop)

; obligation: totalViolations_ensures_2 (postcondition `result >= droppedCount` holds on all exit paths)
(push)
(assert (and (and (and (bvsge |recordedCount| (_ bv0 64)) (bvsle |recordedCount| (_ bv1000000000 64))) (and (bvsge |droppedCount| (_ bv0 64)) (bvsle |droppedCount| (_ bv1000000000 64)))) (not (bvsge (bvadd |recordedCount| |droppedCount|) |droppedCount|))))
(check-sat)
(pop)

; obligation: totalViolations_ensures_3 (postcondition `result == recordedCount + droppedCount` holds on all exit paths)
(push)
(assert (and (and (and (bvsge |recordedCount| (_ bv0 64)) (bvsle |recordedCount| (_ bv1000000000 64))) (and (bvsge |droppedCount| (_ bv0 64)) (bvsle |droppedCount| (_ bv1000000000 64)))) (not (= (bvadd |recordedCount| |droppedCount|) (bvadd |recordedCount| |droppedCount|)))))
(check-sat)
(pop)
