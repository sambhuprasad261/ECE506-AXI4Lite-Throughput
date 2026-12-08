# JasperGold XPROP

X propagation. Checks the selected DUT for X propagation and collects available precondition witnesses.

Run from the project root.

```bash
bash JasperGold/Scripts/run.sh XPROP both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `JasperGold/XPROP/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
