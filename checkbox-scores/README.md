# Checkbox scores on ParseBench 2

ParseBench 2's scorer computes a checkbox score for every form page (`avg_forms_v2_checkboxes`: whether each checkbox is read as ticked or empty and stays with its field). The leaderboard folds it into the forms column and does not show it. This folder scores it for six parsers from their published outputs. Webcite publishes this and makes one of the products compared.

| System | Checkboxes, 500 form pages | Checkboxes, 100 fillable forms |
|---|---:|---:|
| Webcite | 95.70 | 98.74 |
| LlamaParse (Agentic Plus) | 94.62 | 98.64 |
| Extend (Parse 2) | 93.79 | 98.13 |
| Reducto (r-1) | 93.35 | 98.49 |
| Datalab (Accurate) | 91.92 | 98.39 |
| PaddleOCR-VL 1.6 | 82.90 | 93.91 |

Scored on 14 December 2026 with the harness and dataset pinned in [`pins.env`](../pins.env). No parser was rerun. Webcite's outputs are its submission ([discussion 14](https://huggingface.co/datasets/llamaindex/ParseBench-2-results/discussions/14), revision `906642365c`); the other five are the results dataset at revision `923c14a`. Webcite's scores move by about half a point between its own runs, so a gap under that (98.74 against 98.64 on fillable forms) is a tie.

Raw numbers: [`results.json`](results.json).

## Reproduce

```bash
scripts/rescore.sh work        # sets up the harness and ground truth
checkbox-scores/score_checkboxes.sh work
```

No API key and no paid calls.
