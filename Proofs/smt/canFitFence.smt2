; id: canFitFence
; claim: formal contract and trap-freedom proof for FrontMatter.canFitFence(offset:totalBytes:)
; expect: sat unsat unsat unsat
(set-logic QF_BV)
(declare-const |offset| (_ BitVec 64))
(declare-const |totalBytes| (_ BitVec 64))

; obligation: canFitFence_non_vacuity (preconditions of `FrontMatter.canFitFence(offset:totalBytes:)` are satisfiable (non-vacuous))
(push)
(assert (and (bvsge |offset| (_ bv0 64)) (bvsge |totalBytes| (_ bv0 64)) (bvsle |offset| (_ bv1000000000 64))))
(check-sat)
(pop)

; obligation: canFitFence_trap-freedom_1 (checked `+` does not overflow)
(push)
(assert (and (and (bvsge |offset| (_ bv0 64)) (bvsge |totalBytes| (_ bv0 64)) (bvsle |offset| (_ bv1000000000 64))) (not (= (bvadd ((_ sign_extend 1) |offset|) ((_ sign_extend 1) (_ bv3 64))) ((_ sign_extend 1) ((_ extract 63 0) (bvadd ((_ sign_extend 1) |offset|) ((_ sign_extend 1) (_ bv3 64)))))))))
(check-sat)
(pop)

; obligation: canFitFence_ensures_1 (postcondition `implies(result, offset + 3 <= totalBytes)` holds on all exit paths)
(push)
(assert (and (and (bvsge |offset| (_ bv0 64)) (bvsge |totalBytes| (_ bv0 64)) (bvsle |offset| (_ bv1000000000 64))) (not (=> (bvsle (bvadd |offset| (_ bv3 64)) |totalBytes|) (bvsle (bvadd |offset| (_ bv3 64)) |totalBytes|)))))
(check-sat)
(pop)

; obligation: canFitFence_ensures_2 (postcondition `implies(offset + 3 > totalBytes, !result)` holds on all exit paths)
(push)
(assert (and (and (bvsge |offset| (_ bv0 64)) (bvsge |totalBytes| (_ bv0 64)) (bvsle |offset| (_ bv1000000000 64))) (not (=> (bvsgt (bvadd |offset| (_ bv3 64)) |totalBytes|) (not (bvsle (bvadd |offset| (_ bv3 64)) |totalBytes|))))))
(check-sat)
(pop)
