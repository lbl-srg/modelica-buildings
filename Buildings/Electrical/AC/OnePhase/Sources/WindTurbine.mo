within Buildings.Electrical.AC.OnePhase.Sources;
model WindTurbine "Simple wind turbine model"
  extends Buildings.Electrical.BaseClasses.WindTurbine.PartialWindTurbineBase(
    V_nominal(start = 110));

  replaceable package PhaseSystem =
      Buildings.Electrical.PhaseSystems.OnePhase
    constrainedby Buildings.Electrical.PhaseSystems.PartialPhaseSystem
    "Phase system"
    annotation (choicesAllMatching=true);

  parameter Real pf(min=0, max=1) = 0.9 "Power factor"
    annotation (Dialog(group="AC-Conversion"));
  parameter Real eta_DCAC(min=0, max=1) = 0.9 "Efficiency of DC/AC conversion"
    annotation (Dialog(group="AC-Conversion"));

  replaceable Interfaces.Terminal_p terminal
    constrainedby Buildings.Electrical.Interfaces.Terminal(
      redeclare replaceable package PhaseSystem = PhaseSystem)
    "Generalized terminal"
    annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
  replaceable Buildings.Electrical.AC.OnePhase.Loads.Capacitive load(
    final mode=Buildings.Electrical.Types.Load.VariableZ_P_input,
    final pf=pf,
    final P_nominal=0,
    final V_nominal=V_nominal) "Load model"
    annotation (Placement(transformation(extent={{12,-10},{32,10}})));
protected
  Modelica.Blocks.Tables.CombiTable1Ds per(
    final tableOnFile=tableOnFile,
    final table=if tableOnFile and size(table, 1) == 0 then
        fill(0.0, 2, 2)
      else
        cat(1, cat(1, [0, 0], table),
            [vOut+1E-9, 0;
             vOut+2E-9, 0]),
    final tableName=tableName,
    final fileName=fileName,
    final columns=2:2,
    final smoothness=Modelica.Blocks.Types.Smoothness.LinearSegments,
    final extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint)
    "Performance table that maps wind speed to electrical power output"
    annotation (Placement(transformation(extent={{-30,20},{-10,40}})));
  Modelica.Blocks.Sources.RealExpression powTab(
    y=if tableOnFile and (per.u < per.u_min or per.u > per.u_max)
      then 0
      else per.y[1])
    "Tabulated power with cut-in and cut-out bounds"
    annotation (Placement(transformation(extent={{-8,20},{0,40}})));
  Modelica.Blocks.Math.Gain gain(final k=scale)
    "Gain, used to allow a user to easily scale the power"
    annotation (Placement(transformation(extent={{2,20},{22,40}})));
  Buildings.Electrical.DC.Sources.BaseClasses.WindCorrection cor(
    final h=h,
    final hRef=hRef,
    final n=nWin) "Correction for wind"
    annotation (Placement(transformation(
      extent={{-10,-10},{10,10}},
      origin={-50,30})));
  Modelica.Blocks.Math.Gain gain_DCAC(final k=eta_DCAC)
    "Gain that represents the DC/AC conversion losses"
    annotation (Placement(
        transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={52,0})));
initial equation
  if not tableOnFile then
    assert(abs(table[1,2]) < Modelica.Constants.eps,
      "First data point of performance table must be at cut-in wind speed,
       and be equal to 0 Watts.
       Received + " + String(table[1,1]) + " m/s with " + String(table[1,2]) + " Watts");
  end if;
equation
  assert(gain.y >= -1e-5, "Wind power must be non-negative.");
  connect(powTab.y, gain.u) annotation (Line(
      points={{0.4,30},{0,30}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(vWin, cor.vRef) annotation (Line(
      points={{1.77636e-15,120},{1.77636e-15,90},{-70,90},{-70,30},{-62.2,30}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(cor.vLoc, per.u) annotation (Line(
      points={{-39,30},{-32,30}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(load.terminal, terminal) annotation (Line(
      points={{12,0},{-100,0}},
      color={0,120,120},
      smooth=Smooth.None));
  connect(gain_DCAC.y, load.Pow) annotation (Line(
      points={{41,0},{32,0}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(gain.y, gain_DCAC.u) annotation (Line(
      points={{23,30},{80,30},{80,0},{64,0}},
      color={0,0,127},
      smooth=Smooth.None));
  connect(gain_DCAC.y, P) annotation (Line(
      points={{41,0},{36,0},{36,60},{110,60}},
      color={0,0,127},
      smooth=Smooth.None));
  annotation (
    defaultComponentName="winTur",
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
        graphics={
        Rectangle(
          extent={{-100,102},{100,-98}},
          pattern=LinePattern.None,
          fillColor={202,230,255},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Rectangle(
          extent={{42,46},{46,-52}},
          fillColor={233,233,233},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Rectangle(
          extent={{-42,14},{-38,-84}},
          fillColor={233,233,233},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Polygon(
          points={{-44,12},{-26,-40},{-38,16},{-44,12}},
          smooth=Smooth.None,
          fillColor={222,222,222},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Polygon(
          points={{-38,12},{8,46},{-42,18},{-38,12}},
          smooth=Smooth.None,
          fillColor={222,222,222},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Polygon(
          points={{-42,12},{-90,40},{-38,18},{-42,12}},
          smooth=Smooth.None,
          fillColor={222,222,222},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Polygon(
          points={{40,44},{100,40},{42,50},{40,44}},
          smooth=Smooth.None,
          fillColor={222,222,222},
          fillPattern=FillPattern.Solid,
          lineColor={0,0,0}),
        Polygon(
          points={{-21,-17},{27,17},{-25,-11},{-21,-17}},
          smooth=Smooth.None,
          fillColor={222,222,222},
          fillPattern=FillPattern.Solid,
          origin={29,69},
          rotation=90,
          lineColor={0,0,0}),
        Polygon(
          points={{24,-14},{-20,22},{26,-8},{24,-14}},
          smooth=Smooth.None,
          fillColor={222,222,222},
          fillPattern=FillPattern.Solid,
          origin={32,20},
          rotation=90,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-46,20},{-34,8}},
          lineColor={0,0,0},
          fillColor={222,222,222},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{38,52},{50,40}},
          lineColor={0,0,0},
          fillColor={222,222,222},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-42,134},{-20,108}},
          textColor={0,0,127},
          textString="v"),
        Text(
          extent={{100,100},{122,74}},
          textColor={0,0,127},
          textString="P")}),
    Documentation(info="<html>
<p>
Model of a wind turbine whose power is computed as a function of wind-speed as defined in a table.
</p>
<p>
Input to the model is the local wind speed.
The model requires the specification of a table that maps wind speed in meters per second to generated
power <i>P<sub>t</sub></i> in Watts.
The model has a parameter called <code>scale</code> with a default value of one
that can be used to scale the power generated by the wind turbine.
The generated active electrical power is
<p align=\"center\" style=\"font-style:italic;\">
P = P<sub>t</sub> scale &eta;<sub>DCAC</sub>
</p>
<p>
where <i>&eta;<sub>DCAC</sub></i> is the efficiency of the conversion of the DC electrical power to AC.
For example, the following specification (with default <code>scale=1</code>) of a wind turbine
</p>
<pre>
  WindTurbine_Table tur(
    table=[3.5, 0;
           5.5,   100;
           12, 900;
           14, 1000;
           25, 1000]) \"Wind turbine\";
</pre>
<p>
yields the performance shown below. In this example, the cut-in wind speed is <i>3.5</i> meters per second,
and the cut-out wind speed is <i>25</i> meters per second,
as entered by the first and last entry of the wind speed column.
Below and above these wind speeds, the generated power is zero.
</p>
<p align=\"center\">
<img alt=\"alt-image\" src=\"modelica://Buildings/Resources/Images/Electrical/DC/Sources/WindTurbine_Table.png\"/>
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Connected output <code>P</code> to <code>gain_DCAC.y</code> so DC/AC conversion
losses are included in reported AC power, and set <code>HoldLastPoint</code>
extrapolation with zero power outside <code>[per.u_min, per.u_max]</code> when
<code>tableOnFile</code> is true.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
January 29, 2019, by Michael Wetter:<br/>
Added <code>replaceable</code> for terminal.
</li>
<li>
February 26, 2016, by Michael Wetter:<br/>
In load, set <code>P_nominal = 0</code> as it is not used.
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/426\">issue 426</a>.
</li>
<li>
August 5, 2014, by Marco Bonvini:<br/>
Revised documentation.
</li>
</ul>
</html>"));
end WindTurbine;
