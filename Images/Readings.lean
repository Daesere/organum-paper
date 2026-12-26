import Images.Images

/-!
# Images.Readings

What the models answered when they were shown the drawn images, once per image.
Written by benchmarks/images/images.py; do not edit.
-/

namespace Organum.Images
open Organum Organum.Lewis2026

/-- how the answers of claude-haiku-5-5 came in. -/
def haikuIntake : Intake :=
  { source := "sha256:ebd88534cdce8ace02ea75c553ee58aee760d1b5a44ef5e3cb884e049a1183a3", entered := "2026-12-25",
    route := "output: claude-haiku-5-5 (claude CLI), benchmarks/images/images.py; Lean did not run the model", submitter := "Daesere" }

/-- claude-haiku-5-5 on test image 78. -/
def haiku78 : Record Reading := { value := ⟨image78, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 103. -/
def haiku103 : Record Reading := { value := ⟨image103, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 110. -/
def haiku110 : Record Reading := { value := ⟨image110, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 189. -/
def haiku189 : Record Reading := { value := ⟨image189, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 191. -/
def haiku191 : Record Reading := { value := ⟨image191, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 194. -/
def haiku194 : Record Reading := { value := ⟨image194, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 211. -/
def haiku211 : Record Reading := { value := ⟨image211, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 213. -/
def haiku213 : Record Reading := { value := ⟨image213, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 215. -/
def haiku215 : Record Reading := { value := ⟨image215, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 274. -/
def haiku274 : Record Reading := { value := ⟨image274, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 307. -/
def haiku307 : Record Reading := { value := ⟨image307, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 334. -/
def haiku334 : Record Reading := { value := ⟨image334, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 420. -/
def haiku420 : Record Reading := { value := ⟨image420, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 516. -/
def haiku516 : Record Reading := { value := ⟨image516, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 528. -/
def haiku528 : Record Reading := { value := ⟨image528, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 537. -/
def haiku537 : Record Reading := { value := ⟨image537, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 560. -/
def haiku560 : Record Reading := { value := ⟨image560, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 623. -/
def haiku623 : Record Reading := { value := ⟨image623, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 685. -/
def haiku685 : Record Reading := { value := ⟨image685, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 696. -/
def haiku696 : Record Reading := { value := ⟨image696, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 704. -/
def haiku704 : Record Reading := { value := ⟨image704, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 773. -/
def haiku773 : Record Reading := { value := ⟨image773, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 785. -/
def haiku785 : Record Reading := { value := ⟨image785, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 827. -/
def haiku827 : Record Reading := { value := ⟨image827, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 852. -/
def haiku852 : Record Reading := { value := ⟨image852, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 857. -/
def haiku857 : Record Reading := { value := ⟨image857, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 907. -/
def haiku907 : Record Reading := { value := ⟨image907, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 919. -/
def haiku919 : Record Reading := { value := ⟨image919, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 924. -/
def haiku924 : Record Reading := { value := ⟨image924, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 943. -/
def haiku943 : Record Reading := { value := ⟨image943, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 974. -/
def haiku974 : Record Reading := { value := ⟨image974, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 990. -/
def haiku990 : Record Reading := { value := ⟨image990, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1049. -/
def haiku1049 : Record Reading := { value := ⟨image1049, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1061. -/
def haiku1061 : Record Reading := { value := ⟨image1061, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1077. -/
def haiku1077 : Record Reading := { value := ⟨image1077, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1099. -/
def haiku1099 : Record Reading := { value := ⟨image1099, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1112. -/
def haiku1112 : Record Reading := { value := ⟨image1112, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1163. -/
def haiku1163 : Record Reading := { value := ⟨image1163, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1177. -/
def haiku1177 : Record Reading := { value := ⟨image1177, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1186. -/
def haiku1186 : Record Reading := { value := ⟨image1186, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1259. -/
def haiku1259 : Record Reading := { value := ⟨image1259, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1314. -/
def haiku1314 : Record Reading := { value := ⟨image1314, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1350. -/
def haiku1350 : Record Reading := { value := ⟨image1350, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1368. -/
def haiku1368 : Record Reading := { value := ⟨image1368, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1386. -/
def haiku1386 : Record Reading := { value := ⟨image1386, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1500. -/
def haiku1500 : Record Reading := { value := ⟨image1500, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1501. -/
def haiku1501 : Record Reading := { value := ⟨image1501, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1502. -/
def haiku1502 : Record Reading := { value := ⟨image1502, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1530. -/
def haiku1530 : Record Reading := { value := ⟨image1530, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1555. -/
def haiku1555 : Record Reading := { value := ⟨image1555, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1585. -/
def haiku1585 : Record Reading := { value := ⟨image1585, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1625. -/
def haiku1625 : Record Reading := { value := ⟨image1625, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1670. -/
def haiku1670 : Record Reading := { value := ⟨image1670, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1683. -/
def haiku1683 : Record Reading := { value := ⟨image1683, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1688. -/
def haiku1688 : Record Reading := { value := ⟨image1688, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1751. -/
def haiku1751 : Record Reading := { value := ⟨image1751, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1761. -/
def haiku1761 : Record Reading := { value := ⟨image1761, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1789. -/
def haiku1789 : Record Reading := { value := ⟨image1789, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1812. -/
def haiku1812 : Record Reading := { value := ⟨image1812, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1867. -/
def haiku1867 : Record Reading := { value := ⟨image1867, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1894. -/
def haiku1894 : Record Reading := { value := ⟨image1894, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1913. -/
def haiku1913 : Record Reading := { value := ⟨image1913, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1927. -/
def haiku1927 : Record Reading := { value := ⟨image1927, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1930. -/
def haiku1930 : Record Reading := { value := ⟨image1930, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1941. -/
def haiku1941 : Record Reading := { value := ⟨image1941, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 1994. -/
def haiku1994 : Record Reading := { value := ⟨image1994, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2034. -/
def haiku2034 : Record Reading := { value := ⟨image2034, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2083. -/
def haiku2083 : Record Reading := { value := ⟨image2083, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2089. -/
def haiku2089 : Record Reading := { value := ⟨image2089, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2140. -/
def haiku2140 : Record Reading := { value := ⟨image2140, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2196. -/
def haiku2196 : Record Reading := { value := ⟨image2196, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2220. -/
def haiku2220 : Record Reading := { value := ⟨image2220, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2394. -/
def haiku2394 : Record Reading := { value := ⟨image2394, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2415. -/
def haiku2415 : Record Reading := { value := ⟨image2415, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2423. -/
def haiku2423 : Record Reading := { value := ⟨image2423, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2427. -/
def haiku2427 : Record Reading := { value := ⟨image2427, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2449. -/
def haiku2449 : Record Reading := { value := ⟨image2449, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2485. -/
def haiku2485 : Record Reading := { value := ⟨image2485, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2506. -/
def haiku2506 : Record Reading := { value := ⟨image2506, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2509. -/
def haiku2509 : Record Reading := { value := ⟨image2509, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2577. -/
def haiku2577 : Record Reading := { value := ⟨image2577, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2618. -/
def haiku2618 : Record Reading := { value := ⟨image2618, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2646. -/
def haiku2646 : Record Reading := { value := ⟨image2646, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2686. -/
def haiku2686 : Record Reading := { value := ⟨image2686, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2727. -/
def haiku2727 : Record Reading := { value := ⟨image2727, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2728. -/
def haiku2728 : Record Reading := { value := ⟨image2728, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2733. -/
def haiku2733 : Record Reading := { value := ⟨image2733, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2740. -/
def haiku2740 : Record Reading := { value := ⟨image2740, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2741. -/
def haiku2741 : Record Reading := { value := ⟨image2741, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2779. -/
def haiku2779 : Record Reading := { value := ⟨image2779, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2784. -/
def haiku2784 : Record Reading := { value := ⟨image2784, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2843. -/
def haiku2843 : Record Reading := { value := ⟨image2843, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2859. -/
def haiku2859 : Record Reading := { value := ⟨image2859, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2874. -/
def haiku2874 : Record Reading := { value := ⟨image2874, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2886. -/
def haiku2886 : Record Reading := { value := ⟨image2886, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2960. -/
def haiku2960 : Record Reading := { value := ⟨image2960, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 2967. -/
def haiku2967 : Record Reading := { value := ⟨image2967, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3007. -/
def haiku3007 : Record Reading := { value := ⟨image3007, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3019. -/
def haiku3019 : Record Reading := { value := ⟨image3019, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3040. -/
def haiku3040 : Record Reading := { value := ⟨image3040, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3130. -/
def haiku3130 : Record Reading := { value := ⟨image3130, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3157. -/
def haiku3157 : Record Reading := { value := ⟨image3157, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3169. -/
def haiku3169 : Record Reading := { value := ⟨image3169, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3208. -/
def haiku3208 : Record Reading := { value := ⟨image3208, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3211. -/
def haiku3211 : Record Reading := { value := ⟨image3211, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3258. -/
def haiku3258 : Record Reading := { value := ⟨image3258, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3308. -/
def haiku3308 : Record Reading := { value := ⟨image3308, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3343. -/
def haiku3343 : Record Reading := { value := ⟨image3343, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3347. -/
def haiku3347 : Record Reading := { value := ⟨image3347, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3382. -/
def haiku3382 : Record Reading := { value := ⟨image3382, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3454. -/
def haiku3454 : Record Reading := { value := ⟨image3454, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3477. -/
def haiku3477 : Record Reading := { value := ⟨image3477, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3520. -/
def haiku3520 : Record Reading := { value := ⟨image3520, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3542. -/
def haiku3542 : Record Reading := { value := ⟨image3542, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3578. -/
def haiku3578 : Record Reading := { value := ⟨image3578, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3601. -/
def haiku3601 : Record Reading := { value := ⟨image3601, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3628. -/
def haiku3628 : Record Reading := { value := ⟨image3628, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3646. -/
def haiku3646 : Record Reading := { value := ⟨image3646, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3664. -/
def haiku3664 : Record Reading := { value := ⟨image3664, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3678. -/
def haiku3678 : Record Reading := { value := ⟨image3678, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3704. -/
def haiku3704 : Record Reading := { value := ⟨image3704, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3803. -/
def haiku3803 : Record Reading := { value := ⟨image3803, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3806. -/
def haiku3806 : Record Reading := { value := ⟨image3806, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3815. -/
def haiku3815 : Record Reading := { value := ⟨image3815, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3891. -/
def haiku3891 : Record Reading := { value := ⟨image3891, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3912. -/
def haiku3912 : Record Reading := { value := ⟨image3912, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3941. -/
def haiku3941 : Record Reading := { value := ⟨image3941, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 3967. -/
def haiku3967 : Record Reading := { value := ⟨image3967, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4061. -/
def haiku4061 : Record Reading := { value := ⟨image4061, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4136. -/
def haiku4136 : Record Reading := { value := ⟨image4136, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4178. -/
def haiku4178 : Record Reading := { value := ⟨image4178, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4187. -/
def haiku4187 : Record Reading := { value := ⟨image4187, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4241. -/
def haiku4241 : Record Reading := { value := ⟨image4241, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4275. -/
def haiku4275 : Record Reading := { value := ⟨image4275, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4358. -/
def haiku4358 : Record Reading := { value := ⟨image4358, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4375. -/
def haiku4375 : Record Reading := { value := ⟨image4375, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4430. -/
def haiku4430 : Record Reading := { value := ⟨image4430, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4456. -/
def haiku4456 : Record Reading := { value := ⟨image4456, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4483. -/
def haiku4483 : Record Reading := { value := ⟨image4483, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4547. -/
def haiku4547 : Record Reading := { value := ⟨image4547, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4556. -/
def haiku4556 : Record Reading := { value := ⟨image4556, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4563. -/
def haiku4563 : Record Reading := { value := ⟨image4563, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4572. -/
def haiku4572 : Record Reading := { value := ⟨image4572, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4591. -/
def haiku4591 : Record Reading := { value := ⟨image4591, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4617. -/
def haiku4617 : Record Reading := { value := ⟨image4617, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4651. -/
def haiku4651 : Record Reading := { value := ⟨image4651, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4659. -/
def haiku4659 : Record Reading := { value := ⟨image4659, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4708. -/
def haiku4708 : Record Reading := { value := ⟨image4708, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4713. -/
def haiku4713 : Record Reading := { value := ⟨image4713, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4785. -/
def haiku4785 : Record Reading := { value := ⟨image4785, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4831. -/
def haiku4831 : Record Reading := { value := ⟨image4831, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4876. -/
def haiku4876 : Record Reading := { value := ⟨image4876, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4891. -/
def haiku4891 : Record Reading := { value := ⟨image4891, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 4923. -/
def haiku4923 : Record Reading := { value := ⟨image4923, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5089. -/
def haiku5089 : Record Reading := { value := ⟨image5089, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5101. -/
def haiku5101 : Record Reading := { value := ⟨image5101, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5138. -/
def haiku5138 : Record Reading := { value := ⟨image5138, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5164. -/
def haiku5164 : Record Reading := { value := ⟨image5164, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5186. -/
def haiku5186 : Record Reading := { value := ⟨image5186, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5202. -/
def haiku5202 : Record Reading := { value := ⟨image5202, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5217. -/
def haiku5217 : Record Reading := { value := ⟨image5217, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5246. -/
def haiku5246 : Record Reading := { value := ⟨image5246, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5314. -/
def haiku5314 : Record Reading := { value := ⟨image5314, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5364. -/
def haiku5364 : Record Reading := { value := ⟨image5364, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5396. -/
def haiku5396 : Record Reading := { value := ⟨image5396, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5398. -/
def haiku5398 : Record Reading := { value := ⟨image5398, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5442. -/
def haiku5442 : Record Reading := { value := ⟨image5442, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5529. -/
def haiku5529 : Record Reading := { value := ⟨image5529, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5653. -/
def haiku5653 : Record Reading := { value := ⟨image5653, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5718. -/
def haiku5718 : Record Reading := { value := ⟨image5718, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5724. -/
def haiku5724 : Record Reading := { value := ⟨image5724, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5728. -/
def haiku5728 : Record Reading := { value := ⟨image5728, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5729. -/
def haiku5729 : Record Reading := { value := ⟨image5729, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5760. -/
def haiku5760 : Record Reading := { value := ⟨image5760, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5798. -/
def haiku5798 : Record Reading := { value := ⟨image5798, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5809. -/
def haiku5809 : Record Reading := { value := ⟨image5809, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5811. -/
def haiku5811 : Record Reading := { value := ⟨image5811, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5818. -/
def haiku5818 : Record Reading := { value := ⟨image5818, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5844. -/
def haiku5844 : Record Reading := { value := ⟨image5844, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5896. -/
def haiku5896 : Record Reading := { value := ⟨image5896, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5899. -/
def haiku5899 : Record Reading := { value := ⟨image5899, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5902. -/
def haiku5902 : Record Reading := { value := ⟨image5902, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5998. -/
def haiku5998 : Record Reading := { value := ⟨image5998, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 5999. -/
def haiku5999 : Record Reading := { value := ⟨image5999, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6010. -/
def haiku6010 : Record Reading := { value := ⟨image6010, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6011. -/
def haiku6011 : Record Reading := { value := ⟨image6011, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6096. -/
def haiku6096 : Record Reading := { value := ⟨image6096, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6158. -/
def haiku6158 : Record Reading := { value := ⟨image6158, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6162. -/
def haiku6162 : Record Reading := { value := ⟨image6162, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6296. -/
def haiku6296 : Record Reading := { value := ⟨image6296, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6337. -/
def haiku6337 : Record Reading := { value := ⟨image6337, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6351. -/
def haiku6351 : Record Reading := { value := ⟨image6351, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6363. -/
def haiku6363 : Record Reading := { value := ⟨image6363, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6366. -/
def haiku6366 : Record Reading := { value := ⟨image6366, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6440. -/
def haiku6440 : Record Reading := { value := ⟨image6440, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6441. -/
def haiku6441 : Record Reading := { value := ⟨image6441, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6446. -/
def haiku6446 : Record Reading := { value := ⟨image6446, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6468. -/
def haiku6468 : Record Reading := { value := ⟨image6468, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6494. -/
def haiku6494 : Record Reading := { value := ⟨image6494, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6508. -/
def haiku6508 : Record Reading := { value := ⟨image6508, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6509. -/
def haiku6509 : Record Reading := { value := ⟨image6509, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6553. -/
def haiku6553 : Record Reading := { value := ⟨image6553, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6554. -/
def haiku6554 : Record Reading := { value := ⟨image6554, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6647. -/
def haiku6647 : Record Reading := { value := ⟨image6647, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6678. -/
def haiku6678 : Record Reading := { value := ⟨image6678, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6728. -/
def haiku6728 : Record Reading := { value := ⟨image6728, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6766. -/
def haiku6766 : Record Reading := { value := ⟨image6766, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6792. -/
def haiku6792 : Record Reading := { value := ⟨image6792, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6838. -/
def haiku6838 : Record Reading := { value := ⟨image6838, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6856. -/
def haiku6856 : Record Reading := { value := ⟨image6856, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6912. -/
def haiku6912 : Record Reading := { value := ⟨image6912, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6945. -/
def haiku6945 : Record Reading := { value := ⟨image6945, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6949. -/
def haiku6949 : Record Reading := { value := ⟨image6949, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6955. -/
def haiku6955 : Record Reading := { value := ⟨image6955, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 6974. -/
def haiku6974 : Record Reading := { value := ⟨image6974, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7063. -/
def haiku7063 : Record Reading := { value := ⟨image7063, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7067. -/
def haiku7067 : Record Reading := { value := ⟨image7067, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7097. -/
def haiku7097 : Record Reading := { value := ⟨image7097, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7178. -/
def haiku7178 : Record Reading := { value := ⟨image7178, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7225. -/
def haiku7225 : Record Reading := { value := ⟨image7225, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7277. -/
def haiku7277 : Record Reading := { value := ⟨image7277, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7300. -/
def haiku7300 : Record Reading := { value := ⟨image7300, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7355. -/
def haiku7355 : Record Reading := { value := ⟨image7355, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7390. -/
def haiku7390 : Record Reading := { value := ⟨image7390, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7404. -/
def haiku7404 : Record Reading := { value := ⟨image7404, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7415. -/
def haiku7415 : Record Reading := { value := ⟨image7415, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7456. -/
def haiku7456 : Record Reading := { value := ⟨image7456, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7474. -/
def haiku7474 : Record Reading := { value := ⟨image7474, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7485. -/
def haiku7485 : Record Reading := { value := ⟨image7485, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7589. -/
def haiku7589 : Record Reading := { value := ⟨image7589, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7620. -/
def haiku7620 : Record Reading := { value := ⟨image7620, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7630. -/
def haiku7630 : Record Reading := { value := ⟨image7630, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7654. -/
def haiku7654 : Record Reading := { value := ⟨image7654, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7674. -/
def haiku7674 : Record Reading := { value := ⟨image7674, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7770. -/
def haiku7770 : Record Reading := { value := ⟨image7770, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7791. -/
def haiku7791 : Record Reading := { value := ⟨image7791, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7792. -/
def haiku7792 : Record Reading := { value := ⟨image7792, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7794. -/
def haiku7794 : Record Reading := { value := ⟨image7794, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7854. -/
def haiku7854 : Record Reading := { value := ⟨image7854, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7936. -/
def haiku7936 : Record Reading := { value := ⟨image7936, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 7946. -/
def haiku7946 : Record Reading := { value := ⟨image7946, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8016. -/
def haiku8016 : Record Reading := { value := ⟨image8016, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8065. -/
def haiku8065 : Record Reading := { value := ⟨image8065, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8106. -/
def haiku8106 : Record Reading := { value := ⟨image8106, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8129. -/
def haiku8129 : Record Reading := { value := ⟨image8129, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8132. -/
def haiku8132 : Record Reading := { value := ⟨image8132, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8170. -/
def haiku8170 : Record Reading := { value := ⟨image8170, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8318. -/
def haiku8318 : Record Reading := { value := ⟨image8318, "2"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8329. -/
def haiku8329 : Record Reading := { value := ⟨image8329, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8475. -/
def haiku8475 : Record Reading := { value := ⟨image8475, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8477. -/
def haiku8477 : Record Reading := { value := ⟨image8477, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8518. -/
def haiku8518 : Record Reading := { value := ⟨image8518, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8605. -/
def haiku8605 : Record Reading := { value := ⟨image8605, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8664. -/
def haiku8664 : Record Reading := { value := ⟨image8664, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8675. -/
def haiku8675 : Record Reading := { value := ⟨image8675, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8694. -/
def haiku8694 : Record Reading := { value := ⟨image8694, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8724. -/
def haiku8724 : Record Reading := { value := ⟨image8724, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8817. -/
def haiku8817 : Record Reading := { value := ⟨image8817, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8853. -/
def haiku8853 : Record Reading := { value := ⟨image8853, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8860. -/
def haiku8860 : Record Reading := { value := ⟨image8860, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8935. -/
def haiku8935 : Record Reading := { value := ⟨image8935, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8959. -/
def haiku8959 : Record Reading := { value := ⟨image8959, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8962. -/
def haiku8962 : Record Reading := { value := ⟨image8962, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 8978. -/
def haiku8978 : Record Reading := { value := ⟨image8978, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9039. -/
def haiku9039 : Record Reading := { value := ⟨image9039, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9041. -/
def haiku9041 : Record Reading := { value := ⟨image9041, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9116. -/
def haiku9116 : Record Reading := { value := ⟨image9116, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9144. -/
def haiku9144 : Record Reading := { value := ⟨image9144, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9151. -/
def haiku9151 : Record Reading := { value := ⟨image9151, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9153. -/
def haiku9153 : Record Reading := { value := ⟨image9153, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9223. -/
def haiku9223 : Record Reading := { value := ⟨image9223, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9262. -/
def haiku9262 : Record Reading := { value := ⟨image9262, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9263. -/
def haiku9263 : Record Reading := { value := ⟨image9263, "8"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9267. -/
def haiku9267 : Record Reading := { value := ⟨image9267, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9302. -/
def haiku9302 : Record Reading := { value := ⟨image9302, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9350. -/
def haiku9350 : Record Reading := { value := ⟨image9350, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9378. -/
def haiku9378 : Record Reading := { value := ⟨image9378, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9390. -/
def haiku9390 : Record Reading := { value := ⟨image9390, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9396. -/
def haiku9396 : Record Reading := { value := ⟨image9396, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9403. -/
def haiku9403 : Record Reading := { value := ⟨image9403, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9409. -/
def haiku9409 : Record Reading := { value := ⟨image9409, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9431. -/
def haiku9431 : Record Reading := { value := ⟨image9431, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9455. -/
def haiku9455 : Record Reading := { value := ⟨image9455, "0"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9503. -/
def haiku9503 : Record Reading := { value := ⟨image9503, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9562. -/
def haiku9562 : Record Reading := { value := ⟨image9562, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9623. -/
def haiku9623 : Record Reading := { value := ⟨image9623, "7"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9641. -/
def haiku9641 : Record Reading := { value := ⟨image9641, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9649. -/
def haiku9649 : Record Reading := { value := ⟨image9649, "1"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9659. -/
def haiku9659 : Record Reading := { value := ⟨image9659, "9"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9680. -/
def haiku9680 : Record Reading := { value := ⟨image9680, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9735. -/
def haiku9735 : Record Reading := { value := ⟨image9735, "4"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9770. -/
def haiku9770 : Record Reading := { value := ⟨image9770, "6"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9860. -/
def haiku9860 : Record Reading := { value := ⟨image9860, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9889. -/
def haiku9889 : Record Reading := { value := ⟨image9889, "3"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9941. -/
def haiku9941 : Record Reading := { value := ⟨image9941, "5"⟩, intake := haikuIntake }
/-- claude-haiku-5-5 on test image 9949. -/
def haiku9949 : Record Reading := { value := ⟨image9949, "6"⟩, intake := haikuIntake }

/-- the answers of claude-haiku-5-5, in the order of the draw. -/
def haikuReadings : List (Record Reading) := [haiku8694, haiku2733, haiku1761, haiku3891, haiku3941, haiku3967, haiku9623, haiku3520, haiku1502, haiku2509, haiku9641, haiku5811, haiku5529, haiku6792, haiku5089, haiku5186, haiku8065, haiku2394, haiku1751, haiku7794, haiku6010, haiku7792, haiku6553, haiku2427, haiku6468, haiku1994, haiku4708, haiku4483, haiku5164, haiku211, haiku9649, haiku8016, haiku9735, haiku7936, haiku5724, haiku3542, haiku1683, haiku4061, haiku5364, haiku9041, haiku274, haiku9403, haiku3211, haiku8817, haiku5902, haiku8318, haiku7456, haiku5653, haiku6096, haiku2740, haiku3007, haiku4831, haiku1930, haiku2967, haiku103, haiku7225, haiku6296, haiku2686, haiku5101, haiku3130, haiku1049, haiku334, haiku4430, haiku4713, haiku5202, haiku1941, haiku4275, haiku7178, haiku943, haiku5398, haiku516, haiku9455, haiku9039, haiku8978, haiku3578, haiku1501, haiku9302, haiku3454, haiku9396, haiku1368, haiku5999, haiku6766, haiku1894, haiku785, haiku1099, haiku9223, haiku7854, haiku6912, haiku857, haiku9562, haiku1812, haiku8065, haiku9350, haiku4241, haiku9949, haiku9431, haiku1688, haiku6949, haiku2960, haiku420, haiku7589, haiku7097, haiku7300, haiku1530, haiku2874, haiku1927, haiku990, haiku9860, haiku4591, haiku9153, haiku6446, haiku7654, haiku1913, haiku5396, haiku1163, haiku3343, haiku6440, haiku2220, haiku6856, haiku8853, haiku1789, haiku3040, haiku7404, haiku6337, haiku8106, haiku8605, haiku9680, haiku5217, haiku7485, haiku5896, haiku5844, haiku1500, haiku8724, haiku773, haiku3347, haiku7770, haiku6728, haiku4651, haiku5246, haiku6441, haiku6554, haiku6678, haiku1670, haiku6351, haiku1112, haiku537, haiku827, haiku3646, haiku2859, haiku5442, haiku5899, haiku528, haiku8675, haiku9941, haiku2646, haiku7415, haiku1077, haiku6351, haiku8959, haiku4891, haiku4572, haiku1259, haiku4456, haiku6838, haiku4563, haiku2886, haiku2618, haiku4617, haiku3208, haiku974, haiku6508, haiku5728, haiku2727, haiku2843, haiku7390, haiku7067, haiku7946, haiku7474, haiku2449, haiku8860, haiku6974, haiku3628, haiku9390, haiku1350, haiku6509, haiku3803, haiku9889, haiku3477, haiku623, haiku3815, haiku9770, haiku110, haiku1867, haiku8475, haiku9378, haiku7791, haiku907, haiku194, haiku5818, haiku852, haiku924, haiku2089, haiku9144, haiku7063, haiku2196, haiku1061, haiku2784, haiku5718, haiku4923, haiku3130, haiku9116, haiku6162, haiku1177, haiku6494, haiku4358, haiku3258, haiku8664, haiku5809, haiku704, haiku1555, haiku2506, haiku3806, haiku2034, haiku9659, haiku215, haiku3664, haiku307, haiku3601, haiku685, haiku6647, haiku7620, haiku2779, haiku7674, haiku4785, haiku4659, haiku213, haiku191, haiku7355, haiku919, haiku2577, haiku1186, haiku5314, haiku6366, haiku3704, haiku2728, haiku1625, haiku8106, haiku3678, haiku7277, haiku4556, haiku6945, haiku4136, haiku78, haiku1386, haiku3912, haiku8129, haiku5138, haiku189, haiku2140, haiku3382, haiku8329, haiku3157, haiku6158, haiku696, haiku9263, haiku8132, haiku9151, haiku8170, haiku6955, haiku9262, haiku5798, haiku9267, haiku2415, haiku4187, haiku2083, haiku3019, haiku3308, haiku8518, haiku6011, haiku4178, haiku2423, haiku1585, haiku5760, haiku3169, haiku560, haiku2741, haiku8962, haiku4547, haiku5998, haiku9409, haiku5729, haiku7630, haiku4375, haiku1314, haiku9503, haiku4876, haiku2485, haiku6363, haiku8935, haiku8477]

/-- how the answers of claude-opus-5-5 came in. -/
def opusIntake : Intake :=
  { source := "sha256:d11cd82adc90bb7fd4352b102bb68707d9882a1f9cdd476452fe59ebf22f4080", entered := "2026-12-25",
    route := "output: claude-opus-5-5 (claude CLI), benchmarks/images/images.py; Lean did not run the model", submitter := "Daesere" }

/-- claude-opus-5-5 on test image 78. -/
def opus78 : Record Reading := { value := ⟨image78, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 103. -/
def opus103 : Record Reading := { value := ⟨image103, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 110. -/
def opus110 : Record Reading := { value := ⟨image110, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 189. -/
def opus189 : Record Reading := { value := ⟨image189, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 191. -/
def opus191 : Record Reading := { value := ⟨image191, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 194. -/
def opus194 : Record Reading := { value := ⟨image194, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 211. -/
def opus211 : Record Reading := { value := ⟨image211, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 213. -/
def opus213 : Record Reading := { value := ⟨image213, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 215. -/
def opus215 : Record Reading := { value := ⟨image215, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 274. -/
def opus274 : Record Reading := { value := ⟨image274, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 307. -/
def opus307 : Record Reading := { value := ⟨image307, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 334. -/
def opus334 : Record Reading := { value := ⟨image334, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 420. -/
def opus420 : Record Reading := { value := ⟨image420, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 516. -/
def opus516 : Record Reading := { value := ⟨image516, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 528. -/
def opus528 : Record Reading := { value := ⟨image528, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 537. -/
def opus537 : Record Reading := { value := ⟨image537, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 560. -/
def opus560 : Record Reading := { value := ⟨image560, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 623. -/
def opus623 : Record Reading := { value := ⟨image623, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 685. -/
def opus685 : Record Reading := { value := ⟨image685, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 696. -/
def opus696 : Record Reading := { value := ⟨image696, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 704. -/
def opus704 : Record Reading := { value := ⟨image704, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 773. -/
def opus773 : Record Reading := { value := ⟨image773, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 785. -/
def opus785 : Record Reading := { value := ⟨image785, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 827. -/
def opus827 : Record Reading := { value := ⟨image827, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 852. -/
def opus852 : Record Reading := { value := ⟨image852, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 857. -/
def opus857 : Record Reading := { value := ⟨image857, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 907. -/
def opus907 : Record Reading := { value := ⟨image907, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 919. -/
def opus919 : Record Reading := { value := ⟨image919, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 924. -/
def opus924 : Record Reading := { value := ⟨image924, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 943. -/
def opus943 : Record Reading := { value := ⟨image943, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 974. -/
def opus974 : Record Reading := { value := ⟨image974, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 990. -/
def opus990 : Record Reading := { value := ⟨image990, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1049. -/
def opus1049 : Record Reading := { value := ⟨image1049, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1061. -/
def opus1061 : Record Reading := { value := ⟨image1061, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1077. -/
def opus1077 : Record Reading := { value := ⟨image1077, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1099. -/
def opus1099 : Record Reading := { value := ⟨image1099, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1112. -/
def opus1112 : Record Reading := { value := ⟨image1112, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1163. -/
def opus1163 : Record Reading := { value := ⟨image1163, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1177. -/
def opus1177 : Record Reading := { value := ⟨image1177, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1186. -/
def opus1186 : Record Reading := { value := ⟨image1186, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1259. -/
def opus1259 : Record Reading := { value := ⟨image1259, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1314. -/
def opus1314 : Record Reading := { value := ⟨image1314, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1350. -/
def opus1350 : Record Reading := { value := ⟨image1350, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1368. -/
def opus1368 : Record Reading := { value := ⟨image1368, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1386. -/
def opus1386 : Record Reading := { value := ⟨image1386, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1500. -/
def opus1500 : Record Reading := { value := ⟨image1500, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1501. -/
def opus1501 : Record Reading := { value := ⟨image1501, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1502. -/
def opus1502 : Record Reading := { value := ⟨image1502, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1530. -/
def opus1530 : Record Reading := { value := ⟨image1530, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1555. -/
def opus1555 : Record Reading := { value := ⟨image1555, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1585. -/
def opus1585 : Record Reading := { value := ⟨image1585, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1625. -/
def opus1625 : Record Reading := { value := ⟨image1625, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1670. -/
def opus1670 : Record Reading := { value := ⟨image1670, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1683. -/
def opus1683 : Record Reading := { value := ⟨image1683, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1688. -/
def opus1688 : Record Reading := { value := ⟨image1688, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1751. -/
def opus1751 : Record Reading := { value := ⟨image1751, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1761. -/
def opus1761 : Record Reading := { value := ⟨image1761, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1789. -/
def opus1789 : Record Reading := { value := ⟨image1789, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1812. -/
def opus1812 : Record Reading := { value := ⟨image1812, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1867. -/
def opus1867 : Record Reading := { value := ⟨image1867, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1894. -/
def opus1894 : Record Reading := { value := ⟨image1894, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1913. -/
def opus1913 : Record Reading := { value := ⟨image1913, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1927. -/
def opus1927 : Record Reading := { value := ⟨image1927, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1930. -/
def opus1930 : Record Reading := { value := ⟨image1930, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1941. -/
def opus1941 : Record Reading := { value := ⟨image1941, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 1994. -/
def opus1994 : Record Reading := { value := ⟨image1994, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2034. -/
def opus2034 : Record Reading := { value := ⟨image2034, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2083. -/
def opus2083 : Record Reading := { value := ⟨image2083, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2089. -/
def opus2089 : Record Reading := { value := ⟨image2089, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2140. -/
def opus2140 : Record Reading := { value := ⟨image2140, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2196. -/
def opus2196 : Record Reading := { value := ⟨image2196, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2220. -/
def opus2220 : Record Reading := { value := ⟨image2220, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2394. -/
def opus2394 : Record Reading := { value := ⟨image2394, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2415. -/
def opus2415 : Record Reading := { value := ⟨image2415, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2423. -/
def opus2423 : Record Reading := { value := ⟨image2423, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2427. -/
def opus2427 : Record Reading := { value := ⟨image2427, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2449. -/
def opus2449 : Record Reading := { value := ⟨image2449, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2485. -/
def opus2485 : Record Reading := { value := ⟨image2485, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2506. -/
def opus2506 : Record Reading := { value := ⟨image2506, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2509. -/
def opus2509 : Record Reading := { value := ⟨image2509, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2577. -/
def opus2577 : Record Reading := { value := ⟨image2577, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2618. -/
def opus2618 : Record Reading := { value := ⟨image2618, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2646. -/
def opus2646 : Record Reading := { value := ⟨image2646, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2686. -/
def opus2686 : Record Reading := { value := ⟨image2686, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2727. -/
def opus2727 : Record Reading := { value := ⟨image2727, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2728. -/
def opus2728 : Record Reading := { value := ⟨image2728, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2733. -/
def opus2733 : Record Reading := { value := ⟨image2733, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2740. -/
def opus2740 : Record Reading := { value := ⟨image2740, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2741. -/
def opus2741 : Record Reading := { value := ⟨image2741, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2779. -/
def opus2779 : Record Reading := { value := ⟨image2779, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2784. -/
def opus2784 : Record Reading := { value := ⟨image2784, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2843. -/
def opus2843 : Record Reading := { value := ⟨image2843, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2859. -/
def opus2859 : Record Reading := { value := ⟨image2859, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2874. -/
def opus2874 : Record Reading := { value := ⟨image2874, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2886. -/
def opus2886 : Record Reading := { value := ⟨image2886, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2960. -/
def opus2960 : Record Reading := { value := ⟨image2960, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 2967. -/
def opus2967 : Record Reading := { value := ⟨image2967, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3007. -/
def opus3007 : Record Reading := { value := ⟨image3007, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3019. -/
def opus3019 : Record Reading := { value := ⟨image3019, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3040. -/
def opus3040 : Record Reading := { value := ⟨image3040, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3130. -/
def opus3130 : Record Reading := { value := ⟨image3130, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3157. -/
def opus3157 : Record Reading := { value := ⟨image3157, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3169. -/
def opus3169 : Record Reading := { value := ⟨image3169, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3208. -/
def opus3208 : Record Reading := { value := ⟨image3208, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3211. -/
def opus3211 : Record Reading := { value := ⟨image3211, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3258. -/
def opus3258 : Record Reading := { value := ⟨image3258, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3308. -/
def opus3308 : Record Reading := { value := ⟨image3308, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3343. -/
def opus3343 : Record Reading := { value := ⟨image3343, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3347. -/
def opus3347 : Record Reading := { value := ⟨image3347, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3382. -/
def opus3382 : Record Reading := { value := ⟨image3382, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3454. -/
def opus3454 : Record Reading := { value := ⟨image3454, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3477. -/
def opus3477 : Record Reading := { value := ⟨image3477, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3520. -/
def opus3520 : Record Reading := { value := ⟨image3520, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3542. -/
def opus3542 : Record Reading := { value := ⟨image3542, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3578. -/
def opus3578 : Record Reading := { value := ⟨image3578, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3601. -/
def opus3601 : Record Reading := { value := ⟨image3601, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3628. -/
def opus3628 : Record Reading := { value := ⟨image3628, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3646. -/
def opus3646 : Record Reading := { value := ⟨image3646, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3664. -/
def opus3664 : Record Reading := { value := ⟨image3664, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3678. -/
def opus3678 : Record Reading := { value := ⟨image3678, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3704. -/
def opus3704 : Record Reading := { value := ⟨image3704, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3803. -/
def opus3803 : Record Reading := { value := ⟨image3803, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3806. -/
def opus3806 : Record Reading := { value := ⟨image3806, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3815. -/
def opus3815 : Record Reading := { value := ⟨image3815, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3891. -/
def opus3891 : Record Reading := { value := ⟨image3891, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3912. -/
def opus3912 : Record Reading := { value := ⟨image3912, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3941. -/
def opus3941 : Record Reading := { value := ⟨image3941, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 3967. -/
def opus3967 : Record Reading := { value := ⟨image3967, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4061. -/
def opus4061 : Record Reading := { value := ⟨image4061, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4136. -/
def opus4136 : Record Reading := { value := ⟨image4136, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4178. -/
def opus4178 : Record Reading := { value := ⟨image4178, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4187. -/
def opus4187 : Record Reading := { value := ⟨image4187, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4241. -/
def opus4241 : Record Reading := { value := ⟨image4241, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4275. -/
def opus4275 : Record Reading := { value := ⟨image4275, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4358. -/
def opus4358 : Record Reading := { value := ⟨image4358, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4375. -/
def opus4375 : Record Reading := { value := ⟨image4375, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4430. -/
def opus4430 : Record Reading := { value := ⟨image4430, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4456. -/
def opus4456 : Record Reading := { value := ⟨image4456, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4483. -/
def opus4483 : Record Reading := { value := ⟨image4483, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4547. -/
def opus4547 : Record Reading := { value := ⟨image4547, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4556. -/
def opus4556 : Record Reading := { value := ⟨image4556, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4563. -/
def opus4563 : Record Reading := { value := ⟨image4563, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4572. -/
def opus4572 : Record Reading := { value := ⟨image4572, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4591. -/
def opus4591 : Record Reading := { value := ⟨image4591, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4617. -/
def opus4617 : Record Reading := { value := ⟨image4617, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4651. -/
def opus4651 : Record Reading := { value := ⟨image4651, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4659. -/
def opus4659 : Record Reading := { value := ⟨image4659, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4708. -/
def opus4708 : Record Reading := { value := ⟨image4708, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4713. -/
def opus4713 : Record Reading := { value := ⟨image4713, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4785. -/
def opus4785 : Record Reading := { value := ⟨image4785, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4831. -/
def opus4831 : Record Reading := { value := ⟨image4831, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4876. -/
def opus4876 : Record Reading := { value := ⟨image4876, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4891. -/
def opus4891 : Record Reading := { value := ⟨image4891, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 4923. -/
def opus4923 : Record Reading := { value := ⟨image4923, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5089. -/
def opus5089 : Record Reading := { value := ⟨image5089, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5101. -/
def opus5101 : Record Reading := { value := ⟨image5101, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5138. -/
def opus5138 : Record Reading := { value := ⟨image5138, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5164. -/
def opus5164 : Record Reading := { value := ⟨image5164, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5186. -/
def opus5186 : Record Reading := { value := ⟨image5186, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5202. -/
def opus5202 : Record Reading := { value := ⟨image5202, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5217. -/
def opus5217 : Record Reading := { value := ⟨image5217, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5246. -/
def opus5246 : Record Reading := { value := ⟨image5246, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5314. -/
def opus5314 : Record Reading := { value := ⟨image5314, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5364. -/
def opus5364 : Record Reading := { value := ⟨image5364, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5396. -/
def opus5396 : Record Reading := { value := ⟨image5396, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5398. -/
def opus5398 : Record Reading := { value := ⟨image5398, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5442. -/
def opus5442 : Record Reading := { value := ⟨image5442, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5529. -/
def opus5529 : Record Reading := { value := ⟨image5529, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5653. -/
def opus5653 : Record Reading := { value := ⟨image5653, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5718. -/
def opus5718 : Record Reading := { value := ⟨image5718, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5724. -/
def opus5724 : Record Reading := { value := ⟨image5724, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5728. -/
def opus5728 : Record Reading := { value := ⟨image5728, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5729. -/
def opus5729 : Record Reading := { value := ⟨image5729, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5760. -/
def opus5760 : Record Reading := { value := ⟨image5760, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5798. -/
def opus5798 : Record Reading := { value := ⟨image5798, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5809. -/
def opus5809 : Record Reading := { value := ⟨image5809, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5811. -/
def opus5811 : Record Reading := { value := ⟨image5811, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5818. -/
def opus5818 : Record Reading := { value := ⟨image5818, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5844. -/
def opus5844 : Record Reading := { value := ⟨image5844, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5896. -/
def opus5896 : Record Reading := { value := ⟨image5896, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5899. -/
def opus5899 : Record Reading := { value := ⟨image5899, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5902. -/
def opus5902 : Record Reading := { value := ⟨image5902, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5998. -/
def opus5998 : Record Reading := { value := ⟨image5998, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 5999. -/
def opus5999 : Record Reading := { value := ⟨image5999, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6010. -/
def opus6010 : Record Reading := { value := ⟨image6010, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6011. -/
def opus6011 : Record Reading := { value := ⟨image6011, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6096. -/
def opus6096 : Record Reading := { value := ⟨image6096, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6158. -/
def opus6158 : Record Reading := { value := ⟨image6158, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6162. -/
def opus6162 : Record Reading := { value := ⟨image6162, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6296. -/
def opus6296 : Record Reading := { value := ⟨image6296, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6337. -/
def opus6337 : Record Reading := { value := ⟨image6337, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6351. -/
def opus6351 : Record Reading := { value := ⟨image6351, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6363. -/
def opus6363 : Record Reading := { value := ⟨image6363, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6366. -/
def opus6366 : Record Reading := { value := ⟨image6366, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6440. -/
def opus6440 : Record Reading := { value := ⟨image6440, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6441. -/
def opus6441 : Record Reading := { value := ⟨image6441, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6446. -/
def opus6446 : Record Reading := { value := ⟨image6446, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6468. -/
def opus6468 : Record Reading := { value := ⟨image6468, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6494. -/
def opus6494 : Record Reading := { value := ⟨image6494, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6508. -/
def opus6508 : Record Reading := { value := ⟨image6508, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6509. -/
def opus6509 : Record Reading := { value := ⟨image6509, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6553. -/
def opus6553 : Record Reading := { value := ⟨image6553, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6554. -/
def opus6554 : Record Reading := { value := ⟨image6554, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6647. -/
def opus6647 : Record Reading := { value := ⟨image6647, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6678. -/
def opus6678 : Record Reading := { value := ⟨image6678, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6728. -/
def opus6728 : Record Reading := { value := ⟨image6728, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6766. -/
def opus6766 : Record Reading := { value := ⟨image6766, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6792. -/
def opus6792 : Record Reading := { value := ⟨image6792, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6838. -/
def opus6838 : Record Reading := { value := ⟨image6838, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6856. -/
def opus6856 : Record Reading := { value := ⟨image6856, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6912. -/
def opus6912 : Record Reading := { value := ⟨image6912, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6945. -/
def opus6945 : Record Reading := { value := ⟨image6945, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6949. -/
def opus6949 : Record Reading := { value := ⟨image6949, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6955. -/
def opus6955 : Record Reading := { value := ⟨image6955, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 6974. -/
def opus6974 : Record Reading := { value := ⟨image6974, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7063. -/
def opus7063 : Record Reading := { value := ⟨image7063, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7067. -/
def opus7067 : Record Reading := { value := ⟨image7067, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7097. -/
def opus7097 : Record Reading := { value := ⟨image7097, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7178. -/
def opus7178 : Record Reading := { value := ⟨image7178, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7225. -/
def opus7225 : Record Reading := { value := ⟨image7225, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7277. -/
def opus7277 : Record Reading := { value := ⟨image7277, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7300. -/
def opus7300 : Record Reading := { value := ⟨image7300, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7355. -/
def opus7355 : Record Reading := { value := ⟨image7355, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7390. -/
def opus7390 : Record Reading := { value := ⟨image7390, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7404. -/
def opus7404 : Record Reading := { value := ⟨image7404, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7415. -/
def opus7415 : Record Reading := { value := ⟨image7415, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7456. -/
def opus7456 : Record Reading := { value := ⟨image7456, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7474. -/
def opus7474 : Record Reading := { value := ⟨image7474, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7485. -/
def opus7485 : Record Reading := { value := ⟨image7485, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7589. -/
def opus7589 : Record Reading := { value := ⟨image7589, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7620. -/
def opus7620 : Record Reading := { value := ⟨image7620, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7630. -/
def opus7630 : Record Reading := { value := ⟨image7630, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7654. -/
def opus7654 : Record Reading := { value := ⟨image7654, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7674. -/
def opus7674 : Record Reading := { value := ⟨image7674, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7770. -/
def opus7770 : Record Reading := { value := ⟨image7770, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7791. -/
def opus7791 : Record Reading := { value := ⟨image7791, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7792. -/
def opus7792 : Record Reading := { value := ⟨image7792, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7794. -/
def opus7794 : Record Reading := { value := ⟨image7794, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7854. -/
def opus7854 : Record Reading := { value := ⟨image7854, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7936. -/
def opus7936 : Record Reading := { value := ⟨image7936, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 7946. -/
def opus7946 : Record Reading := { value := ⟨image7946, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8016. -/
def opus8016 : Record Reading := { value := ⟨image8016, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8065. -/
def opus8065 : Record Reading := { value := ⟨image8065, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8106. -/
def opus8106 : Record Reading := { value := ⟨image8106, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8129. -/
def opus8129 : Record Reading := { value := ⟨image8129, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8132. -/
def opus8132 : Record Reading := { value := ⟨image8132, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8170. -/
def opus8170 : Record Reading := { value := ⟨image8170, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8318. -/
def opus8318 : Record Reading := { value := ⟨image8318, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8329. -/
def opus8329 : Record Reading := { value := ⟨image8329, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8475. -/
def opus8475 : Record Reading := { value := ⟨image8475, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8477. -/
def opus8477 : Record Reading := { value := ⟨image8477, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8518. -/
def opus8518 : Record Reading := { value := ⟨image8518, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8605. -/
def opus8605 : Record Reading := { value := ⟨image8605, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8664. -/
def opus8664 : Record Reading := { value := ⟨image8664, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8675. -/
def opus8675 : Record Reading := { value := ⟨image8675, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8694. -/
def opus8694 : Record Reading := { value := ⟨image8694, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8724. -/
def opus8724 : Record Reading := { value := ⟨image8724, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8817. -/
def opus8817 : Record Reading := { value := ⟨image8817, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8853. -/
def opus8853 : Record Reading := { value := ⟨image8853, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8860. -/
def opus8860 : Record Reading := { value := ⟨image8860, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8935. -/
def opus8935 : Record Reading := { value := ⟨image8935, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8959. -/
def opus8959 : Record Reading := { value := ⟨image8959, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8962. -/
def opus8962 : Record Reading := { value := ⟨image8962, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 8978. -/
def opus8978 : Record Reading := { value := ⟨image8978, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9039. -/
def opus9039 : Record Reading := { value := ⟨image9039, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9041. -/
def opus9041 : Record Reading := { value := ⟨image9041, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9116. -/
def opus9116 : Record Reading := { value := ⟨image9116, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9144. -/
def opus9144 : Record Reading := { value := ⟨image9144, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9151. -/
def opus9151 : Record Reading := { value := ⟨image9151, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9153. -/
def opus9153 : Record Reading := { value := ⟨image9153, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9223. -/
def opus9223 : Record Reading := { value := ⟨image9223, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9262. -/
def opus9262 : Record Reading := { value := ⟨image9262, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9263. -/
def opus9263 : Record Reading := { value := ⟨image9263, "8"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9267. -/
def opus9267 : Record Reading := { value := ⟨image9267, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9302. -/
def opus9302 : Record Reading := { value := ⟨image9302, "7"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9350. -/
def opus9350 : Record Reading := { value := ⟨image9350, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9378. -/
def opus9378 : Record Reading := { value := ⟨image9378, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9390. -/
def opus9390 : Record Reading := { value := ⟨image9390, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9396. -/
def opus9396 : Record Reading := { value := ⟨image9396, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9403. -/
def opus9403 : Record Reading := { value := ⟨image9403, "6"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9409. -/
def opus9409 : Record Reading := { value := ⟨image9409, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9431. -/
def opus9431 : Record Reading := { value := ⟨image9431, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9455. -/
def opus9455 : Record Reading := { value := ⟨image9455, "0"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9503. -/
def opus9503 : Record Reading := { value := ⟨image9503, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9562. -/
def opus9562 : Record Reading := { value := ⟨image9562, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9623. -/
def opus9623 : Record Reading := { value := ⟨image9623, "2"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9641. -/
def opus9641 : Record Reading := { value := ⟨image9641, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9649. -/
def opus9649 : Record Reading := { value := ⟨image9649, "1"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9659. -/
def opus9659 : Record Reading := { value := ⟨image9659, "9"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9680. -/
def opus9680 : Record Reading := { value := ⟨image9680, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9735. -/
def opus9735 : Record Reading := { value := ⟨image9735, "4"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9770. -/
def opus9770 : Record Reading := { value := ⟨image9770, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9860. -/
def opus9860 : Record Reading := { value := ⟨image9860, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9889. -/
def opus9889 : Record Reading := { value := ⟨image9889, "3"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9941. -/
def opus9941 : Record Reading := { value := ⟨image9941, "5"⟩, intake := opusIntake }
/-- claude-opus-5-5 on test image 9949. -/
def opus9949 : Record Reading := { value := ⟨image9949, "6"⟩, intake := opusIntake }

/-- the answers of claude-opus-5-5, in the order of the draw. -/
def opusReadings : List (Record Reading) := [opus8694, opus2733, opus1761, opus3891, opus3941, opus3967, opus9623, opus3520, opus1502, opus2509, opus9641, opus5811, opus5529, opus6792, opus5089, opus5186, opus8065, opus2394, opus1751, opus7794, opus6010, opus7792, opus6553, opus2427, opus6468, opus1994, opus4708, opus4483, opus5164, opus211, opus9649, opus8016, opus9735, opus7936, opus5724, opus3542, opus1683, opus4061, opus5364, opus9041, opus274, opus9403, opus3211, opus8817, opus5902, opus8318, opus7456, opus5653, opus6096, opus2740, opus3007, opus4831, opus1930, opus2967, opus103, opus7225, opus6296, opus2686, opus5101, opus3130, opus1049, opus334, opus4430, opus4713, opus5202, opus1941, opus4275, opus7178, opus943, opus5398, opus516, opus9455, opus9039, opus8978, opus3578, opus1501, opus9302, opus3454, opus9396, opus1368, opus5999, opus6766, opus1894, opus785, opus1099, opus9223, opus7854, opus6912, opus857, opus9562, opus1812, opus8065, opus9350, opus4241, opus9949, opus9431, opus1688, opus6949, opus2960, opus420, opus7589, opus7097, opus7300, opus1530, opus2874, opus1927, opus990, opus9860, opus4591, opus9153, opus6446, opus7654, opus1913, opus5396, opus1163, opus3343, opus6440, opus2220, opus6856, opus8853, opus1789, opus3040, opus7404, opus6337, opus8106, opus8605, opus9680, opus5217, opus7485, opus5896, opus5844, opus1500, opus8724, opus773, opus3347, opus7770, opus6728, opus4651, opus5246, opus6441, opus6554, opus6678, opus1670, opus6351, opus1112, opus537, opus827, opus3646, opus2859, opus5442, opus5899, opus528, opus8675, opus9941, opus2646, opus7415, opus1077, opus6351, opus8959, opus4891, opus4572, opus1259, opus4456, opus6838, opus4563, opus2886, opus2618, opus4617, opus3208, opus974, opus6508, opus5728, opus2727, opus2843, opus7390, opus7067, opus7946, opus7474, opus2449, opus8860, opus6974, opus3628, opus9390, opus1350, opus6509, opus3803, opus9889, opus3477, opus623, opus3815, opus9770, opus110, opus1867, opus8475, opus9378, opus7791, opus907, opus194, opus5818, opus852, opus924, opus2089, opus9144, opus7063, opus2196, opus1061, opus2784, opus5718, opus4923, opus3130, opus9116, opus6162, opus1177, opus6494, opus4358, opus3258, opus8664, opus5809, opus704, opus1555, opus2506, opus3806, opus2034, opus9659, opus215, opus3664, opus307, opus3601, opus685, opus6647, opus7620, opus2779, opus7674, opus4785, opus4659, opus213, opus191, opus7355, opus919, opus2577, opus1186, opus5314, opus6366, opus3704, opus2728, opus1625, opus8106, opus3678, opus7277, opus4556, opus6945, opus4136, opus78, opus1386, opus3912, opus8129, opus5138, opus189, opus2140, opus3382, opus8329, opus3157, opus6158, opus696, opus9263, opus8132, opus9151, opus8170, opus6955, opus9262, opus5798, opus9267, opus2415, opus4187, opus2083, opus3019, opus3308, opus8518, opus6011, opus4178, opus2423, opus1585, opus5760, opus3169, opus560, opus2741, opus8962, opus4547, opus5998, opus9409, opus5729, opus7630, opus4375, opus1314, opus9503, opus4876, opus2485, opus6363, opus8935, opus8477]

end Organum.Images
