# JasperGold CDC

Clock and reset domain checks. Checks the AXI clock and reset setup and exports domains, pairs, and violations as CSV. Review reset-domain issues separately from clock crossing counts.

Run from the project root.

```bash
bash JasperGold/Scripts/run.sh CDC both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `JasperGold/CDC/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
