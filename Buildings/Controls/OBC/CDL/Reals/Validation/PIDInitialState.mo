within Buildings.Controls.OBC.CDL.Reals.Validation;
model PIDInitialState
  "Test model for LimPID controller with initial state specified"
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant ySet(
    k=0.75)
    "Set point"
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yMea(
    k=0.5)
    "Measured value"
    annotation (Placement(transformation(extent={{-40,0},{-20,20}})));
  Buildings.Controls.OBC.CDL.Reals.PID limPID(
    controllerType=Buildings.Controls.OBC.CDL.Types.SimpleController.PID,
    k=3,
    xi_start=0.25)
    "PID controller"
    annotation (Placement(transformation(extent={{20,20},{40,40}})));
  Buildings.Controls.OBC.CDL.Reals.PID limPI(
    controllerType=Buildings.Controls.OBC.CDL.Types.SimpleController.PI,
    k=3,
    xi_start=0.25)
    "PI controller"
    annotation (Placement(transformation(extent={{20,-40},{40,-20}})));

equation
  connect(ySet.y,limPID.u_s)
    annotation (Line(points={{-18,40},{0,40},{0,30},{18,30}},color={0,0,127}));
  connect(ySet.y,limPI.u_s)
    annotation (Line(points={{-18,40},{0,40},{0,-30},{18,-30}},color={0,0,127}));
  connect(yMea.y,limPID.u_m)
    annotation (Line(points={{-18,10},{30,10},{30,18}},color={0,0,127}));
  connect(yMea.y,limPI.u_m)
    annotation (Line(points={{-18,10},{-4,10},{-4,-50},{30,-50},{30,-42}},color={0,0,127}));
  annotation (
    experiment(
      StopTime=1,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/CDL/Reals/Validation/PIDInitialState.mos" "Simulate and plot"),
    Documentation(
      info="<html>
<p>
Validation test for the block
<a href=\"modelica://Buildings.Controls.OBC.CDL.Reals.PID\">
Buildings.Controls.OBC.CDL.Reals.PID</a>.
</p>
<p>
This model validates setting the initial state of the controller to a specified value.
</p>
<p>
The model sets the initial values <code>xi_start=0.25</code>
of the integrator for both instances of the controller.
For the instance <code>limPID</code>, the initial derivative output uses its
default value <code>yd_start=0</code>.
With constant set point <i>u<sub>s</sub> = 0.75</i> and measurement
<i>u<sub>m</sub> = 0.5</i>, the derivative block receives the input
<i>u = 0.25</i> and initializes its internal state to
<i>x(t<sub>0</sub>) = u(t<sub>0</sub>) - T y<sub>d,start</sub> / k<sub>d</sub> = 0.25</i>.
Therefore, the derivative block starts at steady state with
<i>dx(t)/dt = (u - x)/T = 0</i> and zero derivative output.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Updated documentation to reflect <code>yd_start</code> and the derivative block initialization in <code>limPID</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
April 8, 2020, by Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"),
    Icon(
      coordinateSystem(
        extent={{-100,-100},{100,100}}),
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
          points={{-36,60},{64,0},{-36,-60},{-36,60}})}),
    Diagram(
      coordinateSystem(
        extent={{-100,-100},{100,100}})));
end PIDInitialState;
