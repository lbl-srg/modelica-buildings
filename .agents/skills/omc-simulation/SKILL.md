---
name: omc-simulation
description: Use this skill to simulate a Modelica model using OpenModelica (omc), read output variables from the result file, and analyze the memory usage and simulation time of the model.
---

# Skill: OpenModelica (omc) Simulation and Analysis

## Overview
This skill provides instructions on how to use the OpenModelica Compiler (`omc`) to compile and simulate a Modelica model, extract and read output variables from the result `.mat` file, and analyze both the simulation time and the memory usage.

## 0. Using the OpenModelica (OMEdit) MCP Server

First, prefer using the `openmodelica` MCP server (configured at `http://localhost:3000/mcp` in `~/.gemini/config/mcp_config.json`).

### Key Behaviors and Workflow
1. **In-Memory Class State**: The MCP server is hosted by OMEdit and operates on classes loaded in OMEdit's memory. It does **not** automatically detect new or externally edited `.mo` files on disk.
2. **Checking Loaded Libraries**: Call `getClassNames` to verify that the required top-level library (e.g., `Buildings`, `Modelica`) is loaded in OMEdit.
3. **Syncing New or Modified `.mo` Files into OMEdit**:
   - **New class created on disk**: Call `createClass` (with the fully qualified `className` and `specialization`), then call `setSourceCode` with the full `.mo` file content (including the `within ...;` clause).
   - **Existing class edited on disk**: Call `setSourceCode` with the updated `.mo` file content so OMEdit reloads it in memory.
   - **Formatting preservation**: Because OMEdit's `setSourceCode` may reformat code on disk if saved, keep a copy of the formatted `.mo` file content and restore it on disk if necessary.
4. **Checking and Simulating**:
   - Call `checkModel` to verify equation/variable counts and check for translation errors.
   - Call `simulate` to run the simulation using the model's `experiment(...)` annotation settings.
   - Use `getSimulationResultVariables` and `resimulate` to inspect or tune parameters without recompiling.
5. **When to Fall Back to CLI `omc` (Sections 1–4)**:
   - Use the CLI `omc` workflow below if OMEdit is not running, if the required library is not loaded in OMEdit, or when measuring peak memory usage (`/usr/bin/time -v`).

## 1. Simulating a Model
To simulate a Modelica model using OpenModelica, create a `.mos` script and run it with the `omc` command.

**Format of the `.mos` script (e.g., `run.mos`):**
```modelica
loadModel(Modelica);
loadFile("YourModel.mo");
simulate(YourModelName);
// Alternatively, use buildModel(YourModelName); to only compile the model for custom execution.
```

**Running the script:**
```bash
omc run.mos
```
If you use `simulate`, `omc` will compile and execute the model automatically. The results will be stored in a file named `YourModelName_res.mat` in the current working directory.

## 2. Reading Output Variables
After a successful simulation, the results are stored in a `.mat` file. To read output variables in Python, use the `buildingspy` library. OpenModelica's v4 `.mat` output is compatible with the "dymola" format reader.

**Example Python script:**
```python
import os
from buildingspy.io.outputfile import Reader

result_file = "YourModelName_res.mat"
if os.path.exists(result_file):
    r = Reader(result_file, "dymola")

    # List all available variables
    print("Available variables:", r.varNames())

    # Read a specific variable (returns a tuple of time and values)
    time_array, values_array = r.values("variableName")
    print(f"Time: {time_array}")
    print(f"Values: {values_array}")
else:
    print(f"Result file {result_file} not found.")
```

## 3. Analyzing Memory Use
On Linux or macOS, to accurately analyze the memory usage of the simulation process, you should compile the model first, and then execute the compiled binary using `/usr/bin/time -v`.

**Step 1:** Create a `.mos` script to build the model without running it automatically:
```modelica
loadModel(Buildings); // Set to top-level library
loadFile("YourModel.mo");
buildModel(YourModelName);
```

**Step 2:** Compile the model:
```bash
omc build.mos
```
This produces an executable named `YourModelName`.

**Step 3:** Run the executable with the `time` command to measure memory:
```bash
/usr/bin/time -v ./YourModelName
```

**Step 4:** Extract the memory usage from the output. Look for the following line in the terminal output:
`Maximum resident set size (kbytes): <value>`
This value represents the peak memory used during the simulation in kilobytes.

## 4. Analyzing Simulation Time
Simulation time can be analyzed in three main ways depending on your needs:

### Method A: From the `simulate()` Output
If you use the `simulate(YourModelName)` command in a `.mos` script, OpenModelica automatically prints simulation time statistics as part of the `SimulationResult` record. Look for:
- `timeCompile`: Time spent compiling the C-code.
- `timeSimulation`: Time spent executing the simulation.
- `timeTotal`: Total execution time of the script.

### Method B: From the Executable with `/usr/bin/time -v`
If you used `buildModel` and ran the binary directly (as shown in Section 3), the `/usr/bin/time -v` output provides precise timing details for the simulation phase alone:
- `Elapsed (wall clock) time (h:mm:ss or m:ss)`
- `User time (seconds)`
- `System time (seconds)`

### Method C: Reading CPU Time from Results
You can also read the internal integration CPU time directly from the `.mat` result file:
```python
from buildingspy.io.outputfile import Reader
r = Reader("YourModelName_res.mat", "dymola")
if "$cpuTime" in r.varNames():
    t, cpu_time = r.values("$cpuTime")
    print(f"Total CPU time from solver: {max(cpu_time)} seconds")
```

## Best Practices
- **Clean up:** Always remove the generated C files, binaries, and `.xml` files after simulation to keep the workspace clean (e.g., `rm -f YourModelName YourModelName.makefile YourModelName_*.c YourModelName_*.h`).
- **Error Handling:** Always check the `messages` field in the `SimulationResult` or the standard error of `omc` to ensure the compilation and simulation succeeded before attempting to read the results.
- **Dependencies:** If the model depends on the Buildings or other libraries, ensure you include the correct `loadModel(Buildings);` or `loadFile("Path/To/Library/package.mo");` commands before building.
