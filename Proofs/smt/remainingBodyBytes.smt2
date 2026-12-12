; id: remainingBodyBytes
; claim: formal contract and trap-freedom proof for FrontMatter.remainingBodyBytes(bodyStart:totalBytes:)
; expect: sat unsat unsat unsat unsat
(set-logic QF_BV)
(declare-const |bodyStart| (_ BitVec 64))
(declare-const |totalBytes| (_ BitVec 64))

; obligation: remainingBodyBytes_non_vacuity (preconditions of `FrontMatter.remainingBodyBytes(bodyStart:totalBytes:)` are satisfiable (non-vacuous))
(push)
(assert (and (bvsge |bodyStart| (_ bv0 64)) (bvsge |totalBytes| |bodyStart|)))
(check-sat)
(pop)

; obligation: remainingBodyBytes_trap-freedom_1 (checked `-` does not overflow)
(push)
(assert (and (and (bvsge |bodyStart| (_ bv0 64)) (bvsge |totalBytes| |bodyStart|)) (not (= (bvsub ((_ sign_extend 1) |totalBytes|) ((_ sign_extend 1) |bodyStart|)) ((_ sign_extend 1) ((_ extract 63 0) (bvsub ((_ sign_extend 1) |totalBytes|) ((_ sign_extend 1) |bodyStart|))))))))
(check-sat)
(pop)

; obligation: remainingBodyBytes_ensures_1 (postcondition `result >= 0` holds on all exit paths)
(push)
(assert (and (and (bvsge |bodyStart| (_ bv0 64)) (bvsge |totalBytes| |bodyStart|)) (not (bvsge (bvsub |totalBytes| |bodyStart|) (_ bv0 64)))))
(check-sat)
(pop)

; obligation: remainingBodyBytes_ensures_2 (postcondition `result <= totalBytes` holds on all exit paths)
(push)
(assert (and (and (bvsge |bodyStart| (_ bv0 64)) (bvsge |totalBytes| |bodyStart|)) (not (bvsle (bvsub |totalBytes| |bodyStart|) |totalBytes|))))
(check-sat)
(pop)

; obligation: remainingBodyBytes_ensures_3 (postcondition `bodyStart + result == totalBytes` holds on all exit paths)
(push)
(assert (and (and (bvsge |bodyStart| (_ bv0 64)) (bvsge |totalBytes| |bodyStart|)) (not (= (bvadd |bodyStart| (bvsub |totalBytes| |bodyStart|)) |totalBytes|))))
(check-sat)
(pop)
