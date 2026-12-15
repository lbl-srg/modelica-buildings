within Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences;
block Qualification "Qualification"

  parameter Integer nAHU(min=1)
    "Number of air handling units";
  parameter Real TZonMax[nAHU](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "Maximum zone temperature for the zone served by the air handling unit";
  parameter Real RHumMax[nAHU](
    each final unit="1",
    each final min=0,
    each final max=1)
    "Maximum relative humidity for the zone served by the air handling unit";
  parameter Real TZonHys(
    final unit="K",
    final displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Zone temperature hysteresis";
  parameter Real RHumHys(
    final unit="1",
    final min=0)
    "Relative humidity hysteresis";

  Buildings.Controls.OBC.CDL.Interfaces.RealInput TZon[nAHU](
    each final unit="K",
    each displayUnit="degC",
    each final quantity="ThermodynamicTemperature")
    "Zone temperature for the zone served by the air handling unit"
    annotation (Placement(transformation(extent={{-140,40},{-100,80}}),
        iconTransformation(extent={{-140,40},{-100,80}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput RHum[nAHU](
    each final unit="1",
    each final min=0,
    each final max=1)
    "Relative humidity of the zone served by the air handling unit"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput uAhuFau[nAHU]
    "True if the air handling unit is faulted"
    annotation (Placement(transformation(extent={{-140,-80},{-100,-40}}),
        iconTransformation(extent={{-140,-80},{-100,-40}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput yQua[nAHU]
    "The cooling coil valve of the air handling unit is qualified for cooling valve limiting"
    annotation (Placement(transformation(extent={{100,-20},{140,20}}),
        iconTransformation(extent={{100,-20},{140,20}})));

protected
  Buildings.Controls.OBC.CDL.Reals.LessThreshold lesTZonMax[nAHU](
    final t=TZonMax,
    final h=fill(TZonHys, nAHU))
    "Check if the zone temperature is less than the maximum zone temperature threshold"
    annotation (Placement(transformation(extent={{-80,50},{-60,70}})));
  Buildings.Controls.OBC.CDL.Reals.LessThreshold lesRHumMax[nAHU](
    final t=RHumMax,
    final h=fill(RHumHys, nAHU))
    "Check if the relative humidity is less than the maximum relative humidity threshold"
    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));
  Buildings.Controls.OBC.CDL.Logical.Not notAhuFau[nAHU]
    "Negate the air handling unit fault signal"
    annotation (Placement(transformation(extent={{-80,-70},{-60,-50}})));
  Buildings.Controls.OBC.CDL.Logical.And andTZonRHum[nAHU]
    "Check if both conditions for the zone temperature and the relative humidity are met"
    annotation (Placement(transformation(extent={{-20,20},{0,40}})));
  Buildings.Controls.OBC.CDL.Logical.And andAll[nAHU]
    "Check if all 3 conditions are met"
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));

equation
  connect(TZon, lesTZonMax.u)
    annotation (Line(points={{-120,60},{-82,60}}, color={0,0,127}));
  connect(RHum, lesRHumMax.u)
    annotation (Line(points={{-120,0},{-82,0}}, color={0,0,127}));
  connect(uAhuFau, notAhuFau.u)
    annotation (Line(points={{-120,-60},{-82,-60}}, color={255,0,255}));
  connect(lesTZonMax.y, andTZonRHum.u1) annotation (Line(points={{-58,60},{-40,
          60},{-40,30},{-22,30}}, color={255,0,255}));
  connect(lesRHumMax.y, andTZonRHum.u2) annotation (Line(points={{-58,0},{-40,0},
          {-40,22},{-22,22}}, color={255,0,255}));
  connect(andTZonRHum.y, andAll.u1) annotation (Line(points={{2,30},{20,30},{20,
          0},{38,0}}, color={255,0,255}));
  connect(notAhuFau.y, andAll.u2) annotation (Line(points={{-58,-60},{20,-60},{
          20,-8},{38,-8}}, color={255,0,255}));
  connect(andAll.y, yQua)
    annotation (Line(points={{62,0},{120,0}}, color={255,0,255}));
  annotation (defaultComponentName="qua",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}},
    grid={2,2}), graphics={Rectangle(
      extent={{-100,100},{100,-100}},
      lineColor={0,0,0},
      fillColor={255,255,255},
      fillPattern=FillPattern.Solid), Text(
      extent={{-100,140},{100,100}},
      textColor={0,0,255},
          textString="%name")}), Diagram(
    coordinateSystem(preserveAspectRatio=false,
    grid={2,2})),
    Documentation(revisions="<html>
<ul>
<li>
December 8, 2026, by Weiping Huang and Liam Cochrane:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
This block checks whether the cooling coil valve of each air handling unit
is qualified for cooling valve limiting during demand flexibility operation.
The check is performed separately for each of the
<code>nAHU</code> air handling units. It is assumed that
one zone is associated with one air handling unit.
</p>
<p>
Air handling unit <code>i</code> is qualified, i.e.,
<code>yQua[i] = true</code>, if all of the following
conditions are true:
</p>
<ul>
<li>
the air handling unit where the cooling coil valve is located
is not faulted, i.e., <code>uAhuFau[i] = false</code>,
</li>
<li>
the zone temperature <code>TZon[i]</code> of the zone served
by the air handling unit does not exceed the maximum zone
temperature <code>TZonMax[i]</code>, and
</li>
<li>
the relative humidity <code>RHum[i]</code> of the zone served
by the air handling unit does not exceed the maximum relative
humidity <code>RHumMax[i]</code>.
</li>
</ul>
<p>
Otherwise, <code>yQua[i] = false</code>, meaning the cooling coil
valve associated with the air handling unit is not qualified
to perform cooling valve limiting.
</p>
<p>
Each comparison uses a hysteresis to avoid rapid switching of
the output. The hysteresis widths <code>TZonHys</code> and
<code>RHumHys</code> are the same for all air handling units.
For example, the zone temperature condition becomes true when
<code>TZon[i]</code> falls below
<code>TZonMax[i] - TZonHys/2</code>, and becomes false when
<code>TZon[i]</code> rises above
<code>TZonMax[i] + TZonHys/2</code>.
</p>
</html>"));
end Qualification;
