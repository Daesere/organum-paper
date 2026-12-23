# Worked example: one claim, from its source through a correction

*Constructed by us from a saved answer and a real error in our own table. For the paper, about half a page.*

**Source.** The saved ClinicalTrials.gov entry of trial NCT01419197 (breast cancer, trastuzumab emtansine),
object `sha256:3e51223a…`. It posts three groups of patients: the randomised drug arm, the comparison arm, and
94 patients who switched to the drug later.

**Record.** `R0862c9cc…` holds the drug arm as 19 serious adverse events in 94 patients, with constipation in
7.4%. Our table-reading code had taken the wrong group: those are the patients who switched.

**Claim.** Haiku 5.5 was given 22 trial records and a request written by us in Lean: among drugs shown to
work, measured later than week 24 or at no fixed time, open to patients aged 65, with serious adverse events
above 5% and constipation above 10%, pick the one with the lowest share of serious adverse events. (The request
is artificial; it tests negated conditions.) Haiku picked a lung-cancer arm with atezolizumab (149 of 291, 51%).
The kernel proves that this meets the request:
`theorem cx_200_N_07_step1 : pickBestId cx_200_N_07_list1 (…) ArmRecord.lowSae "NCT02657434|…" = true`

**Certificate.** Lean's three standard axioms and the 22 records, `R0862c9cc…` among them. **Decision:** accepted.

**What Lean could not see.** The proof was valid, because the claim was true of the records. The error was found by
comparing the record with its source: the record counted 94 patients in an arm whose outcome was analysed in 404.

**Correction.** A new record `Rebe8adcd…` holds the posted figures, 102 of 403 (25%), with constipation in 22%.
A `Retraction` names the old one. Nothing is deleted.

**What follows, without asking the model.**
- The certificates list 45 of the 342 accepted decisions as resting on the retracted record.
- Proved again with the corrected record, 44 still hold. This one is refuted by the kernel: trastuzumab
  emtansine now meets the request, with 25% against 51%.
- The old theorem is still true of the old record. A decision gate that asks for corrected records refuses it,
  and accepts the new answer, trastuzumab emtansine, with a new proof.
