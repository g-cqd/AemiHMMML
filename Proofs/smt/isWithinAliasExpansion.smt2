; id: isWithinAliasExpansion
; claim: formal contract and trap-freedom proof for MarkupLimits.isWithinAliasExpansion(current:addition:limit:)
; expect: sat unsat unsat
(set-logic QF_BV)
(declare-const |current| (_ BitVec 64))
(declare-const |addition| (_ BitVec 64))
(declare-const |limit| (_ BitVec 64))

; obligation: isWithinAliasExpansion_non_vacuity (preconditions of `MarkupLimits.isWithinAliasExpansion(current:addition:limit:)` are satisfiable (non-vacuous))
(push)
(assert (and (bvsge |current| (_ bv0 64)) (bvsle |current| (_ bv1000000000 64)) (bvsge |addition| (_ bv0 64)) (bvsle |addition| (_ bv1000000000 64)) (bvsge |limit| (_ bv0 64))))
(check-sat)
(pop)

; obligation: isWithinAliasExpansion_trap-freedom_1 (checked `+` does not overflow)
(push)
(assert (and (and (bvsge |current| (_ bv0 64)) (bvsle |current| (_ bv1000000000 64)) (bvsge |addition| (_ bv0 64)) (bvsle |addition| (_ bv1000000000 64)) (bvsge |limit| (_ bv0 64))) (not (= (bvadd ((_ sign_extend 1) |current|) ((_ sign_extend 1) |addition|)) ((_ sign_extend 1) ((_ extract 63 0) (bvadd ((_ sign_extend 1) |current|) ((_ sign_extend 1) |addition|))))))))
(check-sat)
(pop)

; obligation: isWithinAliasExpansion_ensures_1 (postcondition `implies(result, current + addition <= limit)` holds on all exit paths)
(push)
(assert (and (and (bvsge |current| (_ bv0 64)) (bvsle |current| (_ bv1000000000 64)) (bvsge |addition| (_ bv0 64)) (bvsle |addition| (_ bv1000000000 64)) (bvsge |limit| (_ bv0 64))) (not (=> (bvsle (bvadd |current| |addition|) |limit|) (bvsle (bvadd |current| |addition|) |limit|)))))
(check-sat)
(pop)
