# MAT-READ-3k step 2: the gap disagreements of 3g-shared, paper 2104.10991

32 numbers ({'Capelle2006.FundamentalGap': 18, 'Capelle2006.KohnShamGap': 14}); r2 writes `W3c.BandGap` in all of them.

## The words' index lines, as P2D showed them

```
Reading.S01_birds_eye_dft_2006 | Capelle2006.FundamentalGap | structure [fills property] | Type | **Fundamental gap.** `Δ = E(N+1) + E(N-1) - 2E(N)`, the discontinuity of the total ground-state energy functional, equal to the Kohn-Sham …
Reading.S01_birds_eye_dft_2006 | Capelle2006.KohnShamGap | structure [fills property] | Type | **Kohn-Sham gap.** `Δ_KS = ε_(N+1) - ε_N`, the difference between the lowest unoccupied and the highest occupied Kohn-Sham eigenvalues, the …
Reading.W3cC124 | W3c.BandGap | structure | Type | **Band gap.** The energy gap between the occupied and the unoccupied electronic states of a solid, such as the gap between the top of the …
Reading.S02_dft_solid_state_2014 | Hasnip2014.bandGap | def | : Capelle2006.FundamentalGap | **Band gap.** The energy gap of a material as the review defines it: the difference between the electron affinity and the first ionization …
Reading.S02_dft_solid_state_2014 | Hasnip2014.kohnShamBandGap | def | : Capelle2006.KohnShamGap | **Kohn-Sham band gap.** The gap from the Kohn-Sham valence and conduction eigenvalues, which the review says underestimates the band gap of …
```

r1's stage 2 wrote the constants `Hasnip2014.bandGap` / `Hasnip2014.kohnShamBandGap`, whose types are the two Capelle words.

## Same or different `what`

| r1 property | `what` of r1 and r2 | numbers |
|---|---|---|
| `Capelle2006.FundamentalGap` | different | 18 |
| `Capelle2006.KohnShamGap` | different | 2 |
| `Capelle2006.KohnShamGap` | identical | 12 |

| r1 property | quantity r1's `what` names | quantity r2's names | numbers |
|---|---|---|---|
| `Capelle2006.FundamentalGap` | band gap | band gap | 18 |
| `Capelle2006.KohnShamGap` | band gap | band gap | 14 |

## Every number

| number | item | r1 property | r1 what | r2 what |
|---|---|---|---|---|
| 1.68 | T1r10c2.v1 | `FundamentalGap` | ZrS2 bulk band gap, experimental (Table IV) | ZrS2 band gap, experimental value from Table IV (bulk) |
| 1.12 | T1r10c3.v1 | `FundamentalGap` | ZrS2 bulk band gap, SCAN (Table IV) | ZrS2 band gap computed with SCAN (Table IV) |
| 1.38 | T1r10c4.v1 | `FundamentalGap` | ZrS2 bulk band gap, MGGAC (Table IV) | ZrS2 band gap computed with MGGAC (Table IV) |
| 1.36 | T1r10c5.v1 | `FundamentalGap` | ZrS2 bulk band gap, rMGGAC (Table IV) | ZrS2 band gap computed with rMGGAC (Table IV) |
| 1.2 | T1r11c2.v1 | `FundamentalGap` | ZrSe2 bulk band gap, experimental (Table IV) | ZrSe2 band gap, experimental value from Table IV (bulk) |
| 0.51 | T1r11c3.v1 | `FundamentalGap` | ZrSe2 bulk band gap, SCAN (Table IV) | ZrSe2 band gap computed with SCAN (Table IV) |
| 0.80 | T1r11c4.v1 | `FundamentalGap` | ZrSe2 bulk band gap, MGGAC (Table IV) | ZrSe2 band gap computed with MGGAC (Table IV) |
| 0.76 | T1r11c5.v1 | `FundamentalGap` | ZrSe2 bulk band gap, rMGGAC (Table IV) | ZrSe2 band gap computed with rMGGAC (Table IV) |
| 0.68 | T1r5c3.v1 | `FundamentalGap` | HfSe2 bulk band gap, SCAN (Table IV) | HfSe2 band gap computed with SCAN (Table IV) |
| 0.90 | T1r5c5.v1 | `FundamentalGap` | HfSe2 bulk band gap, rMGGAC (Table IV) | HfSe2 band gap computed with rMGGAC (Table IV) |
| 1.01 | T1r6c3.v1 | `FundamentalGap` | MoS2 bulk band gap, SCAN (Table IV) | MoS2 band gap computed with SCAN (Table IV) |
| 1.06 | T1r6c5.v1 | `FundamentalGap` | MoS2 bulk band gap, rMGGAC (Table IV) | MoS2 band gap computed with rMGGAC (Table IV) |
| 0.96 | T1r7c3.v1 | `FundamentalGap` | MoSe2 bulk band gap, SCAN (Table IV) | MoSe2 band gap computed with SCAN (Table IV) |
| 1.02 | T1r7c5.v1 | `FundamentalGap` | MoSe2 bulk band gap, rMGGAC (Table IV) | MoSe2 band gap computed with rMGGAC (Table IV) |
| 1.18 | T1r8c3.v1 | `FundamentalGap` | WS2 bulk band gap, SCAN (Table IV) | WS2 band gap computed with SCAN (Table IV) |
| 1.14 | T1r8c5.v1 | `FundamentalGap` | WS2 bulk band gap, rMGGAC (Table IV) | WS2 band gap computed with rMGGAC (Table IV) |
| 1.11 | T1r9c3.v1 | `FundamentalGap` | WSe2 bulk band gap, SCAN (Table IV) | WSe2 band gap computed with SCAN (Table IV) |
| 1.08 | T1r9c5.v1 | `FundamentalGap` | WSe2 bulk band gap, rMGGAC (Table IV) | WSe2 band gap computed with rMGGAC (Table IV) |
| 1.80 | T6r1c10.v1 | `KohnShamGap` | MoS2 monolayer band gap, third computed column (taken as rMGGAC) | MoS2 monolayer band gap, third computed column (taken as rMGGAC) |
| 1.53 | T6r1c13.v1 | `KohnShamGap` | MoSe2 monolayer band gap, first computed column (taken as SCAN) | MoSe2 monolayer band gap, first computed column (taken as SCAN) |
| 1.48 | T6r1c14.v1 | `KohnShamGap` | MoSe2 monolayer band gap, second computed column (taken as MGGAC) | MoSe2 monolayer band gap, second computed column (taken as MGGAC) |
| 1.49 | T6r1c15.v1 | `KohnShamGap` | MoSe2 monolayer band gap, third computed column (taken as rMGGAC) | MoSe2 monolayer band gap, third computed column (taken as rMGGAC) |
| 1.08 | T6r1c19.v1 | `KohnShamGap` | MoTe2 monolayer band gap, second computed column (taken as MGGAC) | MoTe2 monolayer band gap, second computed column (taken as MGGAC) |
| 1.85 | T6r1c24.v1 | `KohnShamGap` | WS2 monolayer band gap, second computed column (taken as MGGAC) | WS2 monolayer band gap, second computed column (taken as MGGAC) |
| 1.51 | T6r1c28.v1 | `KohnShamGap` | WSe2 monolayer band gap, first computed column (taken as SCAN) | WSe2 monolayer band gap, second computed column (taken as MGGAC) |
| 4.80 | T6r1c3.v1 | `KohnShamGap` | h-BN monolayer band gap, first computed column (taken as SCAN) | h-BN monolayer band gap, first computed column (taken as SCAN; column header not in the text) |
| 0.79 | T6r1c33.v1 | `KohnShamGap` | WTe2 monolayer band gap, second computed column (taken as MGGAC) | WTe2 monolayer band gap, second computed column (taken as MGGAC) |
| 1.53 | T6r1c38.v1 | `KohnShamGap` | BP monolayer band gap, second computed column (taken as MGGAC) | BP monolayer band gap, second computed column (taken as MGGAC) |
| 5.39 | T6r1c4.v1 | `KohnShamGap` | h-BN monolayer band gap, second computed column (taken as MGGAC) | h-BN monolayer band gap, second computed column (taken as MGGAC) |
| 5.33 | T6r1c5.v1 | `KohnShamGap` | h-BN monolayer band gap, third computed column (taken as rMGGAC) | h-BN monolayer band gap, third computed column (taken as rMGGAC) |
| 1.83 | T6r1c8.v1 | `KohnShamGap` | MoS2 monolayer band gap, first computed column (taken as SCAN) | MoS2 monolayer band gap, first computed column (taken as SCAN) |
| 1.78 | T6r1c9.v1 | `KohnShamGap` | MoS2 monolayer band gap, second computed column (taken as MGGAC) | MoS2 monolayer band gap, second computed column (taken as MGGAC) |
