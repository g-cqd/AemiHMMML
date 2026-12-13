; id: isWithinNestingDepth
; claim: formal contract and trap-freedom proof for MarkupLimits.isWithinNestingDepth(blockDepth:flowDepth:limit:)
; expect: sat unsat unsat
(set-logic QF_BV)
(declare-const |blockDepth| (_ BitVec 64))
(declare-const |flowDepth| (_ BitVec 64))
(declare-const |limit| (_ BitVec 64))

; obligation: isWithinNestingDepth_non_vacuity (preconditions of `MarkupLimits.isWithinNestingDepth(blockDepth:flowDepth:limit:)` are satisfiable (non-vacuous))
(push)
(assert (and (and (bvsge |blockDepth| (_ bv0 64)) (bvsle |blockDepth| (_ bv1000000 64))) (and (bvsge |flowDepth| (_ bv0 64)) (bvsle |flowDepth| (_ bv1000000 64))) (bvsge |limit| (_ bv0 64))))
(check-sat)
(pop)

; obligation: isWithinNestingDepth_trap-freedom_1 (checked `+` does not overflow)
(push)
(assert (and (and (and (bvsge |blockDepth| (_ bv0 64)) (bvsle |blockDepth| (_ bv1000000 64))) (and (bvsge |flowDepth| (_ bv0 64)) (bvsle |flowDepth| (_ bv1000000 64))) (bvsge |limit| (_ bv0 64))) (not (= (bvadd ((_ sign_extend 1) |blockDepth|) ((_ sign_extend 1) |flowDepth|)) ((_ sign_extend 1) ((_ extract 63 0) (bvadd ((_ sign_extend 1) |blockDepth|) ((_ sign_extend 1) |flowDepth|))))))))
(check-sat)
(pop)

; obligation: isWithinNestingDepth_ensures_1 (postcondition `implies(result, blockDepth + flowDepth <= limit)` holds on all exit paths)
(push)
(assert (and (and (and (bvsge |blockDepth| (_ bv0 64)) (bvsle |blockDepth| (_ bv1000000 64))) (and (bvsge |flowDepth| (_ bv0 64)) (bvsle |flowDepth| (_ bv1000000 64))) (bvsge |limit| (_ bv0 64))) (not (=> (bvsle (bvadd |blockDepth| |flowDepth|) |limit|) (bvsle (bvadd |blockDepth| |flowDepth|) |limit|)))))
(check-sat)
(pop)
