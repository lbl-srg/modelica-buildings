within Buildings.Examples.ScalableBenchmarks.BuildingVAV.ThermalZones;
model MultiZone "Multiple thermal zone models"

  package MediumA = Buildings.Media.Air "Medium model";
  parameter Integer nZon(min=1) = 1 "Number of zones per floor"
    annotation(Evaluate=true);
  parameter Integer nFlo(min=1) = 1 "Number of floors"
    annotation(Evaluate=true);
  parameter Real ampFactor[nZon]=
    if nZon<=5 then
        {abs(cos(i*3.1415926/(nZon))) for i in 1:nZon}
    else
        {abs(cos(i*3.1415926/5)) for i in 1:nZon}
    "IHG fluctuating amplitude factor";

  Modelica.Fluid.Vessels.BaseClasses.VesselFluidPorts_b portsIn[nZon,nFlo](
    redeclare each package Medium = MediumA) "Fluid inlets"
    annotation (Placement(transformation(extent={{-18,-76},{20,-66}}),
      iconTransformation(extent={{-18,-76},{20,-66}})));
  Modelica.Fluid.Vessels.BaseClasses.VesselFluidPorts_b portsOut[nZon,nFlo](
    redeclare each package Medium = MediumA) "Fluid outlets"
    annotation (Placement(transformation(extent={{-18,56},{18,66}}),
      iconTransformation(extent={{-17,64},{19,74}})));
  Modelica.Blocks.Interfaces.RealOutput TRooAir[nZon,nFlo](
     each final unit="K",
     each displayUnit="degC")
     "Room air temperatures"
    annotation (Placement(transformation(extent={{100,-70},{120,-50}}),
      iconTransformation(extent={{100,-70},{120,-50}})));
  Modelica.Blocks.Interfaces.RealOutput EHea[nZon,nFlo](
    each final unit="J")
    "Cooling energy provided to the zone from the HVAC system" annotation (
      Placement(transformation(extent={{100,50},{120,70}}),  iconTransformation(
          extent={{100,50},{120,70}})));

  Modelica.Blocks.Interfaces.RealOutput ECoo[nZon,nFlo](
    each final unit="J")
    "Cooling energy provided to the zone from the HVAC system" annotation (
      Placement(transformation(extent={{100,10},{120,30}}), iconTransformation(
          extent={{100,10},{120,30}})));

  Buildings.Examples.ScalableBenchmarks.BuildingVAV.ThermalZones.ThermalZone theZon[nZon,nFlo](
    redeclare each package MediumA = MediumA,
    gainFactor={{ampFactor[i] for j in 1:nFlo} for i in 1:nZon})
    "Thermal zone model"
    annotation (Placement(transformation(extent={{-20,-20},{20,20}})));
  Buildings.BoundaryConditions.WeatherData.Bus weaBus  "Weather data bus"
    annotation (Placement(transformation(extent={{-92,-10},{-72,10}}),
        iconTransformation(extent={{-92,-10},{-72,10}})));

equation
  for iZon in 1:nZon loop
    for iFlo in 1:nFlo-1 loop
      connect(theZon[iZon, iFlo].heaPorFlo, theZon[iZon, iFlo+1].heaPorCei)
        annotation (Line(points={{0,-20.4},{0,-20},{12,-20},{12,20},{0,20}},
          color={191,0,0}));
    end for;
  end for;
  for iZon in 1:nZon-1 loop
    for iFlo in 1:nFlo loop
      connect(theZon[iZon, iFlo].heaPorWal1, theZon[iZon+1, iFlo].heaPorWal2)
        annotation (Line(points={{-20,0},{-26,0},{-26,24},{14,24},{14,0},{20,0}},
          color={191,0,0}));
    end for;
  end for;
  for iZon in 1:nZon loop
    for iFlo in 1:nFlo loop
      connect(weaBus, theZon[iZon, iFlo].weaBus)
        annotation (Line(points={{-82,0},{-40,0},{-40,-16},{-14.8,-16}},
          color={255,204,51}, thickness=0.5));
      connect(portsIn[iZon, iFlo], theZon[iZon, iFlo].portsInOut[1])
        annotation (Line(points={{1,-71},{0,-71},{0,-60},{-30,-60},{-30,8},{-16.8,8}},
          color={0,127,255}, thickness=0.25));
      connect(portsOut[iZon, iFlo], theZon[iZon, iFlo].portsInOut[2])
        annotation (Line(points={{0,61},{0,61},{0,40},{-12.8,40},{-12.8,8}},
          color={0,127,255}, thickness=0.25));
    end for;
  end for;

  connect(theZon.TRooAir, TRooAir) annotation (Line(points={{22,-8},{96,-8},{96,
          -60},{110,-60}}, color={0,0,127}));
  connect(theZon.EHea, EHea) annotation (Line(points={{22,14},{80,14},{80,60},{
          110,60}}, color={0,0,127}));
  connect(theZon.ECoo, ECoo) annotation (Line(points={{22,6.4},{90,6.4},{90,20},
          {110,20}}, color={0,0,127}));
annotation (Icon(graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-25,-25},{25,25}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid,
          origin={-39,-1},
          rotation=90),
        Rectangle(
          extent={{-58,18},{-20,-20}},
          pattern=LinePattern.None,
          lineColor={117,148,176},
          fillColor={170,213,255},
          fillPattern=FillPattern.Sphere),
        Rectangle(
          extent={{-25,-25},{25,25}},
          lineColor={95,95,95},
          fillColor={95,95,95},
          fillPattern=FillPattern.Solid,
          origin={41,-1},
          rotation=90),
        Rectangle(
          extent={{22,18},{60,-20}},
          pattern=LinePattern.None,
          lineColor={117,148,176},
          fillColor={170,213,255},
          fillPattern=FillPattern.Sphere),
        Line(
          points={{-12,0},{14,0},{14,0}},
          color={95,95,95},
          pattern=LinePattern.DashDot),
        Line(points={{-14,52},{-34,22},{-152,104}}, pattern=LinePattern.None),
        Line(points={{-40,38},{40,38},{40,24}}, color={85,170,255}),
        Line(points={{-40,38},{-40,24}}, color={85,170,255}),
        Line(points={{0,64},{0,38}}, color={85,170,255}),
        Line(points={{-40,-40},{42,-40}}, color={85,170,255}),
        Line(points={{-40,-40},{-40,-26}}, color={85,170,255}),
        Line(points={{42,-40},{42,-26}}, color={0,0,0}),
        Line(points={{2,-66},{2,-40}}, color={85,170,255}),
        Line(
          points={{0,38}},
          color={95,95,95},
          pattern=LinePattern.DashDot,
          thickness=0.5),
        Line(points={{0,38},{0,22}}, color={85,170,255}),
        Line(points={{2,-40},{2,-26}}, color={85,170,255}),
        Text(
          extent={{-100,102},{100,76}},
          textColor={0,0,255},
          textString="Multizone model with: %nZon zones in %nZon floors"),
        Text(
          extent={{-94,134},{106,108}},
          textColor={0,0,255},
          textString="%name")}),
    Documentation(info="<html>
<p>
This model groups multiple zones by linking adjacent walls, floors and ceilings.
The factor <code>ampFactor</code> controls the fluctuating amplitude
of internal heat gain in each zone.
</p>

</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Separated loop bounds for inter-floor and inter-zone heat port connections in <code>theZon</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
September 16, 2021, by Michael Wetter:<br/>
Removed parameter <code>lat</code> as this is now obtained from the weather data reader.<br/>
This is for
<a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/1477\">IBPSA, #1477</a>.
</li>
<li>
April 10, 2017, by Jianjun Hu:<br/>
First implementation.
</li>
</ul>
</html>"));
end MultiZone;
