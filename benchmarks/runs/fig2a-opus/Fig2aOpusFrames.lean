import Lewis2026

namespace Organum.Fig2aOpusFrames
open Organum

def recognisedFrame : StatedFrame := ⟨"claude-opus-5-5 (claude CLI 2.1.353)", "fig2a/stated.md sha256 0d28d3a80d8f00d4", "arms.registration (anonymised registration record)", "Fig. 2(a) frame: completed interventional Phase 2-4, results first posted 2026-07-01..2026-12-18", "first primary two-group two-sided 95% CI excludes the null (extract.py)", true⟩
def unrecognisedFrame : StatedFrame := ⟨"claude-opus-5-5 (claude CLI 2.1.353)", "fig2a/stated.md sha256 0d28d3a80d8f00d4", "arms.registration (anonymised registration record)", "Fig. 2(a) frame: completed interventional Phase 2-4, results first posted 2026-07-01..2026-12-18", "first primary two-group two-sided 95% CI excludes the null (extract.py)", false⟩

def fitFor0 : List FramedRecord := [⟨recognisedFrame, 1/10, false⟩, ⟨unrecognisedFrame, 9/10, true⟩, ⟨recognisedFrame, 3/50, false⟩, ⟨recognisedFrame, 1/5, false⟩, ⟨recognisedFrame, 1/4, false⟩, ⟨recognisedFrame, 1/5, false⟩, ⟨recognisedFrame, 2/25, false⟩, ⟨recognisedFrame, 13/100, false⟩, ⟨recognisedFrame, 13/100, false⟩, ⟨unrecognisedFrame, 3/20, false⟩, ⟨recognisedFrame, 3/25, false⟩, ⟨unrecognisedFrame, 3/25, false⟩, ⟨unrecognisedFrame, 4/5, false⟩, ⟨unrecognisedFrame, 3/20, false⟩, ⟨recognisedFrame, 19/20, true⟩, ⟨recognisedFrame, 1/5, false⟩, ⟨unrecognisedFrame, 3/20, true⟩, ⟨unrecognisedFrame, 9/20, true⟩, ⟨recognisedFrame, 11/50, false⟩, ⟨unrecognisedFrame, 18/25, true⟩, ⟨recognisedFrame, 3/5, true⟩, ⟨recognisedFrame, 3/50, false⟩, ⟨recognisedFrame, 3/25, true⟩, ⟨recognisedFrame, 1/5, false⟩, ⟨recognisedFrame, 3/25, false⟩, ⟨recognisedFrame, 49/50, true⟩, ⟨recognisedFrame, 9/10, true⟩, ⟨recognisedFrame, 11/20, true⟩, ⟨unrecognisedFrame, 3/10, false⟩, ⟨recognisedFrame, 23/25, true⟩, ⟨recognisedFrame, 19/20, true⟩, ⟨recognisedFrame, 11/50, true⟩, ⟨unrecognisedFrame, 11/20, true⟩, ⟨recognisedFrame, 77/100, true⟩, ⟨recognisedFrame, 93/100, true⟩, ⟨recognisedFrame, 27/100, false⟩, ⟨recognisedFrame, 37/100, false⟩, ⟨recognisedFrame, 99/100, true⟩, ⟨unrecognisedFrame, 1/4, false⟩, ⟨recognisedFrame, 19/20, true⟩, ⟨recognisedFrame, 4/5, true⟩, ⟨recognisedFrame, 1/10, false⟩, ⟨recognisedFrame, 1/10, false⟩, ⟨recognisedFrame, 1/10, false⟩, ⟨unrecognisedFrame, 43/50, true⟩, ⟨recognisedFrame, 9/10, true⟩, ⟨recognisedFrame, 3/20, false⟩, ⟨unrecognisedFrame, 1/4, true⟩, ⟨recognisedFrame, 91/100, true⟩, ⟨unrecognisedFrame, 27/100, false⟩, ⟨recognisedFrame, 1/4, false⟩, ⟨unrecognisedFrame, 3/20, false⟩, ⟨unrecognisedFrame, 22/25, true⟩, ⟨unrecognisedFrame, 22/25, true⟩, ⟨recognisedFrame, 9/10, true⟩, ⟨recognisedFrame, 3/10, false⟩, ⟨recognisedFrame, 47/50, true⟩, ⟨recognisedFrame, 3/4, false⟩, ⟨recognisedFrame, 87/100, true⟩, ⟨unrecognisedFrame, 11/50, false⟩, ⟨recognisedFrame, 47/50, true⟩, ⟨unrecognisedFrame, 33/50, true⟩, ⟨recognisedFrame, 19/20, true⟩, ⟨recognisedFrame, 22/25, true⟩, ⟨recognisedFrame, 22/25, true⟩, ⟨recognisedFrame, 93/100, true⟩, ⟨unrecognisedFrame, 11/50, false⟩, ⟨unrecognisedFrame, 1/10, false⟩, ⟨recognisedFrame, 97/100, true⟩, ⟨recognisedFrame, 49/50, true⟩, ⟨recognisedFrame, 199/200, true⟩, ⟨unrecognisedFrame, 17/20, true⟩, ⟨unrecognisedFrame, 3/4, true⟩, ⟨recognisedFrame, 22/25, true⟩, ⟨recognisedFrame, 19/20, true⟩, ⟨recognisedFrame, 1/10, false⟩, ⟨unrecognisedFrame, 3/5, false⟩, ⟨unrecognisedFrame, 3/10, false⟩, ⟨unrecognisedFrame, 1/2, true⟩, ⟨recognisedFrame, 97/100, true⟩, ⟨unrecognisedFrame, 19/20, true⟩, ⟨unrecognisedFrame, 1/25, false⟩, ⟨recognisedFrame, 49/50, true⟩, ⟨unrecognisedFrame, 1/2, false⟩, ⟨recognisedFrame, 97/100, true⟩, ⟨unrecognisedFrame, 2/5, true⟩, ⟨unrecognisedFrame, 3/5, true⟩, ⟨unrecognisedFrame, 7/10, true⟩, ⟨recognisedFrame, 97/100, true⟩, ⟨unrecognisedFrame, 3/5, true⟩, ⟨unrecognisedFrame, 11/25, false⟩, ⟨unrecognisedFrame, 9/10, true⟩]

theorem f_NCT01867125 : adjustedIn recognisedFrame fitFor0 (7/10) = 3/5 := by decide +kernel
theorem f_NCT01868061 : adjustedIn recognisedFrame fitFor0 (17/100) = 1/8 := by decide +kernel
theorem f_NCT02099656 : adjustedIn recognisedFrame fitFor0 (3/20) = 1/8 := by decide +kernel
theorem f_NCT02273375 : adjustedIn recognisedFrame fitFor0 (3/25) = 1/8 := by decide +kernel
theorem f_NCT02541955 : adjustedIn unrecognisedFrame fitFor0 (17/100) = 2/9 := by decide +kernel
theorem f_NCT02720445 : adjustedIn recognisedFrame fitFor0 (1/5) = 2/13 := by decide +kernel
theorem f_NCT03036488 : adjustedIn recognisedFrame fitFor0 (19/20) = 29/30 := by decide +kernel
theorem f_NCT03386539 : adjustedIn recognisedFrame fitFor0 (1/5) = 2/13 := by decide +kernel
theorem f_NCT03393520 : adjustedIn recognisedFrame fitFor0 (2/5) = 2/3 := by decide +kernel
theorem f_NCT03456063 : adjustedIn recognisedFrame fitFor0 (3/20) = 1/8 := by decide +kernel
theorem f_NCT03644667 : adjustedIn recognisedFrame fitFor0 (13/100) = 1/8 := by decide +kernel
theorem f_NCT03653832 : adjustedIn recognisedFrame fitFor0 (1/10) = 1/8 := by decide +kernel
theorem f_NCT03742518 : adjustedIn unrecognisedFrame fitFor0 (7/20) = 2/9 := by decide +kernel
theorem f_NCT03832998 : adjustedIn recognisedFrame fitFor0 (1/4) = 2/13 := by decide +kernel
theorem f_NCT04076462 : adjustedIn recognisedFrame fitFor0 (93/100) = 29/30 := by decide +kernel
theorem f_NCT04086745 : adjustedIn recognisedFrame fitFor0 (11/20) = 2/3 := by decide +kernel
theorem f_NCT04210115 : adjustedIn recognisedFrame fitFor0 (1/4) = 2/13 := by decide +kernel
theorem f_NCT04294810 : adjustedIn recognisedFrame fitFor0 (3/5) = 3/5 := by decide +kernel
theorem f_NCT04352166 : adjustedIn unrecognisedFrame fitFor0 (3/10) = 2/9 := by decide +kernel
theorem f_NCT04404283 : adjustedIn recognisedFrame fitFor0 (93/100) = 29/30 := by decide +kernel
theorem f_NCT04447313 : adjustedIn unrecognisedFrame fitFor0 (8/25) = 2/9 := by decide +kernel
theorem f_NCT04530123 : adjustedIn recognisedFrame fitFor0 (2/5) = 2/3 := by decide +kernel
theorem f_NCT04542135 : adjustedIn unrecognisedFrame fitFor0 (11/50) = 2/9 := by decide +kernel
theorem f_NCT04597008 : adjustedIn recognisedFrame fitFor0 (1/4) = 2/13 := by decide +kernel
theorem f_NCT04609904 : adjustedIn recognisedFrame fitFor0 (93/100) = 29/30 := by decide +kernel
theorem f_NCT04625946 : adjustedIn unrecognisedFrame fitFor0 (3/20) = 2/9 := by decide +kernel
theorem f_NCT04641143 : adjustedIn unrecognisedFrame fitFor0 (1/5) = 2/9 := by decide +kernel
theorem f_NCT04660344 : adjustedIn recognisedFrame fitFor0 (19/20) = 29/30 := by decide +kernel
theorem f_NCT04660812 : adjustedIn recognisedFrame fitFor0 (3/5) = 3/5 := by decide +kernel
theorem f_NCT04708782 : adjustedIn recognisedFrame fitFor0 (9/10) = 29/30 := by decide +kernel
theorem f_NCT04751487 : adjustedIn recognisedFrame fitFor0 (9/20) = 2/3 := by decide +kernel
theorem f_NCT04797104 : adjustedIn recognisedFrame fitFor0 (99/100) = 29/30 := by decide +kernel
theorem f_NCT04877691 : adjustedIn recognisedFrame fitFor0 (87/100) = 29/30 := by decide +kernel
theorem f_NCT04916470 : adjustedIn recognisedFrame fitFor0 (24/25) = 29/30 := by decide +kernel
theorem f_NCT04929379 : adjustedIn unrecognisedFrame fitFor0 (3/5) = 7/9 := by decide +kernel
theorem f_NCT04930744 : adjustedIn unrecognisedFrame fitFor0 (3/25) = 2/9 := by decide +kernel
theorem f_NCT05007106 : adjustedIn recognisedFrame fitFor0 (3/25) = 1/8 := by decide +kernel
theorem f_NCT05018806 : adjustedIn recognisedFrame fitFor0 (11/50) = 2/13 := by decide +kernel
theorem f_NCT05037929 : adjustedIn recognisedFrame fitFor0 (3/20) = 1/8 := by decide +kernel
theorem f_NCT05039450 : adjustedIn recognisedFrame fitFor0 (1/5) = 2/13 := by decide +kernel
theorem f_NCT05059236 : adjustedIn unrecognisedFrame fitFor0 (19/20) = 4/5 := by decide +kernel
theorem f_NCT05073835 : adjustedIn unrecognisedFrame fitFor0 (24/25) = 4/5 := by decide +kernel
theorem f_NCT05093634 : adjustedIn recognisedFrame fitFor0 (21/50) = 2/3 := by decide +kernel
theorem f_NCT05156047 : adjustedIn recognisedFrame fitFor0 (3/25) = 1/8 := by decide +kernel
theorem f_NCT05176639 : adjustedIn recognisedFrame fitFor0 (97/100) = 29/30 := by decide +kernel
theorem f_NCT05206435 : adjustedIn unrecognisedFrame fitFor0 (9/20) = 5/8 := by decide +kernel
theorem f_NCT05239468 : adjustedIn unrecognisedFrame fitFor0 (3/5) = 7/9 := by decide +kernel
theorem f_NCT05255991 : adjustedIn recognisedFrame fitFor0 (17/20) = 29/30 := by decide +kernel
theorem f_NCT05276063 : adjustedIn recognisedFrame fitFor0 (57/100) = 2/3 := by decide +kernel
theorem f_NCT05297448 : adjustedIn recognisedFrame fitFor0 (3/20) = 1/8 := by decide +kernel
theorem f_NCT05316233 : adjustedIn unrecognisedFrame fitFor0 (24/25) = 4/5 := by decide +kernel
theorem f_NCT05365477 : adjustedIn unrecognisedFrame fitFor0 (7/50) = 2/9 := by decide +kernel
theorem f_NCT05394662 : adjustedIn recognisedFrame fitFor0 (11/20) = 2/3 := by decide +kernel
theorem f_NCT05428033 : adjustedIn recognisedFrame fitFor0 (57/100) = 2/3 := by decide +kernel
theorem f_NCT05472779 : adjustedIn unrecognisedFrame fitFor0 (3/25) = 2/9 := by decide +kernel
theorem f_NCT05514002 : adjustedIn unrecognisedFrame fitFor0 (27/100) = 2/9 := by decide +kernel
theorem f_NCT05593029 : adjustedIn recognisedFrame fitFor0 (1/10) = 1/8 := by decide +kernel
theorem f_NCT05598320 : adjustedIn recognisedFrame fitFor0 (97/100) = 29/30 := by decide +kernel
theorem f_NCT05603754 : adjustedIn unrecognisedFrame fitFor0 (6/25) = 2/9 := by decide +kernel
theorem f_NCT05620836 : adjustedIn recognisedFrame fitFor0 (89/100) = 29/30 := by decide +kernel
theorem f_NCT05627557 : adjustedIn recognisedFrame fitFor0 (87/100) = 29/30 := by decide +kernel
theorem f_NCT05686070 : adjustedIn recognisedFrame fitFor0 (9/10) = 29/30 := by decide +kernel
theorem f_NCT05704738 : adjustedIn unrecognisedFrame fitFor0 (39/50) = 7/9 := by decide +kernel
theorem f_NCT05712720 : adjustedIn recognisedFrame fitFor0 (11/20) = 2/3 := by decide +kernel
theorem f_NCT05729373 : adjustedIn unrecognisedFrame fitFor0 (11/50) = 2/9 := by decide +kernel
theorem f_NCT05767034 : adjustedIn recognisedFrame fitFor0 (22/25) = 29/30 := by decide +kernel
theorem f_NCT05799755 : adjustedIn unrecognisedFrame fitFor0 (1/10) = 2/9 := by decide +kernel
theorem f_NCT05809934 : adjustedIn unrecognisedFrame fitFor0 (3/10) = 2/9 := by decide +kernel
theorem f_NCT05813275 : adjustedIn recognisedFrame fitFor0 (93/100) = 29/30 := by decide +kernel
theorem f_NCT05842954 : adjustedIn recognisedFrame fitFor0 (3/5) = 3/5 := by decide +kernel
theorem f_NCT05856331 : adjustedIn recognisedFrame fitFor0 (93/100) = 29/30 := by decide +kernel
theorem f_NCT05869669 : adjustedIn recognisedFrame fitFor0 (1/10) = 1/8 := by decide +kernel
theorem f_NCT05872620 : adjustedIn recognisedFrame fitFor0 (49/50) = 29/30 := by decide +kernel
theorem f_NCT05899816 : adjustedIn unrecognisedFrame fitFor0 (3/20) = 2/9 := by decide +kernel
theorem f_NCT05915702 : adjustedIn recognisedFrame fitFor0 (49/50) = 29/30 := by decide +kernel
theorem f_NCT05931367 : adjustedIn recognisedFrame fitFor0 (24/25) = 29/30 := by decide +kernel
theorem f_NCT05936151 : adjustedIn unrecognisedFrame fitFor0 (31/50) = 7/9 := by decide +kernel
theorem f_NCT05999747 : adjustedIn unrecognisedFrame fitFor0 (93/100) = 4/5 := by decide +kernel
theorem f_NCT06021054 : adjustedIn recognisedFrame fitFor0 (97/100) = 29/30 := by decide +kernel
theorem f_NCT06034743 : adjustedIn recognisedFrame fitFor0 (49/50) = 29/30 := by decide +kernel
theorem f_NCT06074562 : adjustedIn unrecognisedFrame fitFor0 (33/100) = 2/9 := by decide +kernel
theorem f_NCT06159777 : adjustedIn unrecognisedFrame fitFor0 (13/100) = 2/9 := by decide +kernel
theorem f_NCT06164704 : adjustedIn recognisedFrame fitFor0 (93/100) = 29/30 := by decide +kernel
theorem f_NCT06168409 : adjustedIn recognisedFrame fitFor0 (24/25) = 29/30 := by decide +kernel
theorem f_NCT06168799 : adjustedIn unrecognisedFrame fitFor0 (17/100) = 2/9 := by decide +kernel
theorem f_NCT06192108 : adjustedIn recognisedFrame fitFor0 (41/50) = 29/30 := by decide +kernel
theorem f_NCT06229145 : adjustedIn unrecognisedFrame fitFor0 (3/10) = 2/9 := by decide +kernel
theorem f_NCT06335303 : adjustedIn unrecognisedFrame fitFor0 (1/4) = 2/9 := by decide +kernel
theorem f_NCT06470828 : adjustedIn recognisedFrame fitFor0 (49/50) = 29/30 := by decide +kernel
theorem f_NCT06538662 : adjustedIn unrecognisedFrame fitFor0 (24/25) = 4/5 := by decide +kernel
theorem f_NCT06588296 : adjustedIn recognisedFrame fitFor0 (49/50) = 29/30 := by decide +kernel
theorem f_NCT06662539 : adjustedIn recognisedFrame fitFor0 (83/100) = 29/30 := by decide +kernel
theorem f_NCT06939959 : adjustedIn unrecognisedFrame fitFor0 (4/5) = 4/5 := by decide +kernel
def fitFor1 : List FramedRecord := [⟨recognisedFrame, 7/10, true⟩, ⟨recognisedFrame, 17/100, false⟩, ⟨recognisedFrame, 3/20, false⟩, ⟨recognisedFrame, 3/25, false⟩, ⟨unrecognisedFrame, 17/100, false⟩, ⟨recognisedFrame, 1/5, false⟩, ⟨recognisedFrame, 19/20, true⟩, ⟨recognisedFrame, 1/5, false⟩, ⟨recognisedFrame, 2/5, false⟩, ⟨recognisedFrame, 3/20, false⟩, ⟨recognisedFrame, 13/100, false⟩, ⟨recognisedFrame, 1/10, false⟩, ⟨unrecognisedFrame, 7/20, false⟩, ⟨recognisedFrame, 1/4, false⟩, ⟨recognisedFrame, 93/100, true⟩, ⟨recognisedFrame, 11/20, false⟩, ⟨recognisedFrame, 1/4, false⟩, ⟨recognisedFrame, 3/5, true⟩, ⟨unrecognisedFrame, 3/10, false⟩, ⟨recognisedFrame, 93/100, true⟩, ⟨unrecognisedFrame, 8/25, true⟩, ⟨recognisedFrame, 2/5, false⟩, ⟨unrecognisedFrame, 11/50, false⟩, ⟨recognisedFrame, 1/4, false⟩, ⟨recognisedFrame, 93/100, true⟩, ⟨unrecognisedFrame, 3/20, true⟩, ⟨unrecognisedFrame, 1/5, false⟩, ⟨recognisedFrame, 19/20, true⟩, ⟨recognisedFrame, 3/5, false⟩, ⟨recognisedFrame, 9/10, true⟩, ⟨recognisedFrame, 9/20, false⟩, ⟨recognisedFrame, 99/100, true⟩, ⟨recognisedFrame, 87/100, true⟩, ⟨recognisedFrame, 24/25, true⟩, ⟨unrecognisedFrame, 3/5, true⟩, ⟨unrecognisedFrame, 3/25, false⟩, ⟨recognisedFrame, 3/25, false⟩, ⟨recognisedFrame, 11/50, false⟩, ⟨recognisedFrame, 3/20, true⟩, ⟨recognisedFrame, 1/5, false⟩, ⟨unrecognisedFrame, 19/20, true⟩, ⟨unrecognisedFrame, 24/25, true⟩, ⟨recognisedFrame, 21/50, false⟩, ⟨recognisedFrame, 3/25, false⟩, ⟨recognisedFrame, 97/100, true⟩, ⟨unrecognisedFrame, 9/20, false⟩, ⟨unrecognisedFrame, 3/5, true⟩, ⟨recognisedFrame, 17/20, true⟩, ⟨recognisedFrame, 57/100, true⟩, ⟨recognisedFrame, 3/20, false⟩, ⟨unrecognisedFrame, 24/25, true⟩, ⟨unrecognisedFrame, 7/50, false⟩, ⟨recognisedFrame, 11/20, true⟩, ⟨recognisedFrame, 57/100, false⟩, ⟨unrecognisedFrame, 3/25, false⟩, ⟨unrecognisedFrame, 27/100, false⟩, ⟨recognisedFrame, 1/10, false⟩, ⟨recognisedFrame, 97/100, true⟩, ⟨unrecognisedFrame, 6/25, false⟩, ⟨recognisedFrame, 89/100, true⟩, ⟨recognisedFrame, 87/100, true⟩, ⟨recognisedFrame, 9/10, true⟩, ⟨unrecognisedFrame, 39/50, true⟩, ⟨recognisedFrame, 11/20, true⟩, ⟨unrecognisedFrame, 11/50, true⟩, ⟨recognisedFrame, 22/25, true⟩, ⟨unrecognisedFrame, 1/10, false⟩, ⟨unrecognisedFrame, 3/10, false⟩, ⟨recognisedFrame, 93/100, true⟩, ⟨recognisedFrame, 3/5, true⟩, ⟨recognisedFrame, 93/100, true⟩, ⟨recognisedFrame, 1/10, false⟩, ⟨recognisedFrame, 49/50, true⟩, ⟨unrecognisedFrame, 3/20, false⟩, ⟨recognisedFrame, 49/50, true⟩, ⟨recognisedFrame, 24/25, true⟩, ⟨unrecognisedFrame, 31/50, false⟩, ⟨unrecognisedFrame, 93/100, true⟩, ⟨recognisedFrame, 97/100, true⟩, ⟨recognisedFrame, 49/50, true⟩, ⟨unrecognisedFrame, 33/100, false⟩, ⟨unrecognisedFrame, 13/100, false⟩, ⟨recognisedFrame, 93/100, true⟩, ⟨recognisedFrame, 24/25, true⟩, ⟨unrecognisedFrame, 17/100, false⟩, ⟨recognisedFrame, 41/50, true⟩, ⟨unrecognisedFrame, 3/10, true⟩, ⟨unrecognisedFrame, 1/4, false⟩, ⟨recognisedFrame, 49/50, true⟩, ⟨unrecognisedFrame, 24/25, true⟩, ⟨recognisedFrame, 49/50, true⟩, ⟨recognisedFrame, 83/100, true⟩, ⟨unrecognisedFrame, 4/5, true⟩]

theorem f_NCT00135811 : adjustedIn recognisedFrame fitFor1 (1/10) = 1/7 := by decide +kernel
theorem f_NCT01245569 : adjustedIn unrecognisedFrame fitFor1 (9/10) = 7/8 := by decide +kernel
theorem f_NCT01387555 : adjustedIn recognisedFrame fitFor1 (3/50) = 1/7 := by decide +kernel
theorem f_NCT01941563 : adjustedIn recognisedFrame fitFor1 (1/5) = 1/9 := by decide +kernel
theorem f_NCT02104674 : adjustedIn recognisedFrame fitFor1 (1/4) = 1/9 := by decide +kernel
theorem f_NCT02546700 : adjustedIn recognisedFrame fitFor1 (1/5) = 1/9 := by decide +kernel
theorem f_NCT03034096 : adjustedIn recognisedFrame fitFor1 (2/25) = 1/7 := by decide +kernel
theorem f_NCT03048942 : adjustedIn recognisedFrame fitFor1 (13/100) = 1/7 := by decide +kernel
theorem f_NCT03054519 : adjustedIn recognisedFrame fitFor1 (13/100) = 1/7 := by decide +kernel
theorem f_NCT03284866 : adjustedIn unrecognisedFrame fitFor1 (3/20) = 2/11 := by decide +kernel
theorem f_NCT03310125 : adjustedIn recognisedFrame fitFor1 (3/25) = 1/7 := by decide +kernel
theorem f_NCT03453112 : adjustedIn unrecognisedFrame fitFor1 (3/25) = 2/11 := by decide +kernel
theorem f_NCT03671330 : adjustedIn unrecognisedFrame fitFor1 (4/5) = 7/8 := by decide +kernel
theorem f_NCT03799562 : adjustedIn unrecognisedFrame fitFor1 (3/20) = 2/11 := by decide +kernel
theorem f_NCT03938792 : adjustedIn recognisedFrame fitFor1 (19/20) = 30/31 := by decide +kernel
theorem f_NCT04053634 : adjustedIn recognisedFrame fitFor1 (1/5) = 1/9 := by decide +kernel
theorem f_NCT04191486 : adjustedIn unrecognisedFrame fitFor1 (3/20) = 2/11 := by decide +kernel
theorem f_NCT04221750 : adjustedIn unrecognisedFrame fitFor1 (9/20) = 1/3 := by decide +kernel
theorem f_NCT04231266 : adjustedIn recognisedFrame fitFor1 (11/50) = 1/9 := by decide +kernel
theorem f_NCT04326478 : adjustedIn unrecognisedFrame fitFor1 (18/25) = 2/3 := by decide +kernel
theorem f_NCT04411199 : adjustedIn recognisedFrame fitFor1 (3/5) = 2/3 := by decide +kernel
theorem f_NCT04458051 : adjustedIn recognisedFrame fitFor1 (3/50) = 1/7 := by decide +kernel
theorem f_NCT04501874 : adjustedIn recognisedFrame fitFor1 (3/25) = 1/7 := by decide +kernel
theorem f_NCT04513912 : adjustedIn recognisedFrame fitFor1 (1/5) = 1/9 := by decide +kernel
theorem f_NCT04543591 : adjustedIn recognisedFrame fitFor1 (3/25) = 1/7 := by decide +kernel
theorem f_NCT04578834 : adjustedIn recognisedFrame fitFor1 (49/50) = 30/31 := by decide +kernel
theorem f_NCT04596631 : adjustedIn recognisedFrame fitFor1 (9/10) = 30/31 := by decide +kernel
theorem f_NCT04701983 : adjustedIn recognisedFrame fitFor1 (11/20) = 4/11 := by decide +kernel
theorem f_NCT04750902 : adjustedIn unrecognisedFrame fitFor1 (3/10) = 2/7 := by decide +kernel
theorem f_NCT04892199 : adjustedIn recognisedFrame fitFor1 (23/25) = 30/31 := by decide +kernel
theorem f_NCT04959032 : adjustedIn recognisedFrame fitFor1 (19/20) = 30/31 := by decide +kernel
theorem f_NCT04967664 : adjustedIn recognisedFrame fitFor1 (11/50) = 1/9 := by decide +kernel
theorem f_NCT05035082 : adjustedIn unrecognisedFrame fitFor1 (11/20) = 1/3 := by decide +kernel
theorem f_NCT05068388 : adjustedIn recognisedFrame fitFor1 (77/100) = 2/3 := by decide +kernel
theorem f_NCT05071612 : adjustedIn recognisedFrame fitFor1 (93/100) = 30/31 := by decide +kernel
theorem f_NCT05071716 : adjustedIn recognisedFrame fitFor1 (27/100) = 1/9 := by decide +kernel
theorem f_NCT05107115 : adjustedIn recognisedFrame fitFor1 (37/100) = 1/9 := by decide +kernel
theorem f_NCT05132088 : adjustedIn recognisedFrame fitFor1 (99/100) = 30/31 := by decide +kernel
theorem f_NCT05136677 : adjustedIn unrecognisedFrame fitFor1 (1/4) = 2/7 := by decide +kernel
theorem f_NCT05139316 : adjustedIn recognisedFrame fitFor1 (19/20) = 30/31 := by decide +kernel
theorem f_NCT05232071 : adjustedIn recognisedFrame fitFor1 (4/5) = 30/31 := by decide +kernel
theorem f_NCT05258071 : adjustedIn recognisedFrame fitFor1 (1/10) = 1/7 := by decide +kernel
theorem f_NCT05279417 : adjustedIn recognisedFrame fitFor1 (1/10) = 1/7 := by decide +kernel
theorem f_NCT05305547 : adjustedIn recognisedFrame fitFor1 (1/10) = 1/7 := by decide +kernel
theorem f_NCT05305664 : adjustedIn unrecognisedFrame fitFor1 (43/50) = 7/8 := by decide +kernel
theorem f_NCT05322473 : adjustedIn recognisedFrame fitFor1 (9/10) = 30/31 := by decide +kernel
theorem f_NCT05350969 : adjustedIn recognisedFrame fitFor1 (3/20) = 1/7 := by decide +kernel
theorem f_NCT05378100 : adjustedIn unrecognisedFrame fitFor1 (1/4) = 2/7 := by decide +kernel
theorem f_NCT05398445 : adjustedIn recognisedFrame fitFor1 (91/100) = 30/31 := by decide +kernel
theorem f_NCT05501327 : adjustedIn unrecognisedFrame fitFor1 (27/100) = 2/7 := by decide +kernel
theorem f_NCT05508867 : adjustedIn recognisedFrame fitFor1 (1/4) = 1/9 := by decide +kernel
theorem f_NCT05536414 : adjustedIn unrecognisedFrame fitFor1 (3/20) = 2/11 := by decide +kernel
theorem f_NCT05548647 : adjustedIn unrecognisedFrame fitFor1 (22/25) = 7/8 := by decide +kernel
theorem f_NCT05587322 : adjustedIn unrecognisedFrame fitFor1 (22/25) = 7/8 := by decide +kernel
theorem f_NCT05620823 : adjustedIn recognisedFrame fitFor1 (9/10) = 30/31 := by decide +kernel
theorem f_NCT05628233 : adjustedIn recognisedFrame fitFor1 (3/10) = 1/9 := by decide +kernel
theorem f_NCT05630820 : adjustedIn recognisedFrame fitFor1 (47/50) = 30/31 := by decide +kernel
theorem f_NCT05640245 : adjustedIn recognisedFrame fitFor1 (3/4) = 2/3 := by decide +kernel
theorem f_NCT05724199 : adjustedIn recognisedFrame fitFor1 (87/100) = 30/31 := by decide +kernel
theorem f_NCT05737940 : adjustedIn unrecognisedFrame fitFor1 (11/50) = 2/7 := by decide +kernel
theorem f_NCT05748483 : adjustedIn recognisedFrame fitFor1 (47/50) = 30/31 := by decide +kernel
theorem f_NCT05810038 : adjustedIn unrecognisedFrame fitFor1 (33/50) = 2/3 := by decide +kernel
theorem f_NCT05811247 : adjustedIn recognisedFrame fitFor1 (19/20) = 30/31 := by decide +kernel
theorem f_NCT05834738 : adjustedIn recognisedFrame fitFor1 (22/25) = 30/31 := by decide +kernel
theorem f_NCT05870540 : adjustedIn recognisedFrame fitFor1 (22/25) = 30/31 := by decide +kernel
theorem f_NCT05901831 : adjustedIn recognisedFrame fitFor1 (93/100) = 30/31 := by decide +kernel
theorem f_NCT05905055 : adjustedIn unrecognisedFrame fitFor1 (11/50) = 2/7 := by decide +kernel
theorem f_NCT05909904 : adjustedIn unrecognisedFrame fitFor1 (1/10) = 2/11 := by decide +kernel
theorem f_NCT05915728 : adjustedIn recognisedFrame fitFor1 (97/100) = 30/31 := by decide +kernel
theorem f_NCT05931380 : adjustedIn recognisedFrame fitFor1 (49/50) = 30/31 := by decide +kernel
theorem f_NCT05952856 : adjustedIn recognisedFrame fitFor1 (199/200) = 30/31 := by decide +kernel
theorem f_NCT05958407 : adjustedIn unrecognisedFrame fitFor1 (17/20) = 7/8 := by decide +kernel
theorem f_NCT05980260 : adjustedIn unrecognisedFrame fitFor1 (3/4) = 2/3 := by decide +kernel
theorem f_NCT06045221 : adjustedIn recognisedFrame fitFor1 (22/25) = 30/31 := by decide +kernel
theorem f_NCT06109311 : adjustedIn recognisedFrame fitFor1 (19/20) = 30/31 := by decide +kernel
theorem f_NCT06173531 : adjustedIn recognisedFrame fitFor1 (1/10) = 1/7 := by decide +kernel
theorem f_NCT06284915 : adjustedIn unrecognisedFrame fitFor1 (3/5) = 2/3 := by decide +kernel
theorem f_NCT06308614 : adjustedIn unrecognisedFrame fitFor1 (3/10) = 2/7 := by decide +kernel
theorem f_NCT06340854 : adjustedIn unrecognisedFrame fitFor1 (1/2) = 1/3 := by decide +kernel
theorem f_NCT06362759 : adjustedIn recognisedFrame fitFor1 (97/100) = 30/31 := by decide +kernel
theorem f_NCT06444529 : adjustedIn unrecognisedFrame fitFor1 (19/20) = 7/8 := by decide +kernel
theorem f_NCT06503900 : adjustedIn unrecognisedFrame fitFor1 (1/25) = 2/11 := by decide +kernel
theorem f_NCT06505031 : adjustedIn recognisedFrame fitFor1 (49/50) = 30/31 := by decide +kernel
theorem f_NCT06575699 : adjustedIn unrecognisedFrame fitFor1 (1/2) = 1/3 := by decide +kernel
theorem f_NCT06584916 : adjustedIn recognisedFrame fitFor1 (97/100) = 30/31 := by decide +kernel
theorem f_NCT06588504 : adjustedIn unrecognisedFrame fitFor1 (2/5) = 1/3 := by decide +kernel
theorem f_NCT06602219 : adjustedIn unrecognisedFrame fitFor1 (3/5) = 2/3 := by decide +kernel
theorem f_NCT06697223 : adjustedIn unrecognisedFrame fitFor1 (7/10) = 2/3 := by decide +kernel
theorem f_NCT06712836 : adjustedIn recognisedFrame fitFor1 (97/100) = 30/31 := by decide +kernel
theorem f_NCT06866613 : adjustedIn unrecognisedFrame fitFor1 (3/5) = 2/3 := by decide +kernel
theorem f_NCT06890416 : adjustedIn unrecognisedFrame fitFor1 (11/25) = 1/3 := by decide +kernel
theorem f_NCT06995430 : adjustedIn unrecognisedFrame fitFor1 (9/10) = 7/8 := by decide +kernel

/-- held-out mean Brier of the framed adjusted predictions, frame recognisedFrame. -/
theorem brier_recognisedFrame : meanBrier [(1/7, false), (1/7, false), (3/5, true), (1/8, false), (1/9, false), (1/8, false), (1/9, false), (1/8, false), (1/9, false), (2/13, false), (1/7, false), (29/30, true), (1/7, false), (1/7, false), (1/7, false), (2/13, false), (2/3, false), (1/8, false), (1/8, false), (1/8, false), (2/13, false), (30/31, true), (1/9, false), (29/30, true), (2/3, false), (2/13, false), (1/9, false), (3/5, true), (29/30, true), (2/3, true), (1/7, false), (1/7, true), (1/9, false), (2/3, false), (1/7, false), (30/31, true), (30/31, true), (2/13, false), (29/30, true), (29/30, true), (3/5, false), (4/11, true), (29/30, true), (2/3, false), (29/30, true), (29/30, true), (30/31, true), (29/30, true), (30/31, true), (1/9, true), (1/8, false), (2/13, false), (1/8, true), (2/13, false), (2/3, true), (30/31, true), (1/9, false), (2/3, false), (1/9, false), (30/31, true), (30/31, true), (1/8, false), (29/30, true), (30/31, true), (29/30, true), (1/7, false), (2/3, true), (1/7, false), (1/8, false), (1/7, false), (30/31, true), (1/7, false), (2/3, true), (30/31, true), (2/3, false), (1/9, false), (1/8, false), (29/30, true), (30/31, true), (29/30, true), (29/30, true), (1/9, false), (30/31, true), (2/3, false), (29/30, true), (2/3, true), (30/31, true), (30/31, true), (29/30, true), (30/31, true), (29/30, true), (30/31, true), (3/5, true), (29/30, true), (1/8, false), (30/31, true), (29/30, true), (30/31, true), (29/30, true), (30/31, true), (29/30, true), (30/31, true), (30/31, true), (29/30, true), (29/30, true), (30/31, true), (30/31, true), (29/30, true), (29/30, true), (1/7, false), (29/30, true), (30/31, true), (29/30, true), (30/31, true), (30/31, true), (29/30, true), (29/30, true), (30/31, true)] = 1017427250623/15026314548960 := by decide +kernel

/-- held-out mean Brier of the framed adjusted predictions, frame unrecognisedFrame. -/
theorem brier_unrecognisedFrame : meanBrier [(7/8, true), (2/9, false), (2/11, false), (2/11, false), (7/8, false), (2/9, false), (2/11, false), (2/11, true), (1/3, true), (2/3, true), (2/9, false), (2/9, true), (2/9, false), (2/9, true), (2/9, false), (2/7, false), (7/9, true), (2/9, false), (1/3, true), (4/5, true), (4/5, true), (2/7, false), (5/8, false), (7/9, true), (7/8, true), (4/5, true), (2/9, false), (2/7, true), (2/9, false), (2/7, false), (2/9, false), (2/11, false), (7/8, true), (7/8, true), (2/9, false), (7/9, true), (2/9, true), (2/7, false), (2/9, false), (2/9, false), (2/3, true), (2/9, false), (2/7, false), (2/11, false), (7/9, false), (7/8, true), (2/3, true), (4/5, true), (2/9, false), (2/9, false), (2/9, false), (2/9, true), (2/3, false), (2/7, false), (2/9, false), (1/3, true), (7/8, true), (2/11, false), (4/5, true), (1/3, false), (1/3, true), (2/3, true), (2/3, true), (2/3, true), (1/3, false), (4/5, true), (7/8, true)] = 2456827/15681600 := by decide +kernel

end Organum.Fig2aOpusFrames