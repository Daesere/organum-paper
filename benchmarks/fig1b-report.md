# Reader run fig1b

Model claude-opus-5-5 via sub (claude CLI 2.1.353 (Claude Code)), effort high, tagger claude-sonnet-5-5, Organum v0.2.0 (grows) at 62853bade42e (leanprover/lean4:v4.37.0-rc2), reader prompt ed12ada8dd93, tagger prompt 02eb05284e30, code 31e61c1173a5 (commit 65702427de61), claim seed 0, up to 3 tries. REAL RUN. Full setup: manifest.json.

| Outcome | Papers |
|---|---|
| full | 99 |
| failed | 1 |

Compiled: 99 of 100 papers read (99%).
Has theorem: 96 of 100 papers read (96%).
Unfetchable (no open full text by this method): 0. Not read for no claim: 0.
Tries of compiled files: {1: 68, 2: 24, 3: 7}.
Cost: $261.56 imputed at API list prices ($2.62 per paper read).

Draw: draw_arxiv.py, window 2026-11-01 to 2026-12-18, seed 7714093.

| Category | listed | primary_elsewhere | outside_window | already_used | withdrawn | short_abstract | no_latex | unfetchable | not_reached | drawn |
|---|---|---|---|---|---|---|---|---|---|---|
| cond-mat.mtrl-sci | 1689 | 55 | 0 | 0 | 0 | 46 | 34 | 0 | 1494 | 60 |
| astro-ph.EP | 625 | 21 | 0 | 0 | 0 | 4 | 4 | 0 | 536 | 60 |
| hep-ex | 614 | 289 | 0 | 0 | 0 | 39 | 0 | 0 | 226 | 60 |

Claim rule numbers-or-comparisons: 317 of 499 listed claim sentences kept over 107 papers tagged; 7 papers had claims but none kept, 0 had none listed; 7 papers skipped and replaced for no scorable claim. Rule: a sentence with a numeral ((?<![A-Za-z_])[-+\u2212]?\d+(?:[.,]\d+)?) or a comparison word (\b(?:than|higher|lower|larger|smaller|greater|less|more|fewer|faster|slower|compared|increas\w*|decreas\w*|exceed\w*|outperform\w*|improv\w*|reduc\w*|enhanc\w*|\w+fold)\b, case ignored).

Calls with a recorded served model: {'openai/gpt-6.3-astra': 179, 'claude-sonnet-5-5': 272, 'claude-opus-5-5': 140}; served by any other model too: 0.

Per compiled file: 14.7 records, 14.0 new words, 0.7 library words used (beyond Core).
Word reuse: 65 library words used against 1385 new words (4% reused); 36 of 99 files use at least one library word.

Most used library words: `StatedQuantity` (13), `ModelExperimentComparison` (10), `ComparisonPercentStatistic` (6), `nominal` (5), `WithinHalfUnit` (4), `UncertaintyKind` (3), `LargestLocalExcessInMassScan` (2), `MSSMTanBetaExclusion` (2), `InteractionModelUncertainty` (2), `RoundsTo` (2), `WithinFactorCount` (2), `ScaledCount` (2), `ColliderDataSet` (2), `ObservedExpectedLowerMassLimits` (1), `CriticalTestValue` (1).

Growth: 16 of 99 compiled files passed the judge and joined the library.

**Headline faithful (gate judge and headline judge both pass): 16 of 100 reads**; beside it, each judge alone: gate judge 83 of 100, headline judge 17 of 100. 1 reads without both verdicts (not counted faithful).

**Primary result (targets item 17): both-judges pass rate 0.235** over 100 papers (mean paper score; 42 of 181 frozen claims), 95% interval 0.099 to 0.371 (two-sided, fixed-n Azuma-Hoeffding). Each judge alone: gate 0.905, headline 0.245. "Not stated" answers: 17 of 181 frozen claims (9%). A paper's read is counted above only if all its frozen claims pass.

Headline judge (openai/gpt-6.3-astra): 179 judged; faithful 43 of 179 claim verdicts, theorem (or 'not stated') faithful 93, all records faithful 102; 54 files with paper values outside records. Judge cost $82.79.

Gate judge (claude-sonnet-5-5): 179 judged; faithful 163 of 179 claim verdicts, theorem (or 'not stated') faithful 166, all records faithful 178; 4 files with paper values outside records. Judge cost $31.40.

Plants `plants`, both judges:

| Kind | Planted | Caught by gate | Caught by headline | Missed by both |
|---|---|---|---|---|
| value | 5 | 5 | 4 | 0 |
| unit | 5 | 5 | 5 | 0 |
| subject | 5 | 2 | 2 | 3 |
| condition | 5 | 5 | 5 | 0 |
| source | 5 | 5 | 4 | 0 |
| claim stronger | 2 | 0 | 1 | 1 |
| claim weaker | 5 | 2 | 2 | 3 |
| outside record | 5 | 4 | 4 | 1 |
| wrong-source value | 10 | 10 | 10 | 0 |
| real error | 4 | 2 | 3 | 1 |

4 false alarms (either judge) on 20 controls; 0 items without both verdicts.

Plants `plants` (openai/gpt-6.3-astra): 40 of 51 caught (value 4/5, unit 5/5, subject 2/5, condition 5/5, source 4/5, claim stronger 1/2, claim weaker 2/5, outside record 4/5, wrong-source value 10/10, real error 3/4); 0 false alarms on 20 controls; 0 without a verdict.

**Plant miss rate (both judges), plants `plants`: 0.176** (9 of 51 missed by both), exact one-sided 97.5% upper bound 0.309.

Secondary, corrected bound: (P_lo - m_hi)/(1 - m_hi) = -0.303, with P_lo 0.099. References, not registered: independent claims -0.197; confidence sequence P_lo 0.114; stitched sub-Gaussian P_lo 0.041.

| Paper | Outcome | Tries | $ | Gate | Headline judge | Claim |
|---|---|---|---|---|---|---|
| arXiv_2611_01804 | full | 2 | 0.35 | 2 of 2 claims faithful | 1 of 2 claims faithful | When results remain retained, they can be inspected and compared together with their corre |
| arXiv_2611_02183 | full | 1 | 4.29 | 2 of 2 claims faithful | 0 of 2 claims faithful | For chargino production, an exclusion region in the chargino-neutralino mass plane is dete |
| arXiv_2611_02734 | full | 2 | 0.77 | 1 of 1 claims faithful | 0 of 1 claims faithful | No significant excess was found, and we set upper limits of $χ< (1.6\text{-}1.9)\times10^{ |
| arXiv_2611_04547 | full | 1 | 2.03 | 1 of 1 claims faithful | 0 of 1 claims faithful | Rearrangements occur as scale-free avalanches, as in ferroelastic martensites but without  |
| arXiv_2611_04976 | full | 2 | 2.95 | 1 of 2 claims faithful | 1 of 2 claims faithful | We find that planetesimals feeding the collisional cascades are less than 20 km in size, w |
| arXiv_2611_05204 | full | 1 | 1.49 | 2 of 2 claims faithful | 1 of 2 claims faithful | We find that the wavelength dependence of the transit signal provides stronger diagnostics |
| arXiv_2611_05963 | full | 1 | 1.89 | 2 of 2 claims faithful | 1 of 2 claims faithful | Forward modeling of $ξ$, which is more directly sensitive to mutual inclinations because i |
| arXiv_2611_07086 | full | 1 | 2.15 | 2 of 2 claims faithful | 0 of 2 claims faithful | The fit also yields $m_{f_{0}(980)}=0.989$ GeV and $Γ=0.090$ GeV. |
| arXiv_2611_07819 | full | 1 | 1.70 | 2 of 2 claims faithful | 0 of 2 claims faithful | Histogram shapes differ far more between runs than within a run (median $χ^2/n_\mathrm{dof |
| arXiv_2611_09704 | full | 1 | 2.93 | 2 of 2 claims faithful | 0 of 2 claims faithful | In Faraday geometry, the same reduced-symmetry structure produces four dominant, nearly ci |
| arXiv_2611_10271 | full | 1 | 3.05 | 2 of 2 claims faithful | 2 of 2 claims faithful | The strongest sensitivity occurs for $4 \lesssim Δm^2 \lesssim 10~\mathrm{eV}^2$, where os |
| arXiv_2611_12218 | full | 1 | 4.80 | 2 of 2 claims faithful | 0 of 2 claims faithful | After one trial update, it beats random sampling in all crystals at 4-16 calculations and  |
| arXiv_2611_12460 | full | 2 | 4.01 | 1 of 2 claims faithful | 0 of 2 claims faithful | As a result, spin reorientation (SR) transition $Γ_2$ $\rightarrow$ $Γ_4$ in Fe$_3$BO$_6$  |
| arXiv_2611_12560 | full | 1 | 1.55 | 2 of 2 claims faithful | 0 of 2 claims faithful | When expressed per unit $\ln P$, the published TESS and Kepler ridge-to-savanna contrasts  |
| arXiv_2611_12566 | full | 1 | 1.27 | 1 of 1 claims faithful | 0 of 1 claims faithful | Rescaling reduces the mean absolute classical-quantum temperature difference from 81.7 to  |
| arXiv_2611_12787 | full | 1 | 2.59 | 2 of 2 claims faithful | 0 of 2 claims faithful | MarsNet matches or improves on the three reanalyses in the lowest three scale heights, wit |
| arXiv_2611_13222 | full | 1 | 3.53 | 2 of 2 claims faithful | 0 of 2 claims faithful | It achieves a TrackML score of 0.959 over all reconstructable tracks, representing, to our |
| arXiv_2611_13643 | full | 1 | 0.62 | 1 of 1 claims faithful | 1 of 1 claims faithful | At low transverse momentum, the associated charged-particle multiplicity is observed to be |
| arXiv_2611_14330 | full | 1 | 2.45 | 1 of 2 claims faithful | 0 of 2 claims faithful | The catalogue has 498 objects with image-verified positions in two or more oppositions tha |
| arXiv_2611_15767 | full | 1 | 1.69 | 2 of 2 claims faithful | 0 of 2 claims faithful | The concurrent increase in transverse displacement (uT) provides microscopic evidence for  |
| arXiv_2611_17651 | full | 1 | 1.51 | 2 of 2 claims faithful | 0 of 2 claims faithful | An outer bound is set for the solar core at $90\%$ confidence level as $0.499R_\odot$ for  |
| arXiv_2611_17849 | full | 1 | 0.94 | 2 of 2 claims faithful | 2 of 2 claims faithful | Collisions with Pb, Xe, O and Ne beams provide centre-of-mass energies from 13.1 to 47.9 T |
| arXiv_2611_17904 | full | 1 | 1.66 | 2 of 2 claims faithful | 2 of 2 claims faithful | Median local $5σ$ discovery thresholds are 0.0894 and 0.109 $μ$b/sr. |
| arXiv_2611_17985 | full | 1 | 2.18 | 2 of 2 claims faithful | 0 of 2 claims faithful | the layered Ruddlesden-Popper systems Pr$_0.5$Ca$_1.5$MnO$_4$ and PrCa$_2$Mn$_2$O$_7$ at h |
| arXiv_2611_18107 | full | 2 | 0.72 | 1 of 1 claims faithful | 0 of 1 claims faithful | We find that library-dependent differences in the facular treatment introduce systematic b |
| arXiv_2611_19060 | full | 1 | 2.41 | 2 of 2 claims faithful | 0 of 2 claims faithful | Ni forms an interfacial layer about one monolayer thick with an excess of 7.4-9.6 atoms/nm |
| arXiv_2611_19134 | full | 1 | 1.84 | 2 of 2 claims faithful | 2 of 2 claims faithful | find that both models reproduce the additional anomaly, with the 3L1S model being favored  |
| arXiv_2611_21468 | full | 1 | 3.87 | 1 of 2 claims faithful | 0 of 2 claims faithful | We find that these programs are sensitive to sub-Saturn to Jupiter mass exoplanets with ef |
| arXiv_2611_21758 | full | 3 | 5.98 | 2 of 2 claims faithful | 0 of 2 claims faithful | yielding 23,339 threshold crossing events |
| arXiv_2611_22538 | full | 1 | 2.06 | 2 of 2 claims faithful | 0 of 2 claims faithful | Using the bare cubic vertex appears to improve agreement with the thermodynamic measuremen |
| arXiv_2611_22861 | full | 1 | 1.56 | 1 of 1 claims faithful | 0 of 1 claims faithful | Layer-resolved spectroscopic measurements reveal that the hybridization of La and Pr 5d or |
| arXiv_2611_22891 | full | 1 | 2.64 | 2 of 2 claims faithful | 0 of 2 claims faithful | a robustness test estimates the largest errors-on-errors effects that could be present in  |
| arXiv_2611_22913 | full | 3 | 1.71 | 1 of 1 claims faithful | 0 of 1 claims faithful | we have discovered a new regime of gap opening for small grains with $St \lesssim 10^{-2}$ |
| arXiv_2611_24759 | full | 1 | 1.92 | 1 of 1 claims faithful | 0 of 1 claims faithful | We show that these shapes, rather than the binding strength alone, decide which MOFs suit  |
| arXiv_2611_25098 | full | 2 | 1.67 | 2 of 2 claims faithful | 2 of 2 claims faithful | 729 candidate events are selected with a minimum electron energy of 500 MeV |
| arXiv_2611_25803 | full | 1 | 3.23 | 2 of 2 claims faithful | 0 of 2 claims faithful | We found that clouds generally increase phase-curve amplitudes and reduce eastward offsets |
| arXiv_2611_28140 | full | 1 | 1.20 | 2 of 2 claims faithful | 2 of 2 claims faithful | For the Gaussian Regge-eikonal $W\le3.75$, whereas the data give $W=5.3$-$6.0$ at all eigh |
| arXiv_2611_29539 | full | 2 | 3.17 | 1 of 1 claims faithful | 1 of 1 claims faithful | The hybrid route reduces bonding defects in SiO2 and As and builds the first sharp diffrac |
| arXiv_2611_30158 | full | 1 | 1.51 | 2 of 2 claims faithful | 0 of 2 claims faithful | We find that shock heating can substantially increase the disk temperature in inner region |
| arXiv_2611_31057 | full | 1 | 3.72 | 1 of 2 claims faithful | 0 of 2 claims faithful | we derive robust absolute masses and orbital solutions for 13 planets in 11 systems with c |
| arXiv_2611_31419 | full | 1 | 3.72 | 2 of 2 claims faithful | 0 of 2 claims faithful | Our modeling also constrains the dynamical masses and orbits for 32 previously known radia |
| arXiv_2611_32103 | full | 2 | 3.21 | 2 of 2 claims faithful | 0 of 2 claims faithful | In the ideal nonrelativistic limit, an antiunitary in-plane half-translation enforces oppo |
| arXiv_2611_32109 | full | 2 | 2.15 | 2 of 2 claims faithful | 2 of 2 claims faithful | The outcome of the satellite system depends on which moon experiences enhanced tidal migra |
| arXiv_2611_34118 | full | 1 | 4.03 | 1 of 2 claims faithful | 0 of 2 claims faithful | First-principles calculations of more than a hundred compounds demonstrate that greater qu |
| arXiv_2611_35318 | full | 2 | 1.96 | 2 of 2 claims faithful | 2 of 2 claims faithful | Predicted plateau widths agree well with experiment: 95.5 percent are within a factor of 1 |
| arXiv_2611_36604 | full | 1 | 1.60 | 2 of 2 claims faithful | 1 of 2 claims faithful | Detection probabilities exceed $50\%$ for companions more massive than $\sim12\,M_{\rm Jup |
| arXiv_2611_37822 | full | 1 | 2.63 | 2 of 2 claims faithful | 0 of 2 claims faithful | Finally, population synthesis models, previously thought to broadly over-produce near-reso |
| arXiv_2611_38431 | full | 1 | 3.10 | 1 of 2 claims faithful | 0 of 2 claims faithful | Oh dominated Fe magnetism is shown to be weak and stable with thermal annealing, up to at  |
| arXiv_2611_39641 | full | 1 | 3.85 | 2 of 2 claims faithful | 0 of 2 claims faithful | Nonequilibrium molecular dynamics (172 runs, 3825 ns) gives a loop velocity sinusoidal in  |
| arXiv_2611_40499 | full | 1 | 1.24 | 2 of 2 claims faithful | 0 of 2 claims faithful | The resulting predictions achieve Root Mean Square (RMS) error of 0.013 for proper eccentr |
| arXiv_2611_40562 | full | 3 | 6.96 | 1 of 2 claims faithful | 0 of 2 claims faithful | On the Alexandria database, with whole chemical systems held out, both routes agree for 86 |
| arXiv_2611_41475 | full | 3 | 4.03 | 2 of 2 claims faithful | 0 of 2 claims faithful | Sixty-eight runs satisfy the density and water constraints, all at $Δ$IW$\pm0$ or $+1$ wit |
| arXiv_2612_00135 | full | 1 | 2.08 | 2 of 2 claims faithful | 0 of 2 claims faithful | Asteroid 2026 LO4 is the first known object that is co-orbital with Venus with a low to mo |
| arXiv_2612_00466 | full | 2 | 1.74 | 0 of 1 claims faithful | 1 of 1 claims faithful | From these modes we predict the temperature-dependent electron viscosity and show it scale |
| arXiv_2612_01425 | full | 1 | 1.20 | 2 of 2 claims faithful | 1 of 2 claims faithful | We project that, with $10^{14}$ muon decays detected by the ECAL (corresponding to approxi |
| arXiv_2612_01499 | full | 3 | 4.43 | 2 of 2 claims faithful | 1 of 2 claims faithful | On designated objects in 14 public tiles chosen before the linker ran, it links 15 of 18 l |
| arXiv_2612_01624 | full | 1 | 1.90 | 2 of 2 claims faithful | 0 of 2 claims faithful | The multi-aperture profile index is $γ=1.17\pm0.13$ over 2.97-4.87 au after perihelion, co |
| arXiv_2612_03274 | full | 1 | 1.83 | 2 of 2 claims faithful | 1 of 2 claims faithful | For a stable Earth-Moon distant retrograde orbit, the largest intra-period eigenvalue modu |
| arXiv_2612_03360 | full | 1 | 3.15 | 2 of 2 claims faithful | 0 of 2 claims faithful | The frozen center vanishes on a zero line, the root of a single sum over the odd zonal ter |
| arXiv_2612_04133 | full | 1 | 3.37 | 2 of 2 claims faithful | 0 of 2 claims faithful | project a vertex resolution of 5-7 mm and a drift-dependent TPC-PDS matching efficiency (f |
| arXiv_2612_04525 | full | 2 | 1.82 | 2 of 2 claims faithful | 0 of 2 claims faithful | We find that the inferred radii are typically 10%-40% within the true value. |
| arXiv_2612_05314 | full | 1 | 2.61 | 2 of 2 claims faithful | 0 of 2 claims faithful | For $D^0$ triggers with $8<p_{\mathrm{T}}^{D^0}<50$ GeV/c, hybrid hadronization predicts m |
| arXiv_2612_05888 | full | 2 | 2.26 | 1 of 1 claims faithful | 0 of 1 claims faithful | Across X23, anharmonic lattice free-energy corrections have a mean absolute magnitude of 0 |
| arXiv_2612_06151 | full | 3 | 2.68 | 1 of 1 claims faithful | 0 of 1 claims faithful | Generally, the oxygen fugacity between the core-mantle boundary and the surface of the man |
| arXiv_2612_06750 | full | 1 | 1.09 | 2 of 2 claims faithful | 0 of 2 claims faithful | using mode-resolved first-principles calculations, we demonstrate that the hole mobility i |
| arXiv_2612_07685 | full | 1 | 3.69 | 1 of 1 claims faithful | 1 of 1 claims faithful | Values of $\tanβ>8$ ($>19$) are excluded at the 95% confidence level for neutral Higgs bos |
| arXiv_2612_08672 | full | 2 | 1.26 | 2 of 2 claims faithful | 1 of 2 claims faithful | Additionally, it is faster than the conventional fitting approach. |
| arXiv_2612_08789 | full | 2 | 3.55 | 1 of 2 claims faithful | 1 of 2 claims faithful | These structural modifications lead to strong quenching of excitonic emission and increasi |
| arXiv_2612_09413 | full | 2 | 3.53 | 2 of 2 claims faithful | 0 of 2 claims faithful | As the number of independent measurements decreases, the RSNR rises well above 5.0 and rea |
| arXiv_2612_10633 | full | 2 | 3.28 | 2 of 2 claims faithful | 0 of 2 claims faithful | The $^{14}$C transition is particularly well suited to measuring weak magnetism and thereb |
| arXiv_2612_10983 | full | 1 | 2.01 | 2 of 2 claims faithful | 1 of 2 claims faithful | For every $N\geq 3$, an isolated middle band has a van Hove singularity with density of st |
| arXiv_2612_11394 | full | 2 | 6.63 | 2 of 2 claims faithful | 0 of 2 claims faithful | production of meta-stable chirally pure $\tildeτ_\mathrm{L+R}$ pairs is excluded for $\til |
| arXiv_2612_11444 | full | 1 | 5.54 | 2 of 2 claims faithful | 0 of 2 claims faithful | Combining the two data-sets, an excess of events over the background is observed with a si |
| arXiv_2612_11562 | full | 3 | 2.75 | 1 of 1 claims faithful | 0 of 1 claims faithful | Electronic correlations also stabilize fcc iron relative to hcp iron and noticeably improv |
| arXiv_2612_11993 | full | 1 | 2.54 | 1 of 2 claims faithful | 0 of 2 claims faithful | This modeling technique was successfully applied to the recent 5.7 tonne-year science run  |
| arXiv_2612_12918 | full | 1 | 3.51 | 2 of 2 claims faithful | 0 of 2 claims faithful | Because a higher effective stacking-fault energy weakens pinning, the first dislocation on |
| arXiv_2612_13686 | full | 1 | 1.86 | 2 of 2 claims faithful | 0 of 2 claims faithful | Although the new tests use no information on the decay dynamics, they are as sensitive as, |
| arXiv_2612_15039 | full | 1 | 1.71 | 1 of 2 claims faithful | 0 of 2 claims faithful | Higher-order electron-phonon coupling additionally reshapes the photoexcited potential-ene |
| arXiv_2612_15932 | full | 1 | 2.79 | 2 of 2 claims faithful | 2 of 2 claims faithful | In a 32-bead water simulation, native bead batching delivered 14.5x the throughput of the  |
| arXiv_2612_17304 | full | 1 | 1.05 | 1 of 1 claims faithful | 1 of 1 claims faithful | We further set 90% confidence level upper limits for dark matter that scatters off electro |
| arXiv_2612_17320 | full | 2 | 4.14 | 2 of 2 claims faithful | 2 of 2 claims faithful | Scalar LQs with $β=1$ are (expected to be) excluded at 95% confidence level for masses bel |
| arXiv_2612_18527 | full | 2 | 2.40 | 2 of 2 claims faithful | 0 of 2 claims faithful | the duration of the habitable state decreases the later it begins, as a brighter Sun requi |
| arXiv_2612_19266 | full | 2 | 2.17 | 1 of 2 claims faithful | 0 of 2 claims faithful | On independently generated in-distribution test data with $\mathrm{SNR}\geq200$, the class |
| arXiv_2612_20569 | full | 1 | 3.20 | 2 of 2 claims faithful | 0 of 2 claims faithful | Outside of the water iceline, planets with a larger envelope mass fraction and a higher Z  |
| arXiv_2612_21836 | full | 2 | 2.67 | 1 of 1 claims faithful | 1 of 1 claims faithful | Atomistic simulations establish that the exchange-bias field is not determined by the IL-D |
| arXiv_2612_21866 | full | 1 | 1.95 | 2 of 2 claims faithful | 1 of 2 claims faithful | The resulting surface hosts opposite local spin polarizations of approximately $\pm55.5\%$ |
| arXiv_2612_22334 | full | 2 | 4.53 | 2 of 2 claims faithful | 0 of 2 claims faithful | The analysis provides the first evidence for the non-resonant $B^+ \to K^0 π^+ π^0$ decay, |
| arXiv_2612_22386 | full | 1 | 3.08 | 2 of 2 claims faithful | 0 of 2 claims faithful | Stacking a pentagonal B$_2$P motif into three dimensions yields two nearly degenerate bulk |
| arXiv_2612_24227 | failed | 3 | 2.76 | - | - | FADE achieves the lowest median $Δv$ in all six problems, with statistically significant d |
| arXiv_2612_25133 | full | 1 | 1.82 | 1 of 1 claims faithful | 0 of 1 claims faithful | With a matching that requires a track-particle overlap of at least 90%, the most performan |
| arXiv_2612_25445 | full | 1 | 1.79 | 1 of 1 claims faithful | 0 of 1 claims faithful | In contrast, 1-D models predict more clouds on the evening limb, strongly discrepant with  |
| arXiv_2612_25786 | full | 1 | 1.28 | 2 of 2 claims faithful | 2 of 2 claims faithful | With empirical rocksalt gaps, the interface gives valence and conduction-band offsets of $ |
| arXiv_2612_26770 | full | 1 | 7.54 | 1 of 2 claims faithful | 1 of 2 claims faithful | In $W$+$c$ events, the predictions of Pythia 8 with the A14 tune describe the longitudinal |
| arXiv_2612_28161 | full | 1 | 3.78 | 2 of 2 claims faithful | 0 of 2 claims faithful | The sign change comes from the hopping between the xy orbitals of neighbouring ions, which |
| arXiv_2612_28484 | full | 1 | 2.36 | 2 of 2 claims faithful | 1 of 2 claims faithful | Corrected for the preference of the sample for face-on orbits, this corresponds to a mean  |
| arXiv_2612_28720 | full | 1 | 1.82 | 1 of 1 claims faithful | 0 of 1 claims faithful | Moreover, despite nearly identical activation barriers, the two supported 2D materials dis |
| arXiv_2612_29439 | full | 1 | 1.54 | 2 of 2 claims faithful | 0 of 2 claims faithful | In addition to H$_2$O and CO detected on all three planets, we find Na emission signals in |
| arXiv_2612_30205 | full | 2 | 3.22 | 1 of 2 claims faithful | 0 of 2 claims faithful | we show that a ferroelectric In$_{2}$Se$_{3}$ substrate switches the ASHE of monolayer MnB |
| arXiv_2612_30673 | full | 1 | 2.41 | 1 of 2 claims faithful | 0 of 2 claims faithful | We find a consistent 128.5-day periodic signal in the RVs and propose a planet as the most |
| arXiv_2612_30704 | full | 1 | 1.11 | 2 of 2 claims faithful | 1 of 2 claims faithful | By suppressing mechanical dissipation and environmental noise, we achieve a magnetic-field |

