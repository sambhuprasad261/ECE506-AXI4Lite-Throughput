# VC Formal FXP

Formal X propagation. Checks internal X sources and idle request payload injection. Review the sensitivity of active interface controls and valid response payloads.

Run from the project root.

```bash
bash VC_Formal/Scripts/run.sh FXP both
```

Use `baseline` or `buffered` for one variant. Set `FORMAL_GUI=1` to open the tool GUI. This app uses [Scripts/run.tcl](Scripts/run.tcl) and saves each run in `VC_Formal/FXP/Results/<variant>/<run>/`. See the [run guide](../../Docs/Run_Guide.md) for output names and review steps.
