"""MAT-READ-8d: the predicate-form rule, shared by the restatement (step 1) and the second reader (step 2)."""
RULE = """
Predicate form for every claim (and every limit of a claim) you state as a theorem. Do not state a claim as a closed theorem about named records. Write
  def claimX (b : T) : Prop := ...
  theorem claimX_holds : claimX <this paper's block>
where `T` is the type of the block of records the claim is about (a tuple, a structure you define, or a List of records) and `<this paper's block>` is that block written out, naming this paper's records. The proposition in `claimX` may use only `b`, numbers, and the library's words; it must not name any record of this paper. Name each claim `claim<Something>`. Put the claim's meaning in its docstring. Leave the observations and everything else as they are.
"""
