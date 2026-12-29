within Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses;
block RigidMediaPadCalculation
  "Calculates the saturation efficiency and the water vapor mass flow rate of a rigid media pad"

  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
    "Medium";
  parameter Modelica.Units.SI.Area padAre
    "Area of the rigid media pad";
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic per
    constrainedby Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic
    "Record with performance data for rigid media pads"
    annotation (choicesAllMatching=true,
      Placement(transformation(extent={{60,60},{80,80}})));
  final parameter Real etaDer[size(per.efficiency.v, 1)]=
    Buildings.Utilities.Math.Functions.splineDerivatives(
      x=per.efficiency.v,
      y=per.efficiency.eta,
      ensureMonotonicity=Buildings.Utilities.Math.Functions.isMonotonic(
        x=per.efficiency.eta,
        strict=false))
    "Derivatives of the saturation efficiency at the support points for spline interpolation";

  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput wetMod
    "True: the system is operating in the wet mode; false: the system is operating in the dry mode"
    annotation (Placement(transformation(origin={-120,80},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,80}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput m_flow(
    final unit="kg/s",
    final quantity="MassFlowRate")
    "Mass flow rate"
    annotation (Placement(transformation(origin={-120,-40},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,-40}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TDryBulIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Dry bulb temperature of the inlet air"
    annotation (Placement(transformation(origin={-120,40},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,0}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TWetBulIn(
    final unit="K",
    displayUnit="degC",
    final quantity="ThermodynamicTemperature")
    "Wet bulb temperature of the inlet air"
    annotation (Placement(transformation(origin={-120,0},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,40}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput p(
    final unit="Pa",
    final quantity="Pressure")
    "Inlet air pressure"
    annotation (Placement(transformation(origin={-120,-80},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={-120,-80}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput mEvaWat_flow(
    final unit="kg/s",
    final quantity="MassFlowRate")
    "Water vapor mass flow rate that is evaporated into the air"
    annotation (Placement(transformation(origin={120,-50},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={120,-50}, extent={{-20,-20},{20,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealOutput eta(final unit="1")
    "Evaporative humidifier efficiency"
    annotation (Placement(transformation(origin={120,50},
      extent={{-20,-20},{20,20}}),
      iconTransformation(origin={120,50}, extent={{-20,-20},{20,20}})));

  Modelica.Units.SI.Velocity v
    "Air velocity";
  Modelica.Units.SI.ThermodynamicTemperature TDryBulOut(displayUnit="degC")
    "Dry bulb temperature of the outlet air";

protected
  parameter Medium.ThermodynamicState sta_default=
    Medium.setState_pTX(T=Medium.T_default, p=Medium.p_default, X=Medium.X_default)
    "Default state of medium";
  parameter Modelica.Units.SI.Density rho_default=Medium.density(sta_default)
    "Density, used to compute fluid volume";
  Buildings.Utilities.Psychrometrics.Xw_TDryBulTWetBul XWOut(
    redeclare package Medium = Medium)
    "Water vapor mass fraction at the outlet";
  Buildings.Utilities.Psychrometrics.Xw_TDryBulTWetBul XWIn(
    redeclare package Medium = Medium)
    "Water vapor mass fraction at the inlet";

equation
  v = (abs(m_flow)/rho_default)/padAre;
  eta =
    if wetMod then
      min(1, max(0,
        Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.Characteristics.saturationEfficiency(
          per=per.efficiency,
          v=v,
          d=etaDer)))
    else 0;
  TDryBulOut = TDryBulIn - eta*(TDryBulIn - TWetBulIn);
  TDryBulIn = XWIn.TDryBul;
  TWetBulIn = XWIn.TWetBul;
  p = XWIn.p;
  TWetBulIn = XWOut.TWetBul;
  p = XWOut.p;
  TDryBulOut = XWOut.TDryBul;
  mEvaWat_flow = if wetMod then (XWOut.X_w - XWIn.X_w)*m_flow else 0;

  annotation (defaultComponentName="rigMedPadCal",
    Icon(graphics={
        Text(extent={{-152,124},{148,84}}, textString="%name", textColor={0,0,255}),
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{-80,82},{-50,80},{-2,64},{26,38}}, color={0,0,0},
          smooth=Smooth.Bezier),
        Line(points={{-84,88},{-84,36}}, color={0,0,0}, smooth=Smooth.Bezier),
        Line(points={{-84,36},{36,36}}, color={0,0,0}, smooth=Smooth.Bezier),
        Rectangle(
          lineColor={255,255,255},
          fillColor={217,203,0},
          fillPattern=FillPattern.Solid,
          extent={{0,16},{-60,24}}),
        Rectangle(
          lineColor={255,255,255},
          fillColor={217,203,0},
          fillPattern=FillPattern.Solid,
          extent={{-52,-88},{-60,16}}),
        Rectangle(
          lineColor={255,255,255},
          fillColor={217,203,0},
          fillPattern=FillPattern.Solid,
          extent={{0,-96},{-60,-88}}),
        Rectangle(
          lineColor={255,255,255},
          fillColor={217,203,0},
          fillPattern=FillPattern.Solid,
          extent={{0,-88},{-8,16}}),
        Polygon(
          points={{-48,2},{-50,-8},{-44,-12},{-36,-8},{-38,2},{-44,14},{-48,2}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{-48,-34},{-50,-44},{-44,-48},{-36,-44},{-38,-34},{-44,-22},
            {-48,-34}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{-48,-68},{-50,-78},{-44,-82},{-36,-78},{-38,-68},{-44,-56},
            {-48,-68}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{-24,2},{-26,-8},{-20,-12},{-12,-8},{-14,2},{-20,14},{-24,2}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{-24,-34},{-26,-44},{-20,-48},{-12,-44},{-14,-34},{-20,-22},
            {-24,-34}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{-24,-68},{-26,-78},{-20,-82},{-12,-78},{-14,-68},{-20,-56},
            {-24,-68}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Text(
          extent={{58,60},{100,40}},
          textColor={0,0,127},
          textString="eta"),
        Text(
          extent={{38,-40},{98,-60}},
          textColor={0,0,127},
          textString="mEvaWat_flow")}),
    Documentation(info="<html>
<p>
This block calculates the saturation efficiency of a rigid media pad, as well as
the water vapor mass flow rate addition into the air stream from the rigid media pad.
</p>
<p>
The saturation efficiency of a rigid media pad <code>eta</code> is calculated using
a data record <code>per</code>, which is an instance of
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic</a>. This
data record provides a performance map of discrete data points on how
<code>eta</code> varies as a function of the velocity of the air stream
<code>v</code>.
</p>
<p>
The velocity <code>v</code> is calculated from the mass flow rate
<code>m_flow</code>, rigid media pad cross-sectional area <code>padAre</code>, and
air density <code>rho</code> using:
</p>
<p align=\"center\">
<code>v = m_flow/rho/padAre</code>
</p>
<p>
The outlet air drybulb temperature <code>TDryBulOut</code> is calculated using the
heat-balance equation:
</p>
<p align=\"center\">
<code>TDryBulOut = TDryBulIn - eta*(TDryBulIn - TWetBulIn)</code>
</p>
<p>
where <code>TDryBulIn</code> is the inlet air drybulb temperature and
<code>TWetBulIn</code> is the inlet air wetbulb temperature.
</p>
<p>
The water vapor mass flow rate <code>mEvaWat_flow</code> that is added to the air is
</p>
<p align=\"center\">
<code>mEvaWat_flow = (XOut - XIn)*m_flow</code>
</p>
<p>
where <code>XIn</code> and <code>XOut</code> are the water vapor mass fractions of
the inlet and outlet air, per kilogram of total moist air, and <code>m_flow</code> is
the mass flow rate of the total moist air at the inlet. The mass fractions are
determined from psychrometric relationships, while assuming the outlet air wetbulb
temperature is the same as the inlet air wetbulb temperature.
</p>
<p>
This equation neglects the increase in the air mass flow rate due to the evaporated
water. This is consistent with the default setting <code>simplify_mWat_flow =
true</code> in
<a href=\"modelica://Buildings.Fluid.MixingVolumes.MixingVolumeMoistAir\">
Buildings.Fluid.MixingVolumes.MixingVolumeMoistAir</a>, to which
<code>mEvaWat_flow</code> is connected, and hence the outlet air of the rigid media
pad has the water vapor mass fraction <code>XOut</code>. An exact mass balance would
yield <code>mEvaWat_flow = (XOut - XIn)/(1 - XOut)*m_flow</code>. Therefore,
<code>mEvaWat_flow</code> is underestimated by the fraction <code>XOut</code>, which
is typically <i>1%</i> to <i>2%</i>.
</p>
<p>
The boolean input <code>wetMod</code> specifies whether the system operates
in the wet mode. If <code>wetMod = true</code>, <code>eta</code>,
<code>TDryBulOut</code> and <code>mEvaWat_flow</code> are calculated as described
above. If <code>wetMod = false</code>, no water evaporates. Hence,
<code>eta = 0</code>, <code>TDryBulOut = TDryBulIn</code> and
<code>mEvaWat_flow = 0</code>.
</p>
<p>
This block also enforces the saturation efficiency value <code>eta</code> to be
between <i>0</i> and <i>1</i>.
</p>
</html>",
      revisions="<html>
<ul>
<li>
December 20, 2026, by Weiping Huang:<br/>
Added the boolean input <code>wetMod</code> to set the water evaporation rate
to zero in the dry mode.
</li>
<li>
June 26, 2026, by Weiping Huang:<br/>
Replaced the EnergyPlus equation with a Modelica data record.
</li>
<li>
September 14, 2023 by Cerrina Mouchref, Karthikeya Devaprasad, Lingzhe Wang:<br/>
First implementation.
</li>
</ul>
</html>"));
end RigidMediaPadCalculation;
