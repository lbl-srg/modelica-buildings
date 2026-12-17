---
name: modelica-backward-compatibility
description: Use this skill to decide what Modelica changes are backward compatible.
---

# Skill: Modelica backward compatibility

## Overview

This skill provides instructions on how to determine whether a change in a Modelica model is backward compatible. It is important to ensure that changes do not break existing models or simulations.

## 1. Understanding Backward Compatibility

Backward compatibility in Modelica means that a model or library can be updated without requiring changes to existing models that depend on it. This includes ensuring that:
- The `public` interface of classes (e.g., constants, parameters, variables, and functions) remains unchanged.
  You can get interfaces of classes using
  ```bash
  TARGET_LIBRARY="Buildings/package.mo" TARGET_CLASS="Buildings.Controls.OBC.CDL.Reals.PID" omc scripts/getClassInterface.mos
  ```
  where `TARGET_LIBRARY` is the path to the Modelica library and `TARGET_CLASS` is the fully qualified name of the class you want to check.
- No class is removed or renamed.
- The behavior of existing classes remains consistent after the update (apart from bug fixes that can cause changes in simulation results).
- Changes to the internal implementation of classes do not affect the external behavior of models that use them.

## 2. Checking for Backward Compatibility

To check for backward compatibility, follow these steps:
1. **Review the Change Log**: Check the change log of the Modelica library or model to identify any changes that may affect backward compatibility.
2. **Compare Interfaces**: Use tools or scripts to compare the public interfaces of the old and new versions of the classes. Look for any changes in the names, types, or number of public variables, parameters, and functions.
3. **Check for Removed or Renamed Classes**: Ensure that no classes have been removed or renamed, as this would break existing models that depend on them.

