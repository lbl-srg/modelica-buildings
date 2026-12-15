within Buildings.Electrical.Transmission.Functions.Validation;
model SelectCable_low
  "Validation model for the function that selects the cable"
  extends Modelica.Icons.Example;

  parameter Modelica.Units.SI.Voltage V_nominal=480 "Rated voltage";

  parameter Modelica.Units.SI.Power[:] P_nominal=I_nominal*V_nominal/
      safety_factor "Rated power";
  parameter Modelica.Units.SI.Current[:] I_nominal={65,95,110,130,170,220,230}
       .- 10 "Nominal current";

  parameter Real safety_factor = 1.2 "Safety factor";

  parameter Buildings.Electrical.Transmission.LowVoltageCables.Generic[:] cab = Buildings.Electrical.Transmission.Functions.selectCable_low(
    P_nominal = P_nominal,
    V_nominal = V_nominal)
    "Selected copper cable";

  parameter Modelica.Units.SI.Current[:] I_nominal_Al={59, 73, 90, 110, 140, 146, 170, 197, 227}
    .- 5 "Nominal current for aluminum cables";

  parameter Modelica.Units.SI.Power[:] P_nominal_Al=I_nominal_Al*V_nominal/
    safety_factor "Rated power for aluminum cables";

  parameter Buildings.Electrical.Transmission.LowVoltageCables.Generic[:] cabAl =
    Buildings.Electrical.Transmission.Functions.selectCable_low(
      P_nominal = P_nominal_Al,
      V_nominal = V_nominal,
      material = fill(Buildings.Electrical.Transmission.Types.Material.Al, size(P_nominal_Al, 1)))
    "Selected aluminum cable";

annotation (
experiment(Tolerance=1e-6, StopTime=1.0),
  __Dymola_Commands(
file="modelica://Buildings/Resources/Scripts/Dymola/Electrical/Transmission/Functions/Validation/SelectCable_low.mos"
"Simulate and plot"),
Documentation(info="<html>
<p>
This model validates
<a href=\"modelica://Buildings.Electrical.Transmission.Functions.selectCable_low\">
Buildings.Electrical.Transmission.Functions.selectCable_low</a>
for copper and aluminum cables across a range of currents.
</p>
</html>", revisions="<html>
<ul>
<li>
December 5, 2026, by Michael Wetter:<br/>
Added validation of low-voltage aluminum cable selection.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4889\">Buildings, #4889</a>.
</li>
<li>
August 25, 2020, by Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"));
end SelectCable_low;