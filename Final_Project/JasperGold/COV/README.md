# JasperGold COV

Formal coverage. Measures cone of influence, stimuli, proof, and bound. Review the coverage GUI and the exported property summary.

Run from the project root.

```bash
bash JasperGold/Scripts/run.sh COV both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `JasperGold/COV/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
