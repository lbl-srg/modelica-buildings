within Buildings.BoundaryConditions.SolarIrradiation;
model GlobalPerezTiltedSurface
  "Global solar irradiation on a tilted surface with diffuse irradiation calculation following Perez"
  extends
    Buildings.BoundaryConditions.SolarIrradiation.BaseClasses.PartialSolarIrradiation;
  parameter Modelica.Units.SI.Angle azi "Surface azimuth";
  parameter Real rho=0.2 "Ground reflectance";
  parameter Boolean outSkyCon=false
    "Output contribution of diffuse irradiation from sky";
  parameter Boolean outGroCon=false
    "Output contribution of diffuse irradiation from ground";
  Modelica.Blocks.Interfaces.RealOutput HSkyDifTil(
    final quantity="RadiantEnergyFluenceRate",
    final unit="W/m2") if outSkyCon
    "Hemispherical diffuse solar irradiation on a tilted surface from the sky"
    annotation (Placement(transformation(extent={{100,50},{120,70}})));
  Modelica.Blocks.Interfaces.RealOutput HGroDifTil(
    final quantity="RadiantEnergyFluenceRate",
    final unit="W/m2") if outGroCon
    "Hemispherical diffuse solar irradiation on a tilted surface from the ground"
    annotation (Placement(transformation(extent={{100,-70},{120,-50}})));
  DiffusePerez HDifTil(
    final til=til,
    final rho=rho,
    final azi=azi,
    final outSkyCon=outSkyCon,
    final outGroCon=outGroCon)
    "Diffuse irradiation on tilted surface"
    annotation (Placement(transformation(extent={{-40,20},{0,60}})));
  DirectTiltedSurface HDirTil(
    final til=til,
    final azi=azi)
    "Direct irradiation on tilted surface"
    annotation (Placement(transformation(extent={{-40,-60},{0,-20}})));
  Modelica.Blocks.Math.Add HGloTil(
      final k1=1,
      final k2=1)
    "Global irradiation on tilted surface"
    annotation (Placement(transformation(extent={{40,-10},{60,10}})));

equation
  connect(weaBus, HDifTil.weaBus) annotation (Line(
      points={{-100,0},{-100,40},{-40,40}},
      color={255,204,51},
      thickness=0.5));
  connect(weaBus, HDirTil.weaBus) annotation (Line(
      points={{-100,0},{-100,-40},{-40,-40}},
      color={255,204,51},
      thickness=0.5));
  connect(HDifTil.H, HGloTil.u1) annotation (Line(points={{2,40},{26,40},{26,6},{38,
          6}},            color={0,0,127}));
  connect(HDirTil.H, HGloTil.u2) annotation (Line(points={{2,-40},{26,-40},{26,-6},
          {38,-6}}, color={0,0,127}));
  connect(HGloTil.y, H) annotation (Line(points={{61,0},{110,0}}, color={0,0,127}));
  connect(HDifTil.HSkyDifTil, HSkyDifTil)
    annotation (Line(points={{2,52},{52,52},{52,60},{110,60}}, color={0,0,127}));
  connect(HDifTil.HGroDifTil, HGroDifTil)
    annotation (Line(points={{2,28},{32,28},{32,-60},{110,-60}}, color={0,0,127}));
  annotation (
    defaultComponentName = "HGloTil",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>
This component computes the hemispherical direct and diffuse irradiation on a tilted surface
and outputs the global irradiation.
</p>
<p>
It uses an anisotropic sky model proposed by Perez for the diffuse irradiation computation.
</p>
<p>
For a definition of the parameters, see the
<a href=\"modelica://Buildings.BoundaryConditions.UsersGuide\">
Buildings.BoundaryConditions.UsersGuide</a>.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Added missing conditional output connectors <code>HSkyDifTil</code> and <code>HGroDifTil</code> and connected them to <code>HDifTil</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
May 15, 2026, by Jianjun Hu:<br/>
Changed the class type from block to model.<br/>
This is for <a href=\"https://github.com/ibpsa/modelica-ibpsa/issues/2122\">IBPSA, #2122</a>.
</li>
<li>
Nov 14, 2022, by Laura Maier:<br/>
First implementation.
</li>
</ul>
</html>"));
end GlobalPerezTiltedSurface;
