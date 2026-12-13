# MAT-READ-4a step 1: Ning et al.'s papers

Source: github.com/wenkaining/Bandgap-Extraction-Comparison at 0478a987a7fdbb26814555b7e004669bc23ee460. List: [ning_list.tsv](ning_list.tsv), 200 papers (DOI and arXiv id), from `DOIs.xlsx` and `arXiv_mtrl-sci_200.json`. Two arXiv ids that the sheet holds as floating-point numbers are taken from the JSON. The same 200 are used for the publisher and the arXiv comparison.

Overlap with our corpus (arXiv ids and DOIs found in this repo and in the mat-read paper and source folders): none.

Dev set (MAT-READ-4b, approved by Thomas): [ning_dev.tsv](ning_dev.tsv), 5 papers with a gap and 5 without, seed 0, drawn by [ning_draw.py](ning_draw.py) from the arXiv annotation. The file lists the 10 ids without saying which group each is in. The other 190 papers' gold stays unopened.
