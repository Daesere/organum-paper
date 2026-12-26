# Was Lean ever the limit in Fig. 1?

Asked after the results, by [rules](limit-rules.md) written before looking. One model (Claude Opus 5.6) answered, the one that had sorted the
causes; no person checked it. All answers: `limits.json`. In Lean: `Results/Limits.lean`.

| Answer | Claims of 114 |
|---|---|
| Lean was the limit | 0 |
| borderline | 27, in 22 of 59 papers |
| no test for the claim or its missing part | 40 |
| not the limit | 47 |

**The zero is weak evidence.** Any test that a program can run on records is a Lean statement, almost by definition, and where a paper gives no test
the rules do not count that against Lean. Someone who holds that a claim about causes has a meaning that Lean should carry without a stated test would count
borderline claims against it.

**Demonstrated.** For 32 claims (24 papers) the reader wrote a theorem and both judges accepted what it says. For the others, that Lean could state them is an opinion.

**The bound.** Zero in 59 papers would put the share of such papers below 5% (one-sided, 95%), if every answer is right, and only for papers drawn as these were.

**What all of this leaves out.** A claim about the world is stated as a claim about what was recorded. Whether it holds beyond the records is not stated.

## The borderline claims

The first five are the ones whose paper does give a test for the whole claim. In the other 22 the doubtful part also has no test in the paper. Lean can state
causes and possibilities once they are defined; Organum v0.2.0 has no words for them, and these papers do not say which definition they mean.

| About | Test in the paper | Claim | Why |
|---|---|---|---|
| mathematics | yes | consumers forward buying behavior will negatively influence the retailer’s profit | The paper derives profit from a formula and maximises it. A statement for every value needs real analysis, which Organum v0.2.0 does not have; over listed values it can be written. |
| mathematics | yes | Our analysis spans 9 different countermeasures against 5 classes of Spectre attacks, which we proved secure against a speculative semantics accounting for 5 different spe… | The paper proves security of programs under a model of execution. Records can only say that the paper reports the proof. Lean could state and prove the result itself, with the model of execution written out, and nobody has done that. |
| mathematics | yes | In contrast, countermeasures based on speculative load hardening cannot be securely lifted to semantics supporting indirect jump speculation. | The same: an impossibility result about programs, which records only report. |
| meaning | yes | The article also emphasizes the need to apply ethical principles in the process of using digital open sources in investigations. | Says what the article emphasises. Records can hold its sentences, but whether they amount to emphasis is a matter of reading. |
| meaning | yes | The study highlights the importance of a sound regulatory framework governing the use of electronic evidence. | The same, for what the study highlights. |
| cause | part | There is paramagnetic mineralization deposition in brain gray nuclei of WD patients | Mineral deposits are inferred from an image signal; that the signal comes from deposits is an explanation, not a recorded value. |
| cause | part | On the other hand, the supply of oxaloacetate from d-Asp by ChDDO was not able to prevent growth retardation because of a significant decrease in ChDDO gene expression at… | 'Because of' a fall in gene expression. |
| cause | part | The studyof cardiointervalography revealed a negative impact of labour conditions on the cardiovascular system. | A negative impact 'of' labour conditions. |
| cause | part | Judicial reform has mostly affected judges and prosecutors, but also lawyers in court cases as well and the public had an important role to denounce any judge or prosecut… | Whom a reform affected, and what role the public had. |
| cause | part | The comparative examination of the relative contribution of different features to the prediction reveals the dominant role of structural dynamics in enabling the adaptati… | A role 'in enabling' an adaptation. |
| cause | part | The genetic correlation between survival traits was positive and high in such a way that the selection for survival at a certain age will cause the correlated response fo… | Selection at one age 'will cause' a response at others. |
| cause | part | These long-distance pre-industrial interactions and relationships, the so-called oceanic teleconnections, are underpinned by the utilization and extraction of animals wit… | Impacts on ecosystems that 'are underpinned by' the use of animals. |
| cause | part | Three key factors have an impact on the evolution of intelligent factory tourism in China, namely, the alteration of consumer demand, institutional support, and corporate… | Factors that 'have an impact on' an evolution. |
| cause | part | Due to the fact that the impact of management standardization on the quality of life of the population is predominantly indirect: through improving the quality of managem… | An impact that is 'predominantly indirect', through named channels. |
| possibility | part | Thus, S-segment sequences of the PUUV strains isolated from HFRS patients could serve as a molecular marker for determining the likely geographic area where infection occ… | Says that a sequence could serve as a marker. |
| possibility | part | some signs in speech are not enough to reliably determine whether a person is lying or guilty. | Whether lying can be determined from signs. |
| cause | no | Our results suggest that spontaneous eye-blinks have acquired a role in social communication, similar to grooming, to adapt to complex social living during primate evolut… | A role acquired during evolution 'to adapt'. |
| cause | no | Together, these results suggest that there is a crosstalk between autophagy and apoptosis in IUGR and that p53 plays a pivotal and complex role in regulating trophoblast … | Crosstalk between processes, and a role 'in regulating'. |
| cause | no | Parallels between model outcomes and the distribution of hearths in space and time suggest that processes of sediment erosion and deposition are having complex effects on… | Processes 'having complex effects on' survivorship. |
| cause | no | Despite the relatively recent age of the hearths when compared with evidence for fire use in the Paleolithic record, the presence and absence of these fire features refle… | Presence and absence that 'reflect the outcome of' many processes. |
| cause | no | These cases are of more concern,as because of their atypical presentation there occurs a delay in diagnosis and management leading to life threatening complicationsthereb… | A delay 'leading to' complications, 'thereby increasing' mortality. |
| cause | no | Spectrums depend on estimation of 3D kinetic. | Spectra that 'depend on' an estimate; the paper offers it as an explanation. |
| cause | no | In sum, cytosolic recognition of RSV is important not only for initiating innate anti-viral responses but also for generating or maintaining efficient, short term T cell … | Recognition that is important 'for initiating' and 'for generating' responses. |
| cause | no | Justice reform is a mechanism that made it possible for citizens to increase their trust in justice. | A reform that 'made it possible' for trust to grow. |
| cause | no | By doing so, the industry can effectively address the challenges associated with timely material delivery and optimize its supply chain performance. | What following a recommendation would bring about. |
| possibility | no | Its immediacy, surprise, intentness, richness, suspense, its hesitations are irretrievable. | Qualities that cannot be retrieved. |
| possibility | no | The subject-effect of the clinic can be witnessed only when you are in situ , when you are there, present in the session. | An effect that 'can be witnessed only' in one situation. |
