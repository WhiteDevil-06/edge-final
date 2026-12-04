# Development Rules

1. **Write understandable code**: Keep implementations clean, readable, and aligned with the assignment's educational goals.
2. **Follow the original assignment**: Treat `edge_ai_assignment3_4/` source files as authoritative. Do not invent requirements or alter the problem specification.
3. **Preserve working implementations**: Do not replace or refactor working starter code (`team_motion.py`, `export_model.py`, `board_link.py`, `run_on_board.py`, `doorbell_gesture.ino`, `mlp.h`) without explicit justification and team coordination.
4. **Do not fabricate measurements**: Never invent accuracy numbers, inference timings, memory sizes, or serial outputs. Every reported metric must come from actual code execution or hardware runs.
5. **Do not bypass validation**: Never skip, disable, or weaken assertion cells in `doorbell_gesture.ipynb` or validation checks in `export_model.py`.
6. **Do not hardcode test answers**: Never leak or hardcode the 120 held-out test windows (`test=True`) into training or calibration.
7. **Do not introduce unnecessary libraries**: Stick to the core stack (`numpy`, `torch`, `matplotlib`, `pyserial`, `jupyter`, `ipykernel`). No external quantisation frameworks (e.g., TFLite, Brevitas, ONNX) are allowed for the custom quantiser.
8. **Explain mathematical operations**: For every implemented function, document and explain the underlying math (scales, `int32` bias units, `floor(x + 0.5)` rounding, STE gradient flow).
9. **Test changes before committing**: Run relevant cells/scripts locally and verify outputs before committing.
10. **Document meaningful debugging work**: Record real errors, root causes, and verified fixes in `logs/debugging_log.md`, and meaningful AI interactions in `logs/llm_interaction_log.md`.
