within Buildings.Fluid.HeatPumps.Data.EquationFitReversible.BaseClasses;
record HeatingCoolingData "Record for performance data that are used for heating and cooling separately"
  parameter Modelica.Units.SI.HeatFlowRate Q_flow
   "Nominal capacity"
    annotation (Dialog(group="Nominal conditions at load heat exchanger side"));
  parameter Modelica.Units.SI.Power P
  "Nominal compressor power"
    annotation (Dialog(group="Nominal conditions at load heat exchanger side"));
  parameter Modelica.Units.SI.MassFlowRate mLoa_flow
   "Nominal mass flow rate at load heat exchanger side";
  parameter Modelica.Units.SI.MassFlowRate mSou_flow
   "Nominal mass flow rate at source heat exchanger side";
  parameter Real coeQ[5]
   "Load ratio coefficients"
    annotation (Dialog(group="Performance coefficients"));
  parameter Real coeP[5]
   "Power ratio coefficients"
    annotation (Dialog(group="Electrical power performance coefficients"));
  parameter Modelica.Units.SI.Temperature TRefLoa = 283.15
   "Reference temperature used to normalize the load heat exchanger inlet water temperature"
    annotation (Dialog(group="Reference conditions"));
  parameter Modelica.Units.SI.Temperature TRefSou = 283.15
   "Reference temperature used to normalize the source heat exchanger inlet water temperature"
    annotation (Dialog(group="Reference conditions"));
  annotation (
     defaultComponentPrefixes="parameter",
     Documentation(info="<html>
<p>
Performance data for the heating or cooling mode of the reverse heat pump
<a href=\"modelica://Buildings.Fluid.HeatPumps.EquationFitReversible\">
Buildings.Fluid.HeatPumps.EquationFitReversible</a>.
</p>
<p>
The parameters <code>TRefLoa</code> and <code>TRefSou</code> must match the reference
temperatures used to normalize the absolute inlet temperatures when fitting the coefficients
<code>coeQ</code> and <code>coeP</code>.
In the formulation of Tang (2005) and EnergyPlus, both reference temperatures equal
<i>283.15</i>&nbsp;K (<i>10</i>&nbsp;&deg;C).
They must not be set to the catalog rated inlet temperatures unless <code>coeQ</code>
and <code>coeP</code> were specifically regressed using those temperatures.
</p>
<h4>References</h4>
<p>
C. Tang.
<i>
Equation fit based models of water source heat pumps.
</i>
Master Thesis. Oklahoma State University, Oklahoma, USA. 2005.
</p>
</html>",
revisions="<html>
<ul>
<li>
November 25, 2026, by Michael Wetter:<br/>
Added default value of <i>283.15</i>&nbsp;K to <code>TRefLoa</code> and <code>TRefSou</code>,
and clarified their meaning in the documentation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
May 16, 2022, by Michael Wetter:<br/>
First implementation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/3009\">issue 3009</a>.
</li>
</ul>
</html>"));
end HeatingCoolingData;