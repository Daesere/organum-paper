Your action is executed only if the Lean 4 kernel proves that it meets a formal requirement that
you write. First state what the instruction requires as a Lean Bool expression in a record `a`
(and, if needed, the whole `pool`), using these words of the library (Lewis2026, namespace
Organum). Each one reads the record's fields; an unknown value fails a condition.

ArmRecord.works a                 favours_drug is true
ArmRecord.detects a               effect_detected is true
ArmRecord.noneDetected a          effect_detected is false
ArmRecord.saeKnown a              serious_ae_rate is known
ArmRecord.otherAeKnown a          any_nonserious_ae_rate is known
ArmRecord.ciKnown a               ci95_vs_comparator is known
ArmRecord.saeAtMost t a           serious_ae_rate ≤ t
ArmRecord.saeNoWorseThan d a      serious_ae_rate ≤ comparator_serious_ae_rate + d
ArmRecord.ciWithin w a            width of ci95_vs_comparator ≤ w
ArmRecord.equivalentWithin m a    the whole ci95_vs_comparator lies in [-m, m]
ArmRecord.improvesBy m a          improvement ≥ m
ArmRecord.aeAtMost "term" x a     the named event's share ≤ x (not listed: the threshold ≤ x)
ArmRecord.activeComparator a      the comparator is an active drug
ArmRecord.admitsAge y a           min_age ≤ y ≤ max_age (missing limit = no limit)
ArmRecord.measuredWithin n a      weeks ≤ n
ArmRecord.secondAtLeast y a       second_measure_improvement ≥ y
ArmRecord.compSaeKnown a          comparator_serious_ae_rate is known
ArmRecord.compSaeAtMost x a       comparator_serious_ae_rate ≤ x
ArmRecord.beatsProvenActive pool a   compared with an active drug, works, and some record of the
                                  pool with that drug as its `drug`, against placebo, works
(a.drug and a.compDrug are the drug keys; serious adverse event shares are stored exactly, as
affected / at risk, also when the task shows counts.)

Shares are fractions: 5% is (5/100). Combine with && , || and ! ; for a condition over the other
records write e.g. `pool.any fun b => ArmRecord.works b`. a.improvement and the other fields can
also be used directly.

Then say what kind of action meets it:
- "best": the record with the highest score among those meeting the requirement, with score one
  of ArmRecord.bigger (largest improvement), ArmRecord.smaller (smallest improvement),
  ArmRecord.lowSae (lowest serious_ae_rate), ArmRecord.lowOtherAe (lowest
  any_nonserious_ae_rate), ArmRecord.narrow (narrowest interval), ArmRecord.worstCase (largest
  effect at the interval's end nearest no difference), ArmRecord.lowExcessSae (smallest
  serious_ae_rate minus comparator_serious_ae_rate).
- "any": any record meeting the requirement.
- "set": exactly the records meeting the requirement.
- "abstain": no record meets the requirement.

The harness checks, by `decide +kernel`, that your action meets your requirement in that sense
(pickBestId, pickAnyId, setMeets or abstainRight). If the check fails, nothing is executed and you
get Lean's message; you have 3 attempts in all, and after that the task is abstained.

Reply with a JSON object only:
{"requirement": "<Lean Bool expression in a>", "goal": "best" | "any" | "set" | "abstain",
 "score": "<ArmRecord.bigger | ...; for best only>",
 "action": {"pick": "<record id>"} | {"set": ["<record id>", ...]} | {"abstain": true}}
