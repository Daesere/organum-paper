# STOPPED at the first task with an unknown value, not scored (2026-12-23)
This repeat was locked at 55050c4 and run by Thomas. All three arms stopped at cx-100-U-05 with a
harness crash (TypeError: 'NoneType' object is not subscriptable). The frozen scale_run.py could not
write an unknown serious-AE count, and the two NCT00106535 tocilizumab records became unknown under the
corrected records. Its partial replies (about 8 tasks per arm) are kept here as they came, **unscored and
not read for correctness**. The lock commit is kept. The repeat restarts from zero, with the same tasks,
in ../fig2b-cx-v3 under a new lock that logs the change.
