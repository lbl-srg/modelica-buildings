within Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses;
model MoverGroup_SpeedControlled_y
  "Group of identical fans or pumps in parallel with normalized speed y as input signal"
  extends Buildings.Fluid.Humidifiers.EvaporativeCoolers.BaseClasses.PartialFlowMachine(
    final preVar=Buildings.Fluid.Movers.BaseClasses.Types.PrescribedVariable.Speed,
    final nominalValuesDefineDefaultPressureCurve=false,
    final computePowerUsingSimilarityLaws=true,
    final stageInputs(each final unit="1") = per.speeds,
    final constInput(final unit="1") = per.constantSpeed,
    motSpe(
      final y_start=y_start,
      u(final unit="1"),
      y(final unit="1")),
    eff(r_N(start=y_start)));

  parameter Real y_start(min=0, max=1, unit="1")=0 "Initial value of speed"
    annotation(Dialog(tab="Dynamics", group="Motor speed", enable=use_riseTime));

  Modelica.Blocks.Interfaces.RealInput y(
    unit="1")
 if inputType == Buildings.Fluid.Types.InputType.Continuous
    "Constant normalized rotational speed"
    annotation (Placement(transformation(
        extent={{-20,-20},{20,20}},
        rotation=-90,
        origin={0,120}), iconTransformation(
        extent={{-20,-20},{20,20}},
        rotation=-90,
        origin={0,120})));

protected
  Modelica.Blocks.Math.Gain gain(final k=-1) "Pressure gain"
    annotation (Placement(transformation(extent={{10,-10},{-10,10}},
        rotation=270,
        origin={-10,-20})));
initial equation
  assert(per.havePressureCurve,
   "MoverGroup_SpeedControlled_y requires the pressure vs. flow rate curve for one mover in record 'per'.");

equation
  connect(inputSwitch.u, y) annotation (Line(points={{-22,50},{-26,50},{-26,80},
          {0,80},{0,120}}, color={0,0,127}));
  connect(eff.dp, gain.u)
    annotation (Line(points={{-11,-50},{-6,-50},{-6,-42},{-10,-42},{-10,-32}},
                                                           color={0,0,127}));
  connect(gain.y, preSou.dp_in)
    annotation (Line(points={{-10,-9},{-10,14},{56,14},{56,8}},
                                                     color={0,0,127}));

  if use_riseTime then
    connect(motSpe.y, eff.y_in) annotation (Line(points={{41,70},{44,70},{44,26},
            {-26,26},{-26,-46}},      color={0,0,127}));
  else
    connect(inputSwitch.y, eff.y_in) annotation (Line(points={{1,50},{-26,50},{-26,
            -46}},                 color={0,0,127}));
  end if;

    annotation (defaultComponentName="movGro",
    Icon(coordinateSystem(preserveAspectRatio=true,  extent={{-100,-100},{100,
            100}}),
         graphics={
        Text(
          extent={{-40,126},{-160,76}},
          textColor={0,0,127},
          visible=inputType == Buildings.Fluid.Types.InputType.Continuous or inputType == Buildings.Fluid.Types.InputType.Stages,
          textString=DynamicSelect("y", if inputType == Buildings.Fluid.Types.InputType.Continuous then String(y, format=".2f") else String(stage)))}),
    Documentation(info="<html>
<p>
This model is based on
<a href=\"modelica://Buildings.Fluid.Movers.SpeedControlled_y\">
Buildings.Fluid.Movers.SpeedControlled_y</a>. It represents <code>nMovers</code>
identical fans or pumps connected in parallel and operating at the same prescribed
normalized speed. The input connector <code>y</code> provides the normalized
rotational speed, between 0 and 1, of every mover.
</p>
<p>
The record <code>per</code> contains the performance data of <b>one</b> mover,
not data that have already been scaled for the whole group.
For a group volume flow rate <i>V&#775;</i>, each mover processes
<i>V&#775; / nMovers</i>. All movers produce the same pressure rise as one mover
at this divided flow rate, and the group electric power is
<code>nMovers</code> times the power of one mover.
The model applies these transformations internally by scaling the flow-rate
axes and power values of the performance data. Hence, only one flow-machine
implementation is used rather than an array of mover components.
</p>
<p>
The outputs <code>m_flow</code>, <code>VMachine_flow</code> and <code>P</code>
are the total mass flow rate, total volume flow rate and total electric power
of the group. The efficiencies are those of one mover, which equal the group
efficiencies for this idealized parallel configuration.
</p>
<p>
All movers are assumed to operate simultaneously between the same inlet and
outlet conditions. The model does not represent staging, unequal speeds or
differences among individual movers. Setting <code>nMovers=1</code> gives the
same behavior as
<a href=\"modelica://Buildings.Fluid.Movers.SpeedControlled_y\">
Buildings.Fluid.Movers.SpeedControlled_y</a>.
</p>
<p>
See the
<a href=\"modelica://Buildings.Fluid.Movers.UsersGuide\">
Movers User's Guide</a> for the performance-data options.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 14, 2026, by Weiping Huang:<br/>
First implementation as a group of identical movers in parallel, based on
<a href=\"modelica://Buildings.Fluid.Movers.SpeedControlled_y\">
Buildings.Fluid.Movers.SpeedControlled_y</a>.
</li>
</ul>
</html>"));
end MoverGroup_SpeedControlled_y;
