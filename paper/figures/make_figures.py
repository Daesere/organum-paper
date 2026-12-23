"""Builds the three result figures from the saved result files in figures/data/.
   python3 make_figures.py   (run in paper/figures; writes fig-cutoff.pdf, fig-arms.pdf, fig-correction.pdf)
Plain black, grey and white so that they read in greyscale."""
import json, math
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
plt.rcParams.update({"font.size": 8, "font.family": "serif", "axes.spines.top": False, "axes.spines.right": False})
D = lambda f: json.load(open("data/" + f))

# Fig. 2 panel: the split at the training cutoff (exploratory)
c = D("cutoff-explore.json")
names = [("stated", "raw stated\nanswers"), ("inside_organum", "inside\nOrganum"), ("registry_no_recall", "registry\nrate")]
fig, ax = plt.subplots(1, 2, figsize=(6.6, 2.2), gridspec_kw={"width_ratios": [1.3, 1]})
w = 0.36
for j, (k, lab) in enumerate(names):
    b, a = c["1_brier"][k]["before"], c["1_brier"][k]["after"]
    ax[0].bar(j - w / 2, b, w, color="0.75", edgecolor="k", label="completed before Sep 2025 (412)" if j == 0 else None)
    ax[0].bar(j + w / 2, a, w, color="white", edgecolor="k", hatch="///", label="completed after (48)" if j == 0 else None)
    ax[0].text(j - w / 2 - .10, b + .006, f"{b:.3f}", ha="center", fontsize=6.5); ax[0].text(j + w / 2 + .10, a + .006, f"{a:.3f}", ha="center", fontsize=6.5)
ax[0].set_xticks(range(3)); ax[0].set_xticklabels([l for _, l in names]); ax[0].set_ylabel("Brier score")
ax[0].set_ylim(0, 0.30); ax[0].legend(frameon=False, fontsize=7, loc="upper left", bbox_to_anchor=(-0.05, -0.28), ncol=2)
for j, (k, lab) in enumerate(names):
    d = c["1_brier"][k]; lo, hi = d["ci95"]; m = d["after_minus_before"]
    ax[1].errorbar(m, 2 - j, xerr=[[m - lo], [hi - m]], fmt="o", color="k", capsize=3)
ax[1].axvline(0, color="0.5", lw=.8); ax[1].set_yticks([2, 1, 0]); ax[1].set_yticklabels(["raw stated answers","inside Organum","registry rate (cannot recall)"])
ax[1].set_xlabel("Brier change after cutoff\n(95% interval)")
fig.tight_layout(w_pad=2.5); fig.savefig("fig-cutoff.pdf"); plt.close(fig)

# Fig. 3: the three arms, locked rule and the rule chosen after the results
r = D("fig3-recount.json")
arms = [("prompt", "model alone"), ("selfcheck", "self-check"), ("gated", "gated")]
fig, ax = plt.subplots(1, 2, figsize=(6.4, 1.9))
w = 0.36
for i, (k, lab) in enumerate(arms):
    st, rs = r[k]["strict"]["right"], r[k]["resolved"]["right"]
    ax[0].bar(i - w / 2, st, w, color="0.75", edgecolor="k", label="locked rule" if i == 0 else None)
    ax[0].bar(i + w / 2, rs, w, color="white", edgecolor="k", hatch="///", label="rule chosen after results" if i == 0 else None)
    ax[0].text(i - w / 2, st + 4, str(st), ha="center", fontsize=6.5); ax[0].text(i + w / 2, rs + 4, str(rs), ha="center", fontsize=6.5)
ax[0].set_xticks(range(3)); ax[0].set_xticklabels([a[1] for a in arms]); ax[0].set_ylim(0, 520); ax[0].set_ylabel("right answers of 360")
ax[0].legend(frameon=False, fontsize=6.5, loc="upper left")
wrong = [r["prompt"]["resolved"]["wrong"], r["selfcheck"]["resolved"]["wrong"], 0]
ended = [0, 0, r["gated"]["resolved"]["ended"]]
for i in range(3):
    ax[1].bar(i - w / 2, wrong[i], w, color="0.15", edgecolor="k", label="wrong action" if i == 0 else None)
    ax[1].bar(i + w / 2, ended[i], w, color="0.8", edgecolor="k", label="ended, no action" if i == 0 else None)
    ax[1].text(i - w / 2, wrong[i] + .3, str(wrong[i]), ha="center", fontsize=6.5); ax[1].text(i + w / 2, ended[i] + .3, str(ended[i]), ha="center", fontsize=6.5)
ax[1].set_xticks(range(3)); ax[1].set_xticklabels([a[1] for a in arms]); ax[1].set_ylim(0, 13); ax[1].set_ylabel("tasks (later rule)")
ax[1].legend(frameon=False, fontsize=6.5, loc="upper left")
fig.tight_layout(); fig.savefig("fig-arms.pdf"); plt.close(fig)

# Fig. 4: the correction
f = D("fig4-correction.json")
fig, ax = plt.subplots(figsize=(6.4, 1.25))
rows = [("accepted decisions", f["accepted_decisions"], "white"), ("rest on a corrected record", f["rest_on_corrected_record"], "0.8"),
        ("prove again", f["prove_again"], "0.55"), ("lose their proof", f["lose_proof"], "0.15")]
for i, (lab, v, col) in enumerate(rows):
    ax.barh(3 - i, v, 0.6, color=col, edgecolor="k"); ax.text(v + 4, 3 - i, str(v), va="center", fontsize=7)
ax.set_yticks([3, 2, 1, 0]); ax.set_yticklabels([r[0] for r in rows]); ax.set_xlim(0, 400); ax.set_xlabel("decisions (15 not affected)")
fig.tight_layout(); fig.savefig("fig-correction.pdf"); plt.close(fig)
