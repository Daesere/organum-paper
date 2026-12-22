"""Fig. 2(b) task families: a condition (MeSH term), a primary outcome by title, and the direction
of benefit by a fixed rule on each arm's own posted value. Fixed before any template is written."""
import re

# name: (condition MeSH pattern, outcome title pattern, title must also match, better, unit pattern)
# better = "lower" | "higher", by the family's measure. Only arms whose outcome unit matches the
# unit pattern are kept, so every value in a family is on one scale. (Post-operative pain was
# dropped: its outcomes mix scales where higher and lower are better.)
FAMILIES = {
    "t2d_hba1c": (r"diabetes mellitus, type 2", r"hba1c|glycated h(a)?emoglobin|a1c", r"change", "lower",
                  r"^(percent(age)?( of)?( hba1c| glycated h(a)?emoglobin| glycosylated h(a)?emoglobin| hemoglobin a1c)?|% ?hba1c|%)$"),
    "mdd_scale": (r"depressive disorder", r"madrs|montgomery", r"change", "lower", r"scale|score|units|points"),
    "htn_sbp": (r"hypertension", r"systolic", r"change", "lower", r"mm ?hg|millimet(er|re)s? of mercury"),
    "ra_acr20": (r"arthritis, rheumatoid", r"acr ?20", r"", "higher", r"^percent(age)? of (participants|patients|subjects)$"),
    "nsclc_pfs": (r"carcinoma, non-small-cell lung", r"progression[- ]free survival|\bpfs\b", r"", "higher", r"^months$"),
    "breast_pfs": (r"breast neoplasms", r"progression[- ]free survival|\bpfs\b", r"", "higher", r"^months$"),
    "migraine_painfree": (r"migraine", r"pain[- ]free|pain freedom", r"", "higher", r"^percent(age)? of (participants|patients|subjects)$"),
}


def norm(t):
    return re.sub(r"[^a-z0-9]+", " ", (t or "").lower()).strip()


def family_of(study):
    """(family, outcome) for the first primary outcome of the study that matches a family."""
    meshes = [x["term"].lower() for x in
              (study.get("derivedSection", {}).get("conditionBrowseModule", {}).get("meshes") or [])]
    om = study.get("resultsSection", {}).get("outcomeMeasuresModule", {}).get("outcomeMeasures") or []
    for f, (cr, tr, mr, _, ur) in FAMILIES.items():
        if not any(re.search(cr, x) for x in meshes):
            continue
        o = next((o for o in om if o.get("type") == "PRIMARY" and re.search(tr, o.get("title", ""), re.I)
                  and re.search(mr, o.get("title", ""), re.I)
                  and re.search(ur, (o.get("unitOfMeasure") or "").lower().strip(), re.I)), None)
        if o:
            return f, o
    return None, None

# A change-from-baseline value outside these bounds is a baseline or a mislabelled value, not a
# change; such arms are dropped and counted (fixed bounds, wide on purpose).
CHANGE_BOUNDS = {"t2d_hba1c": (-6, 3), "mdd_scale": (-45, 15), "htn_sbp": (-70, 40)}
