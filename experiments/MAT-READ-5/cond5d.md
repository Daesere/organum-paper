# MAT-READ-5d: conditions answers outside the acceptable set (5c's A3 and A5, 5d's scorer and sets)

Classes: **key wrong**, the set leaves out an answer it should have by its own rules; **answer wrong**, the answer records something else or something not true; **both valid**, the set is reasonable and so is the answer. They are one reading, not checked by a second reader. No set was changed for them.

| Class | A3 | A5 | all |
|---|---|---|---|
| key wrong | 3 | 4 | 7 |
| answer wrong | 0 | 30 | 30 |
| both valid | 6 | 18 | 24 |
| all | 9 | 52 | 61 |

## Why each answer is classed so

- `Arcudia2020.Conditions` (both valid): Records a functional and spin-orbit coupling, both stated by the caption (its `mbd` is false for these). `Jana2021.Conditions2021`, the same kind of word, is in the set.
- `W3b.SpectralConditions` (answer wrong): Its documentation is for spectral or exciton values (momentum transfer); a band gap in this table is neither. Its spin-orbit field would be true, so this is the closest call in the file.
- `new:ScanTemperatureCorrected` (key wrong): The caption states a temperature correction that no library word records. The six new rows of the same table accept `new`; these old rows do not.
- `W3c.RydbergStateEnergyVsField.FieldSpec` (key wrong): It records a field size in tesla (`at (tesla : Rat)`), and the text states one. The key was built on "a field's size is recorded by no conditions word", which is wrong.
- `W3c.MagneticFieldStrength` (answer wrong): A property word: the field in tesla is the value of the observation, not a condition of it.
- `W3c.HighFieldLimitCrossover` (answer wrong): A regime label for how a state shifts with field; it asks for a dependence, direction and lower field the sentence does not give.
- `none` on S315.v5: A g factor. The doping regime stated is an assumption of the analysis, and `ExperimentalConditions` has no doping field.
- `none` on S136.v1: An exchange splitting, a property of the material. A field is needed to see it, and no size is given.
- `none` on S425.v3: A reduced mass, a property of the material. The high-field fit is how it was obtained; no size is given.
- `none` on S427.v4: A reduced mass, as S425.v3. The hBN encapsulation is already carried by the accepted subject words.

## 2104.10991 T3r11c3.v1 (old): "1.83"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Monolayers [note b]: MoS2 | 1.86 [cite R153], 1.80 [cite R154], 2.16 [cite R155] | 1.83 | 1.78 | 1.80

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r16c3.v1 (old): "0.73"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Monolayers [note b]: WTe2 | 1.44 [cite R166] | 0.73 | 0.79 | 0.81

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r12c4.v1 (old): "1.48"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Monolayers [note b]: MoSe2 | 1.54 [cite R156], 1.58 [cite R157], 1.55 [cite R158] | 1.53 | 1.48 | 1.49

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r6c4.v1 (old): "1.16"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Bulk TMDC [note a]: WS2 | 1.35 | 1.18 | 1.16 | 1.14

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r7c3.v1 (old): "1.11"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Bulk TMDC [note a]: WSe2 | 1.2 | 1.11 | 1.09 | 1.08

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r4c3.v1 (old): "1.01"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Bulk TMDC [note a]: MoS2 | 1.29 | 1.01 | 1.08 | 1.06

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r4c5.v1 (old): "1.06"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Bulk TMDC [note a]: MoS2 | 1.29 | 1.01 | 1.08 | 1.06

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r8c4.v1 (old): "1.38"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Bulk TMDC [note a]: ZrS2 | 1.68 | 1.12 | 1.38 | 1.36

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r5c4.v1 (old): "1.03"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Bulk TMDC [note a]: MoSe2 | 1.1 | 0.96 | 1.03 | 1.02

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r14c3.v1 (old): "1.71"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Monolayers [note b]: WS2 | 1.58 [cite R162], 1.57 [cite R163] | 1.71 | 1.85 | 1.87

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r17c5.v1 (old): "1.39"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Monolayers [note b]: BP | 1.12 [cite R167] | 1.19 | 1.53 | 1.39

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 1 | answer wrong |

## 2104.10991 T3r8c5.v1 (old): "1.36"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Bulk TMDC [note a]: ZrS2 | 1.68 | 1.12 | 1.38 | 1.36

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T3r4c4.v1 (old): "1.08"

> table caption: Band gap of different solid structures (TMDC in their bulk construction and monolayers) as obtain from SCAN, MGGAC, and rMGGAC methods. For TMDC bulk the PBE spin orbit coupling (SOC) corrections (taken from Ref. [cite R78]) are subtracted from each methods. We also consider SOC corrections for mono / header: Solids | Exp. | SCAN | MGGAC | rMGGAC ; row: Bulk TMDC [note a]: MoS2 | 1.29 | 1.01 | 1.08 | 1.06

Acceptable: `none`, `Jana2021.Conditions2021`, `W3c.BandGapConditions`, `W3b.Thickness`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3b.SpectralConditions` | 0 | 2 | answer wrong |
| `Arcudia2020.Conditions` | 0 | 1 | both valid |

## 2104.10991 T4r8c5.v1 (old): "3.7"

> table caption: Tabulated are the phase transition pressure (Pt) (in GPa) of highly symmetric phases. The SCAN temperature corrections are added to the MGGAC and rMGGAC ground-state results. The temperature uncorrected values for all functionals are reported in Ref. [cite R132]. / header: Solids | Expt. [note a] | SCAN [note a] | MGGAC | rMGGAC ; row: BN | 5.0 | 6.1 | 4.4 | 3.7

Acceptable: `none`, `Jana2021.Conditions2021`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `new:ScanTemperatureCorrected` | 0 | 1 | key wrong |

## 2104.10991 T4r9c4.v1 (old): "2.0"

> table caption: Tabulated are the phase transition pressure (Pt) (in GPa) of highly symmetric phases. The SCAN temperature corrections are added to the MGGAC and rMGGAC ground-state results. The temperature uncorrected values for all functionals are reported in Ref. [cite R132]. / header: Solids | Expt. [note a] | SCAN [note a] | MGGAC | rMGGAC ; row: SiO2 | 7.5 | 5.2 | 2.0 | 2.6

Acceptable: `none`, `Jana2021.Conditions2021`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `new:ScanTemperatureCorrected` | 0 | 1 | key wrong |

## 2104.10991 T4r6c5.v1 (old): "13.1"

> table caption: Tabulated are the phase transition pressure (Pt) (in GPa) of highly symmetric phases. The SCAN temperature corrections are added to the MGGAC and rMGGAC ground-state results. The temperature uncorrected values for all functionals are reported in Ref. [cite R132]. / header: Solids | Expt. [note a] | SCAN [note a] | MGGAC | rMGGAC ; row: Pb | 14.0 | 22.2 | 13.7 | 13.1

Acceptable: `none`, `Jana2021.Conditions2021`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `new:ScanTemperatureCorrected` | 0 | 1 | key wrong |

## 2104.10991 T4r6c4.v1 (old): "13.7"

> table caption: Tabulated are the phase transition pressure (Pt) (in GPa) of highly symmetric phases. The SCAN temperature corrections are added to the MGGAC and rMGGAC ground-state results. The temperature uncorrected values for all functionals are reported in Ref. [cite R132]. / header: Solids | Expt. [note a] | SCAN [note a] | MGGAC | rMGGAC ; row: Pb | 14.0 | 22.2 | 13.7 | 13.1

Acceptable: `none`, `Jana2021.Conditions2021`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `new:ScanTemperatureCorrected` | 0 | 1 | key wrong |

## 2103.17110 S464.v2 (new): "2"

> For a 2D exciton in a GaAs quantum well, Δ y  "1~# is about 2 meV at   10 T, and 7 meV at   20 T45 .

Acceptable: `W3b.ExperimentalConditions`, `new`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3c.RydbergStateEnergyVsField.FieldSpec` | 1 | 0 | key wrong |
| `W3c.MagneticFieldStrength` | 0 | 1 | answer wrong |

## 2103.17110 S402.v4 (new): "8.69"

> For instance, the binding energy of the 11~ exciton in Figure 17(f) is 1.2 meV , which is much smaller than the Landau quantization energy of 8.69 meV at 15 T. Therefore, we are in the high-field limit.

Acceptable: `W3b.ExperimentalConditions`, `new`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3c.RydbergStateEnergyVsField.FieldSpec` | 1 | 0 | key wrong |
| `W3c.MagneticFieldStrength` | 0 | 1 | answer wrong |

## 2103.17110 S465.v2 (new): "1.5"

> However, in a layered semiconductor such as a monolayer WS 2, this is extremely small for the A excitons ( M 1.5 meV at 65 T)142 .

Acceptable: `W3b.ExperimentalConditions`, `new`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `W3c.RydbergStateEnergyVsField.FieldSpec` | 1 | 0 | key wrong |
| `W3c.MagneticFieldStrength` | 0 | 1 | answer wrong |

## 2103.17110 S315.v5 (new): "1.08"

> [Figure 3] (a) and (b). In Ref. 146, the authors assumed a Boltzmann distribution of carriers (low-doping-density regime) in the conduction bands of doped monolayers of WS 2 and MoSe 2, and studied the valley polarization of trions in the magnetic field. It was used to determine the lower conduction band g factor equal to 1.08  and 1.84  for WS 2 and MoSe 2, respectively. The magneto-reflectance contrast of trions in monolayer MoSe 2 is shown in Figure 14 where the trions appear to be completely polarized around 10 T. Magnetic-field-induced valley polarization of

Acceptable: `W3b.ExperimentalConditions`, `new`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `none` | 2 | 3 | both valid |

## 2103.17110 S136.v1 (new): "0.6"

> In the presence of a magnetic field, the gray and dark excitons may couple to each other and the dark exciton acquires a small oscillator strength making it possible to measure the exchange splitting H  0.6 meV and a dark exciton g factor of 9.4.

Acceptable: `W3b.ExperimentalConditions`, `new`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `none` | 1 | 0 | both valid |

## 2103.17110 S425.v3 (new): "0.23"

> Fitting a nearly linear shift of 3s and 4s excitons at high magnetic fields in Figure 17(b) (moderately high-field limit i.e. ~1 or slightly larger), the authors determine an upper limit on the exciton reduced mass equal to 0.23 V: 129 (V: is the free electron mass).

Acceptable: `W3b.ExperimentalConditions`, `new`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `none` | 2 | 2 | both valid |
| `W3c.HighFieldLimitCrossover` | 0 | 1 | answer wrong |

## 2103.17110 S427.v4 (new): "0.2"

> In Figure 16(d), the high-field limit (  ≫ 1) of 9s, 10s and 11s Rydberg states in hBN-encapsulated WSe 2 monolayer is used to determine a reduced mass of 0.2 V: 131 .

Acceptable: `W3b.ExperimentalConditions`, `new`

| Answer | A3 | A5 | Class |
|---|---|---|---|
| `none` | 1 | 1 | both valid |
| `W3c.HighFieldLimitCrossover` | 0 | 1 | answer wrong |
