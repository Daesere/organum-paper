# STOPPED, not scored (2026-12-23)
Thomas started this pilot on his machine and stopped it at about 02:49Z, after the coordinator told him
about an error in the arm table: tables.py kept the LAST adverse-event group whose title matched an arm,
so a follow-up, extension or switched-over group could replace the randomised arm (corrected in
fig2b/ae_groups.py -> fig2b/arms-v2.jsonl; 72 of 722 records). 53 of these 60 tasks held one of them.
It was stopped because of the table error, not because of any result: its partial replies are discarded
unread and unscored, and nothing from it was pushed. The rebuilt pilot is ../fig2b-search2 (new seed
20261229, corrected records, same go/no-go rule).
