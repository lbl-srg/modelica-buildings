---
name: modelica-formatting
description: Use this skill whenever the user wants to create, revise or format a Modelica (.mo) file. This skill provides guidelines for properly formatting Modelica files to ensure consistency, readability, and adherence to Modelica coding standards.
---

# Skill: Formatting Modelica (.mo) Files

## Overview
This skill provides guidelines for properly formatting Modelica (.mo) files to ensure consistency, readability, and adherence to Modelica coding standards.

## File Structure

### Within Declaration
- **Format**: `within PackageName.SubPackage;`
- **Details**: First line of the file.

### Model Declaration
- **Format**: `model ModelName "Description"`
- **Details**: "Description" must be a one-line summary of the model's purpose and functionality.

### Extends Clauses
- **Format**: `extends IconPackage.IconName;`
- **Details**: Models in the directory `Examples` or `Validation` must extend `Modelica.Icons.Example`.

### Declaration Order Within a Section
List the `public` section first, then the `protected` section.
Within each access section, declare items in this order:

1. constants
2. parameters
3. final parameters
4. inputs
5. outputs
6. heatPort and fluidPort connectors
7. component instances

**Example** (public section of a model):
```modelica
  parameter Modelica.Units.SI.MassFlowRate m_flow_nominal
    "Design mass flow rate";

  Modelica.Blocks.Interfaces.RealInput u
    "Control input";

  Modelica.Blocks.Interfaces.RealOutput y
    "Output signal";

  Buildings.Fluid.Movers.SpeedControlled_y fan(...)
    "Fan";
```

## Component Declarations

### Parameters
- **Guardrails**: Do NOT remove any parameter assignment. Do not change the value of paramters.
- **Indentation**: Use 2 white spaces for indentation.
- **Alignment**: If multiple attributes or parameter bindings are present, align them vertically for better readability.
- **Example**:
```modelica
parameter Modelica.Units.SI.PressureDifference dp(
  displayUnit="Pa") = 101325
  "Description of parameter";

  parameter Data.Generic datVal(
    y={0,0.1667,0.3333,0.5,0.6667,1},
    phi={0, 0.19, 0.35, 0.45, 0.5, 0.65}/0.65) "Valve characteristics"
    annotation(Placement(transformation(extent={{60,60},{80,80}})));
```
- **Arrays**: Add one white space after a comma in both parameter bindings and array type declarations. Align the columns, such as in
```modelica
  parameter Real yPumRamp[:,:]=[
    3600, 0;
    7200, m_flow_nominal]
    "Control schedule, pump off for one hour, then ramping up for 1 hour, then full speed";
```

### Component Instances
- **Format**:
```modelica
ComponentType instanceName(
  parameter1=value1,
  parameter2=value2)
  "Component description"
  annotation(Placement(transformation(extent={{x1,y1},{x2,y2}})));
```
- **Details**: Add parameter assignments as described in Parameters above, and place the component description on a new line for better readability.

### Indentation Rules
- **Component parameters**: 2 white spaces
- **Component descriptions**: 2 white spaces
- **Annotations**: 2 white spaces

## Equation Section

### Connect Statements
- **Format**: `connect` must be on a new line, no white spaces. No space after the dot `.` that separates instance names.
- **Line breaking**: Put annotation on one separate line, two white spaces indented.
- **Example**:
```modelica
connect(component1.port_a, component2.port_b)
  annotation(Line(points={{x1,y1},{x2,y2}}, color={0,127,255}));
```

Avoid in the `equation` section to mix `connect` statement with declarations of equations. An example to avoid is
```modelica
 Real x "x value";
equation
 x = 2*y;
connect(component1.port_a, component2.port_b)
  annotation(Line(points={{x1,y1},{x2,y2}}, color={0,127,255}));
```
Instead, use
```modelica
 Real x=2*y "x value";
equation
connect(component1.port_a, component2.port_b)
  annotation(Line(points={{x1,y1},{x2,y2}}, color={0,127,255}));
```

## Annotations

### Experiment Annotation
- **Format**: Format as below.
- **Example**:
```modelica
annotation(
  experiment(
    StopTime=10800,
    Tolerance=1e-06),
  __Dymola_Commands(file="modelica://PackageName/Resources/Scripts/Dymola/Path/ModelName.mos"
    "Simulate and plot")
);
```

### Placement Annotations
- The annotation with `info` section must be at the end of the file (before `end modelName;`).
- The order is
  1. Diagram
  2. Icon
  3. defaultComponentName (if present)
  4. Documentation
     1. info
     2. revision

## Spacing and Whitespace

### Blank Lines
- Between component declarations: one line
- Before equation section: one line
- Before annotations: one line

### Line Length
- Maximum line length: Try to keep lines under 100 characters for better readability.
- When to break lines: Ideally after around 80 characters, but break at logical points such as after parameters or before annotations.

## Documentation

### General Guidelines

- Format variables in the description using `<code>variable_name</code>`.
- For links to Modelica classes, use the format: `<a href="modelica://PackageName.ClassName">ClassName</a>`. Always state the full path to the class, even if it is in the same package.
- Use skill /scientific-style skill if present.

### Component Descriptions
- **Format**: String after component parameters
- **Details**: One line, no period at end.

### Documentation Annotation
- Start with one to two high level sentences. Then new paragraph(s) with details.
- Avoid stating actual numerical parameter values unless really needed for context. Boolean values (`true` and `false`) are OK to use.

### Revision Annotation
- **Format**: Use the following format for revision history:
```html
[Month] [DD], [YYYY], by [author]:<br/>
[Short description].<br/>
This is for <a href="[link_to_issue]">#[issue_number]</a>.
```

- Do not include the words "Fixed physics bug:"


## Common Patterns

### Package Files
- **package.order structure**: Generate with
  `python -c "import buildingspy.development.refactor as r; r.write_package_order('.', recursive=True)`

### Validation/Example Models
- Must extend: `Modelica.Icons.Example`
- Icon size must by `Icon(coordinateSystem(extent={{-100, -100}, {100, 100}}))`

## Best Practices

### Consistency
- Use /scientific-style skill if present.
- Use American English

### Readability
- Short, clear statements. Active voice.


## Examples

### Complete Example: Simple Model
```modelica
within PackageName.Examples;
model SimpleExample "Description of example"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.Mass m_start = 100.0
    "Initial mass";

  ComponentType comp1(
    param1=value1,
    param2=value2)
    "First component"
    annotation(Placement(transformation(extent={{-40,-10},{-20,10}})));

equation
  // Add equations here

  annotation(
    experiment(
      StopTime=3600,
      Tolerance=1e-06),
    __Dymola_Commands(file="modelica://PackageName/Resources/Scripts/Dymola/Examples/SimpleExample.mos"
      "Simulate and plot"),
    Diagram(...
      ),
    Icon(...
      ),
    Documentation(
      info="
<html>
Info text...
</html>",
      revisions="
<html>
[Month] [DD], [YYYY], by [author]:<br/>
[Short description].<br/>
This is for
<a href=\"https://github.com/Buildings/modelica-Buildings/issues/[issue_number]\">Buildings, #[issue_number]</a>.
</html>"
    ));
end SimpleExample;
```
In the `SimpleExample`, if the issue is from the `Buildings` libray (or any other library, say with name `ABC`),
`<a href=\"https:[link_to_issues]/[issue_number]\">ABC, #[issue_number]</a>.`

### Complete Example: Package File
```modelica
within PackageName;
package SubPackage "Description of package"
  extends Modelica.Icons.Package;

annotation(
  Documentation(
    info="
<html>
<p>
Package description goes here.
</p>
</html>
"));
end SubPackage;
```

## Checklist for Formatting .mo Files

- [ ] Check within statement is correct
- [ ] Verify model/package declaration formatting
- [ ] Ensure consistent indentation (2 spaces)
- [ ] Align component parameters properly
- [ ] Place component descriptions on separate lines
- [ ] Format connect statements consistently
- [ ] Include proper experiment annotations
- [ ] Add __Dymola_Commands for example/validation models
- [ ] Verify blank line usage is consistent
- [ ] Check that line lengths are reasonable
- [ ] Ensure annotations are properly formatted
- [ ] Verify declaration order within each section: constants, parameters, final parameters, inputs, outputs, heatPort/fluidPort, instances (public section before protected)
- [ ] Verify package.order is correctly sorted (if applicable), running
      python -c "import buildingspy.development.refactor as r; r.write_package_order('.', recursive=True)"

## References
- https://simulationresearch.lbl.gov/modelica/userGuide/development.html
