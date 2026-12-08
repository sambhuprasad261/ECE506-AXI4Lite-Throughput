# JasperGold SEC

Sequential equivalence checking. Compares the separately analyzed implementations of the DUT and its cycle-accurate reference model. Check matched inputs and outputs before interpreting the property status.

Run from the project root.

```bash
bash JasperGold/Scripts/run.sh SEC both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `JasperGold/SEC/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
