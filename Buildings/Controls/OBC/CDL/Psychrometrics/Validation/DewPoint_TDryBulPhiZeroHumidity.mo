within Buildings.Controls.OBC.CDL.Psychrometrics.Validation;
model DewPoint_TDryBulPhiZeroHumidity
  "Validation model for DewPoint_TDryBulPhi at zero relative humidity"
  Buildings.Controls.OBC.CDL.Psychrometrics.DewPoint_TDryBulPhi dewZerPhi
    "Dew point temperature for relative humidity ramping from 0 to 0.1"
    annotation (Placement(transformation(extent={{20,30},{40,50}})));
  Buildings.Controls.OBC.CDL.Psychrometrics.DewPoint_TDryBulPhi dewConZer
    "Dew point temperature for constant zero relative humidity"
    annotation (Placement(transformation(extent={{20,-50},{40,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TDryBul1(
    final k=293.15)
    "Constant dry bulb temperature of 20 degC"
    annotation (Placement(transformation(extent={{-60,60},{-40,80}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Ramp phiRam(
    final duration=1,
    final height=0.1,
    final offset=0.0)
    "Relative humidity ramping from 0 to 0.1"
    annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Ramp TDryBul2(
    final duration=1,
    final height=40,
    final offset=273.15)
    "Dry bulb temperature ramping from 0 degC to 40 degC"
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant phiZer(
    final k=0.0)
    "Zero relative humidity"
    annotation (Placement(transformation(extent={{-60,-80},{-40,-60}})));

equation
  connect(TDryBul1.y, dewZerPhi.TDryBul)
    annotation (Line(points={{-38,70},{0,70},{0,46},{18,46}}, color={0,0,127}));
  connect(phiRam.y, dewZerPhi.phi)
    annotation (Line(points={{-38,20},{0,20},{0,34},{18,34}}, color={0,0,127}));
  connect(TDryBul2.y, dewConZer.TDryBul)
    annotation (Line(points={{-38,-20},{0,-20},{0,-34},{18,-34}}, color={0,0,127}));
  connect(phiZer.y, dewConZer.phi)
    annotation (Line(points={{-38,-70},{0,-70},{0,-46},{18,-46}}, color={0,0,127}));
  annotation (
    experiment(
      StopTime=1.0,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Psychrometrics/Validation/DewPoint_TDryBulPhiZeroHumidity.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Psychrometrics.DewPoint_TDryBulPhi\">
Buildings.Controls.OBC.CDL.Psychrometrics.DewPoint_TDryBulPhi</a>
at zero relative humidity (<code>phi = 0</code>).
</p>
<ul>
<li>
<code>dewZerPhi</code> ramps <code>phi</code> from <code>0</code> to <code>0.1</code>
at constant dry-bulb temperature <i>293.15</i> K, verifying that
<code>TDewPoi</code> remains finite, smooth, and above its lower bound
<code>100</code> K at <code>phi = 0</code> without a <code>log(0)</code> domain error.
</li>
<li>
<code>dewConZer</code> holds <code>phi = 0</code> across dry-bulb temperatures
from <i>273.15</i> K to <i>313.15</i> K.
</li>
</ul>
</html>",
      revisions="<html>
<ul>
<li>
December 18, 2026, by Jianjun Hu:<br/>
First implementation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4960\">Buildings, #4960</a>.
</li>
</ul>
</html>"),
    Icon(
      graphics={
        Ellipse(
          lineColor={75,138,73},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          extent={{-100,-100},{100,100}}),
        Polygon(
          lineColor={0,0,255},
          fillColor={75,138,73},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid,
          points={{-36,60},{64,0},{-36,-60},{-36,60}})}));
end DewPoint_TDryBulPhiZeroHumidity;
