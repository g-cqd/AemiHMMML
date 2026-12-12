; id: isContentWithinHead
; claim: formal contract and trap-freedom proof for FrontMatter.isContentWithinHead(rangeStart:rangeEnd:contentStart:contentEnd:)
; expect: sat unsat
(set-logic QF_BV)
(declare-const |rangeStart| (_ BitVec 64))
(declare-const |rangeEnd| (_ BitVec 64))
(declare-const |contentStart| (_ BitVec 64))
(declare-const |contentEnd| (_ BitVec 64))

; obligation: isContentWithinHead_non_vacuity (preconditions of `FrontMatter.isContentWithinHead(rangeStart:rangeEnd:contentStart:contentEnd:)` are satisfiable (non-vacuous))
(push)
(assert (and (bvsge |rangeStart| (_ bv0 64)) (bvsge |rangeEnd| |rangeStart|) (bvsge |contentStart| (_ bv0 64)) (bvsge |contentEnd| |contentStart|)))
(check-sat)
(pop)

; obligation: isContentWithinHead_ensures_1 (postcondition `implies(result, contentStart >= rangeStart && contentEnd <= rangeEnd)` holds on all exit paths)
(push)
(assert (and (and (bvsge |rangeStart| (_ bv0 64)) (bvsge |rangeEnd| |rangeStart|) (bvsge |contentStart| (_ bv0 64)) (bvsge |contentEnd| |contentStart|)) (not (=> (and (bvsge |contentStart| |rangeStart|) (bvsle |contentEnd| |rangeEnd|)) (and (bvsge |contentStart| |rangeStart|) (bvsle |contentEnd| |rangeEnd|))))))
(check-sat)
(pop)
