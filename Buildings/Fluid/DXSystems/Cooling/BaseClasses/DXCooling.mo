within Buildings.Fluid.DXSystems.Cooling.BaseClasses;
model DXCooling "DX cooling coil operation "
  extends
    Buildings.Fluid.DXSystems.Cooling.BaseClasses.PartialCoilInterface;
  replaceable package Medium =
      Modelica.Media.Interfaces.PartialCondensingGases "Medium model"
      annotation (choicesAllMatching=true);

  constant Boolean variableSpeedCoil
    "Flag, set to true for coil with variable speed";

  WetCoil wetCoi(
    redeclare final package Medium = Medium,
    final variableSpeedCoil = variableSpeedCoil,
    datCoi=datCoi,
    use_mCon_flow=use_mCon_flow) "Wet coil condition"
    annotation (Placement(transformation(extent={{-50,40},{-30,60}})));
  DXSystems.BaseClasses.DryCoil dryCoi(
    redeclare final package Medium = Medium,
    final variableSpeedCoil = variableSpeedCoil,
    datCoi=datCoi,
    use_mCon_flow=use_mCon_flow) "Dry coil condition"
    annotation (Placement(transformation(extent={{-50,-80},{-30,-60}})));
  Buildings.Fluid.DXSystems.Cooling.BaseClasses.DryWetSelector dryWet
    "Actual coil condition"
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));
  Modelica.Blocks.Interfaces.RealOutput mWat_flow(
    quantity="MassFlowRate",
    unit="kg/s") "Mass flow rate of water condensed at cooling coil"
    annotation (Placement(transformation(extent={{100,-90},{120,-70}})));
  Modelica.Blocks.Interfaces.RealOutput SHR(
    min=0,
    max=1.0)
    "Sensible Heat Ratio: Ratio of sensible heat load to total heat load"
    annotation (Placement(transformation(extent={{100,-10},{120,10}})));
  Modelica.Blocks.Interfaces.RealInput XEvaIn "Inlet air mass fraction"
    annotation (Placement(transformation(extent={{-120,-60},{-100,-40}})));
  Modelica.Blocks.Interfaces.RealInput p "Pressure at inlet of coil"
    annotation (Placement(transformation(extent={{-120,-34},{-100,-14}})));
  Modelica.Blocks.Interfaces.RealInput hEvaIn
    "Specific enthalpy of air entering the coil"
            annotation (Placement(transformation(extent={{-120,-87},{-100,-67}})));
protected
  Buildings.Utilities.Psychrometrics.TWetBul_TDryBulXi wetBulDry(
    redeclare final package Medium = Medium)
    "Wet-bulb temperature at incipient condensation for dry coil"
    annotation (Placement(transformation(extent={{-66,-24},{-54,-12}})));
equation

  connect(TConIn, wetCoi.TConIn)  annotation (Line(
      points={{-110,50},{-76,50},{-76,55},{-51,55}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(TConIn, dryCoi.TConIn)  annotation (Line(
      points={{-110,50},{-76,50},{-76,-65},{-51,-65}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(m_flow, wetCoi.m_flow)  annotation (Line(
      points={{-110,24},{-72,24},{-72,52.4},{-51,52.4}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(m_flow, dryCoi.m_flow)  annotation (Line(
      points={{-110,24},{-72,24},{-72,-67.6},{-51,-67.6}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(TEvaIn, wetCoi.TEvaIn)  annotation (Line(
      points={{-110,5.55112e-16},{-68,5.55112e-16},{-68,50},{-51,50}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(TEvaIn, wetBulDry.TDryBul) annotation (Line(
      points={{-110,0},{-68,0},{-68,-13.2},{-66.6,-13.2}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(p, wetBulDry.p) annotation (Line(
      points={{-110,-24},{-68,-24},{-68,-22.8},{-66.6,-22.8}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(wetCoi.XADP, wetBulDry.Xi[1]) annotation (Line(
      points={{-40,39},{-40,4},{-70,4},{-70,-18},{-66.6,-18}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(wetBulDry.TWetBul, dryCoi.TEvaIn) annotation (Line(
      points={{-53.4,-18},{-52,-18},{-52,-70},{-51,-70}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(p, wetCoi.p)  annotation (Line(
      points={{-110,-24},{-64,-24},{-64,47.6},{-51,47.6}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(XEvaIn, wetCoi.XEvaIn)  annotation (Line(
      points={{-110,-50},{-60,-50},{-60,45},{-51,45}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(hEvaIn, wetCoi.hEvaIn)  annotation (Line(
      points={{-110,-77},{-56,-77},{-56,42.3},{-51,42.3}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(speRat, wetCoi.speRat)  annotation (Line(
      points={{-110,76},{-80,76},{-80,57.6},{-51,57.6}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(speRat, dryCoi.speRat)  annotation (Line(
      points={{-110,76},{-80,76},{-80,-62.4},{-51,-62.4}},
      color={0,0,127},
      smooth=Smooth.None));

  connect(XEvaIn, dryWet.XEvaIn)    annotation (Line(
      points={{-110,-50},{-60,-50},{-60,-4},{39,-4}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(stage, dryCoi.stage) annotation (Line(
      points={{-110,100},{-54,100},{-54,-60},{-51,-60}},
      color={255,127,0},
      smooth=Smooth.None));
  connect(stage, wetCoi.stage) annotation (Line(
      points={{-110,100},{-54,100},{-54,60},{-51,60}},
      color={255,127,0},
      smooth=Smooth.None));
  connect(dryWet.EIRWet, wetCoi.EIR) annotation (Line(
      points={{58,11},{58,58},{-29,58}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(wetCoi.Q_flow, dryWet.QWet_flow) annotation (Line(
      points={{-29,54},{54,54},{54,11}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(wetCoi.SHR, dryWet.SHRWet) annotation (Line(
      points={{-29,50},{50,50},{50,11}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(wetCoi.mWat_flow, dryWet.mWetWat_flow) annotation (Line(
      points={{-29,42},{42,42},{42,11}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(dryCoi.EIR, dryWet.EIRDry) annotation (Line(
      points={{-29,-62},{58,-62},{58,-11}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(dryCoi.Q_flow, dryWet.QDry_flow) annotation (Line(
      points={{-29,-66},{54,-66},{54,-11}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(dryWet.EIR, EIR) annotation (Line(
      points={{61,8},{70,8},{70,80},{110,80}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(dryWet.Q_flow, Q_flow) annotation (Line(
      points={{61,4},{80,4},{80,40},{110,40}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(dryWet.SHR, SHR) annotation (Line(
      points={{61,-4},{81.5,-4},{81.5,5.55112e-16},{110,5.55112e-16}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(dryWet.mWat_flow, mWat_flow) annotation (Line(
      points={{61,-8},{70,-8},{70,-80},{110,-80}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(wetCoi.XADP, dryWet.XADP) annotation (Line(
      points={{-40,39},{-40,4},{39,4}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(mCon_flow, wetCoi.mCon_flow) annotation (Line(points={{-110,-100},{-84,
          -100},{-84,40},{-51,40}}, color={0,0,127}));
  connect(mCon_flow, dryCoi.mCon_flow) annotation (Line(points={{-110,-100},{
          -84,-100},{-84,-80},{-51,-80}},
                                      color={0,0,127}));
  annotation (defaultComponentName="dxCoo", Documentation(info="<html>
<p>
This block combines the models for the dry coil and the wet coil.
Output of the block is the coil performance which, depending on the
mass fraction at the apparatus dew point temperature and
the mass fraction of the coil inlet air,
may be from the dry coil, the wet coil, or a weighted average of the two.
</p>
</html>",
revisions="<html>
<ul>
<li>
November 25, 2026, by Michael Wetter:<br/>
Evaluated dry coil capacity and EIR curves at the incipient condensation
wet-bulb temperature corresponding to <code>TEvaIn</code> and
<code>wetCoi.XADP</code> instead of dry-bulb temperature.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
September 20, 2012 by Michael Wetter:<br/>
Revised implementation.
</li>
<li>
September 4, 2012 by Michael Wetter:<br/>
Renamed connector to follow naming convention.
</li>
<li>
April 12, 2012 by Kaustubh Phalak:<br/>
First implementation.
</li>
</ul>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}),
         graphics={
        Text(
          extent={{-64,-56},{78,-92}},
          textColor={0,0,0},
          textString="DXCool"),
        Line(
          points={{-78,26},{-46,26}},
          color={0,0,255},
          smooth=Smooth.None),
        Polygon(
          points={{-44,26},{-48,28},{-48,24},{-44,26}},
          lineColor={0,0,255},
          smooth=Smooth.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Line(
          points={{-78,4},{-46,4}},
          color={0,0,255},
          smooth=Smooth.None),
        Polygon(
          points={{-44,4},{-48,6},{-48,2},{-44,4}},
          lineColor={0,0,255},
          smooth=Smooth.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{20,32},{26,20}},
          lineColor={0,0,255},
          lineThickness=0.5),
        Line(
          points={{24,32},{-12,48}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Line(
          points={{22,20},{-16,38}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Line(
          points={{20,8},{-18,26}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Line(
          points={{18,-4},{-20,14}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Ellipse(
          extent={{16,8},{22,-4}},
          lineColor={0,0,255},
          lineThickness=0.5),
        Line(
          points={{14,-32},{-24,-14}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Line(
          points={{16,-20},{-22,-2}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Ellipse(
          extent={{12,-20},{18,-32}},
          lineColor={0,0,255},
          lineThickness=0.5),
        Line(
          points={{-78,-18},{-46,-18}},
          color={0,0,255},
          smooth=Smooth.None),
        Polygon(
          points={{-42,-18},{-46,-16},{-46,-20},{-42,-18}},
          lineColor={0,0,255},
          smooth=Smooth.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Line(
          points={{-76,46},{-44,46}},
          color={0,0,255},
          smooth=Smooth.None),
        Polygon(
          points={{-42,46},{-46,48},{-46,44},{-42,46}},
          lineColor={0,0,255},
          smooth=Smooth.None,
          fillColor={0,0,255},
          fillPattern=FillPattern.Solid),
        Line(
          points={{74,32},{38,48}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Line(
          points={{72,20},{34,38}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Ellipse(
          extent={{70,32},{76,20}},
          lineColor={0,0,255},
          lineThickness=0.5),
        Line(
          points={{70,8},{32,26}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Line(
          points={{68,-4},{30,14}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Ellipse(
          extent={{66,8},{72,-4}},
          lineColor={0,0,255},
          lineThickness=0.5),
        Line(
          points={{68,-22},{30,-4}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Line(
          points={{66,-34},{28,-16}},
          color={0,0,255},
          thickness=0.5,
          smooth=Smooth.None),
        Ellipse(
          extent={{64,-22},{70,-34}},
          lineColor={0,0,255},
          lineThickness=0.5)}));
end DXCooling;