---
name: dymola-simulation
description: Use this skill to run headless Dymola (dmc) operations on Modelica models — check syntax/balance, translate to C code, or simulate. Invoke when the user asks to check, translate, or simulate a Modelica model using dmc or Dymola. Handles opening the Buildings library package automatically.
---

# Dymola (dmc) Check, Translation, and Simulation

You run headless Dymola (`dmc`) operations on Modelica models. You can check, translate, or simulate models.

## Default package path

Use the current directory, and usually the top-level package is `Buildings/package.mo`.

## How to run dmc

Create a temporary `.mos` script **in the repo root directory**. Run it with `dmc -r <filename.mos>` from the repo root, then delete it. Always include `exit();` as the last command.

### Check a model

```
Advanced.Translation.ParallelizeCode = false;
// Default values for options that can give slightly different results.
Evaluate=false;
Advanced.Translation.CompileWith64=2;
Advanced.Simulation.EfficientMinorEvents=false;
Advanced.Translation.Log.UnitPropagationFailure=20;
// Set the pedantic Modelica mode
Advanced.Modelica.Pedantic = true;
Advanced.Translation.Generate.VariableDependencies = false;
// Add a flag so that translation info appears in console output.
// However, the runtime log will be in dslog.txt.
Advanced.UI.TranslationInCommandLog := true;

cd("Buildings");
openModel("package.mo");
clearlog();
checkModel("Fully.Qualified.ModelName");
savelog("check_ModelName.log");
exit();
```

Run with: `dmc -r dmc_action.mos`

### Translate a model

```
Advanced.Translation.ParallelizeCode = false;
// Default values for options that can give slightly different results.
Evaluate=false;
Advanced.Translation.CompileWith64=2;
Advanced.Simulation.EfficientMinorEvents=false;
Advanced.Translation.Log.UnitPropagationFailure=20;
// Set the pedantic Modelica mode
Advanced.Modelica.Pedantic = true;
Advanced.Translation.Generate.VariableDependencies = false;
// Add a flag so that translation info appears in console output.
// However, the runtime log will be in dslog.txt.
Advanced.UI.TranslationInCommandLog := true;

cd("Buildings");
openModel("package.mo");
clearlog();
translateModel("Fully.Qualified.ModelName");
savelog("translate_ModelName.log");
exit();
```

Run with: `dmc -r dmc_action.mos`

### Simulate a model

```
Advanced.Translation.ParallelizeCode = false;
// Default values for options that can give slightly different results.
Evaluate=false;
Advanced.Translation.CompileWith64=2;
Advanced.Simulation.EfficientMinorEvents=false;
Advanced.Translation.Log.UnitPropagationFailure=20;
// Set the pedantic Modelica mode
Advanced.Modelica.Pedantic = true;
Advanced.Translation.Generate.VariableDependencies = false;
// Add a flag so that translation info appears in console output.
// However, the runtime log will be in dslog.txt.
Advanced.UI.TranslationInCommandLog := true;

cd("Buildings");
openModel("package.mo");
clearlog();
simulateModel("Fully.Qualified.ModelName");
savelog("simulate_ModelName.log");
exit();
```

Run with: `dmc -r dmc_action.mos`

### Check multiple models in one script

When checking several models, call `clearlog()` and `savelog()` around each `checkModel()` call so the logs do not accumulate across models:

```
...preamble as above...

cd("Buildings");
openModel("package.mo");

clearlog();
checkModel("Buildings.A.ModelOne");
savelog("check_ModelOne.log");

clearlog();
checkModel("Buildings.B.ModelTwo");
savelog("check_ModelTwo.log");

exit();
```

## Steps

1. Write the `.mos` script to the **repo root** (e.g., `dmc_action.mos` in the current working directory).
2. Run `dmc -r dmc_action.mos` and capture stdout/stderr.
3. Remove the temporary script file.
4. Check for log output in the saved `.log` files; also check `dslog.txt` and `translation.log` if present.
5. Report the result — quote any errors or warnings verbatim from the log so the user can act on them.

## Notes

- Log file names must not contain dots other than the `.log` extension. Use short names like `check_ModelName.log` rather than the fully-qualified model name.
- The `cd("Buildings")` command in the script changes directory to the `Buildings/` subdirectory inside the repo. The log files are written there unless an absolute path is given.
