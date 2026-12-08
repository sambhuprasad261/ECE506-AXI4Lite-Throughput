# VC Formal COV

Formal code reachability. Reports line and condition reachability for the selected RTL. Record which targets are covered or uncoverable under the app setup.

Run from the project root.

```bash
bash VC_Formal/Scripts/run.sh COV both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `VC_Formal/COV/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
