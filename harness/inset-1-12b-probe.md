# INSET-1 §4 case 12b — temporary probe (not in the locked suite)

Measured 19/12/2026 on main edb3eda (Flutter on Paul's PC, same harness
as the locked tests: FakeViewPadding top 24, ts 1.0, real theme, every
shell row of Settings wired), landscape 856x384, bottom 0.

- Right inset 48 (safe right 808): every ListTile rect is 0..856 — the
  tile background crosses the inset by 48dp. The controls do not:
  Switch 748..808 (right edge exactly on the safe edge), Radios 16..64.
- Left inset 48 (safe left 48): tiles 0..856 again (background crosses
  by 48dp); Radios 48..96 (left edge exactly on the safe edge),
  Switch 772..832.

So the SDK does not add side padding to the sliver, but ListTile itself
reads MediaQuery.padding for its content: no Settings control is covered
in landscape, only the tile background runs edge to edge. Input for audit
C9; not a stop gate of INSET-1, and Settings is not touched by this step.
