within Buildings.Controls.OBC.CDL.Reals.Validation;
model DerivativeZeroTimeConstant
  "Validation model for Derivative initialization with zero or near-zero time constant T"
  Buildings.Controls.OBC.CDL.Reals.Derivative derZerT(
    final y_start=5.0)
    "Derivative block initialized with T = 0 and y_start = 5"
    annotation (Placement(transformation(extent={{30,30},{50,50}})));
  Buildings.Controls.OBC.CDL.Reals.Derivative derSmaT(
    final y_start=-3.0)
    "Derivative block initialized with T = 1e-16 and y_start = -3"
    annotation (Placement(transformation(extent={{30,-50},{50,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Ramp ram(
    final duration=1.0,
    final height=2.0,
    final offset=1.0)
    "Linear ramp input with slope 2"
    annotation (Placement(transformation(extent={{-50,30},{-30,50}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant k1(
    final k=1.0)
    "Unit gain"
    annotation (Placement(transformation(extent={{-50,70},{-30,90}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant T0(
    final k=0.0)
    "Zero time constant"
    annotation (Placement(transformation(extent={{-50,-10},{-30,10}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant k2(
    final k=2.0)
    "Gain of 2"
    annotation (Placement(transformation(extent={{-50,-50},{-30,-30}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TSma(
    final k=1e-16)
    "Sub-epsilon time constant"
    annotation (Placement(transformation(extent={{-50,-90},{-30,-70}})));

equation
  connect(ram.y, derZerT.u)
    annotation (Line(points={{-28,40},{28,40}}, color={0,0,127}));
  connect(k1.y, derZerT.k)
    annotation (Line(points={{-28,80},{0,80},{0,48},{28,48}}, color={0,0,127}));
  connect(T0.y, derZerT.T)
    annotation (Line(points={{-28,0},{10,0},{10,44},{28,44}}, color={0,0,127}));
  connect(ram.y, derSmaT.u)
    annotation (Line(points={{-28,40},{0,40},{0,-40},{28,-40}},     color={0,0,127}));
  connect(k2.y, derSmaT.k)
    annotation (Line(points={{-28,-40},{-10,-40},{-10,-32},{28,-32}},
                                                                  color={0,0,127}));
  connect(TSma.y, derSmaT.T)
    annotation (Line(points={{-28,-80},{10,-80},{10,-36},{28,-36}}, color={0,0,127}));
  annotation (
    experiment(
      StopTime=1.0,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Reals/Validation/DerivativeZeroTimeConstant.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Reals.Derivative\">
Buildings.Controls.OBC.CDL.Reals.Derivative</a>
when the time-constant input <code>T</code> is smaller than
<code>100 * Constants.eps</code> at initialization.
</p>
<ul>
<li>
<code>derZerT</code> uses <code>T = 0</code> and <code>y_start = 5</code>.
Its initial output <code>y(0)</code> must equal <code>5.0</code>.
</li>
<li>
<code>derSmaT</code> uses <code>T = 1e-16</code> and <code>y_start = -3</code>.
Its initial output <code>y(0)</code> must equal <code>-3.0</code>.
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
end DerivativeZeroTimeConstant;
