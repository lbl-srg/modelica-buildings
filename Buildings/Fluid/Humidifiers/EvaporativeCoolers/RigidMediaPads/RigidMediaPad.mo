within Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads;
partial model RigidMediaPad
  "Rigid media pad"
  extends Buildings.Fluid.Interfaces.TwoPortHeatMassExchanger(
    energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState,
    redeclare Buildings.Fluid.MixingVolumes.MixingVolumeMoistAir vol,
    final m_flow_nominal=perPad.v_nominal*padAre*Medium.dStp,
    final dp_nominal=perPad.dp_nominal,
    final n=perPad.n);

  parameter Modelica.Units.SI.Area padAre
    "Area of the rigid media pad";
  replaceable parameter Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic perPad
    constrainedby Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic
    "Record with performance data for rigid media pads"
    annotation (choicesAllMatching=true,
      Placement(transformation(extent={{60,60},{80,80}})));

protected
  Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.BaseClasses.RigidMediaPadCalculation rigMedPadCal(
    redeclare final package Medium = Medium,
    final padAre=padAre,
    per(
      final efficiency=perPad.efficiency,
      final v_nominal=perPad.v_nominal,
      final dp_nominal=perPad.dp_nominal,
      final n=perPad.n))
    "Rigid media pad calculation"
    annotation (Placement(transformation(origin={30,50},
      extent={{-10,-10},{10,10}})));
  Medium.ThermodynamicState staInl=Medium.setState_phX(
      p=port_a.p,
      h=inStream(port_a.h_outflow),
      X=inStream(port_a.Xi_outflow))
    "State of inlet medium";
  Modelica.Blocks.Sources.RealExpression TDryBul(y=Medium.temperature(state=staInl))
    "Inlet air drybulb temperature"
    annotation (Placement(transformation(extent={{-60,80},{-40,100}})));
  Modelica.Blocks.Sources.RealExpression XInl[Medium.nXi](
    y=inStream(port_a.Xi_outflow))
    "Inlet air water vapor mass fraction per kilogram of total moist air"
    annotation (Placement(transformation(extent={{-100,70},{-80,90}})));
  Modelica.Blocks.Sources.RealExpression pInl(y=port_a.p)
    "Inlet air pressure"
    annotation (Placement(transformation(extent={{-100,50},{-80,70}})));
  Modelica.Blocks.Sources.RealExpression masflo(y=port_a.m_flow)
    "Inlet air mass flow rate"
    annotation (Placement(transformation(extent={{-100,20},{-80,40}})));
  Buildings.Utilities.Psychrometrics.TWetBul_TDryBulXi wetBul(
    redeclare package Medium = Medium)
    "Calculate wet bulb temperature from inlet medium state"
    annotation (Placement(transformation(extent={{-20,70},{0,90}})));

equation
  connect(TDryBul.y, rigMedPadCal.TDryBulIn)
    annotation (Line(points={{-39,90},{-30,90},{-30,50},{18,50}}, color={0,0,127}));
  connect(TDryBul.y, wetBul.TDryBul)
    annotation (Line(points={{-39,90},{-30,90},{-30,88},{-21,88}}, color={0,0,127}));
  connect(wetBul.TWetBul, rigMedPadCal.TWetBulIn)
    annotation (Line(points={{1,80},{10,80},{10,54},{18,54}}, color={0,0,127}));
  connect(XInl.y, wetBul.Xi)
    annotation (Line(points={{-79,80},{-21,80}}, color={0,0,127}));
  connect(pInl.y, rigMedPadCal.p)
    annotation (Line(points={{-79,60},{-60,60},{-60,42},{18,42}}, color={0,0,127}));
  connect(masflo.y, rigMedPadCal.m_flow)
    annotation (Line(points={{-79,30},{0,30},{0,46},{18,46}}, color={0,0,127}));
  connect(pInl.y, wetBul.p)
    annotation (Line(points={{-79,60},{-60,60},{-60,72},{-21,72}}, color={0,0,127}));
  connect(rigMedPadCal.mEvaWat_flow, vol.mWat_flow)
    annotation (Line(points={{42,45},{60,45},{60,-40},{-20,-40},{-20,-18},{-11,-18}},
      color={0,0,127}));

  annotation (defaultComponentName="rigMedPad",
    Icon(coordinateSystem(preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}, grid={2,2}),
      graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-100,140},{100,100}},
          textColor={0,0,255},
          textString="%name"),
        Rectangle(
          extent={{-100,5},{-55,-5}},
          lineColor={0,0,255},
          fillColor={0,0,255},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{55,5},{100,-5}},
          lineColor={255,0,0},
          fillColor={255,0,0},
          pattern=LinePattern.None,
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-55,70},{55,-70}},
          lineColor={160,120,0},
          fillColor={255,249,196},
          fillPattern=FillPattern.CrossDiag),
        Polygon(
          points={{-30,40},{-32,30},{-26,26},{-18,30},{-20,40},{-26,52},{-30,40}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{-30,4},{-32,-6},{-26,-10},{-18,-6},{-20,4},{-26,16},{-30,4}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{-30,-32},{-32,-42},{-26,-46},{-18,-42},{-20,-32},{-26,-20},
            {-30,-32}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{18,40},{16,30},{22,26},{30,30},{28,40},{22,52},{18,40}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{18,4},{16,-6},{22,-10},{30,-6},{28,4},{22,16},{18,4}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier),
        Polygon(
          points={{18,-32},{16,-42},{22,-46},{30,-42},{28,-32},{22,-20},{18,-32}},
          lineColor={28,108,200},
          fillColor={28,108,200},
          fillPattern=FillPattern.Solid,
          smooth=Smooth.Bezier)}),
    Documentation(info="<html>
<p>
Model for a rigid media pad of an evaporative cooler.
</p>
<p>
This model describes a rigid media pad, which cools down the
airstream by adiabatically increasing the humidity mass fraction of the air. The
mass of water vapor added to the air is reported by the output signal
<code>mEvaWat_flow</code>.
</p>
<p>
This model can operate in a wet and a dry mode. In the wet mode, water is
distributed over the rigid media pad and a part of it evaporates into the
airstream. In the dry mode, no water is distributed over the rigid media pad,
no water vapor is added to the air, and thus <code>mEvaWat_flow = 0</code>.
The switch between the wet and the dry mode is provided by the models that
extend this partial model. For example,
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.PadWithBasin\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.PadWithBasin</a>
operates in the wet mode when its boolean input <code>wetMod</code> is
<code>true</code>, and in the dry mode when it is <code>false</code>.
</p>
<p>
The pressure drop through the rigid media pad is less
than <i>10%</i> lower when the rigid media pad is dry compared to when the
rigid media pad is wet (see the Munters CELdek 7090-15 Evaporative Pad Specification
Sheet in the <i>References</i> section below). Thus, this model assumes that the
pressure drop is the same regardless of whether the rigid media pad operates
in the wet or the dry mode.
</p>
<p>
This model uses a data record <code>perPad</code> to provide data on the saturation
efficiency and the pressure drop of a rigid media pad.
This data record is an instance of
<a href=\"modelica://Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic\">
Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic</a>.
</p>
<p>
The elemental block <code>rigMedPadCal</code> calculates the saturation efficiency
by referencing a cubic hermite spline of discrete data points on the saturation
efficiency <code>eta</code> and the air velocity <code>v</code> from this data
record. The elemental block <code>preDro</code> calculates the pressure drop by
reference the nominal pressure drop <code>dp_nominal</code>, the nominal air
velocity <code>v_nominal</code>, and the flow exponent for pressure drop
<code>n</code> from this data record.
</p>
<h4>Assumptions and limitations</h4>
<p>
The mass and energy balances of the air are simplified as follows, which causes small
errors in the wet mode:
</p>
<ul>
<li>
The increase in the air mass flow rate due to the evaporated water is neglected.
As a result, <code>mEvaWat_flow</code> is typically underestimated by <i>1%</i> to
<i>2%</i>, and the outlet air mass flow rate is typically underestimated by less than
<i>1%</i>. The water vapor mass fraction of the outlet air is not affected.
</li>
<li>
The enthalpy of the liquid water that evaporates is neglected. As a result, the
outlet air dry bulb temperature is typically about <i>0.1</i> K lower than the
temperature <code>rigMedPadCal.TDryBulOut</code> that corresponds to the saturation
efficiency.
</li>
</ul>
<p>
Note that this model works correctly only when the air flows from
<code>port_a</code> to <code>port_b</code>.
</p>
<h4>References</h4>
<p>
<a href=\"https://munters.sies.si/images/pdf/celdek7090.pdf\">Munters CELdek 7090-15
Evaporative Pad Specification Sheet</a>, July 26, 2026.
</p>
</html>",
      revisions="<html>
<ul>
<li>
November 27, 2026, by Weiping Huang:<br/>
Revised the documentation.
</li>
<li>
June 26, 2026, by Weiping Huang:<br/>
Added a Modelica data record to calculate saturation efficiency and pressure drop.
</li>
<li>
June 18, 2026, by Weiping Huang:<br/>
Added an evaporative cooling on-and-off boolean flag.
</li>
<li>
September 14, 2023 by Cerrina Mouchref, Karthikeya Devaprasad, Lingzhe Wang:<br/>
First implementation.
</li>
</ul>
</html>"),
    Diagram(coordinateSystem(grid={2,2}),
      graphics={
        Line(origin={28,62}, points={{0,0}})}));
end RigidMediaPad;
