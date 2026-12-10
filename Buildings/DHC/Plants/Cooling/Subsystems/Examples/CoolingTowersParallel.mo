within Buildings.DHC.Plants.Cooling.Subsystems.Examples;
model CoolingTowersParallel
  "Example model for parallel cooling tower model"
  extends Modelica.Icons.Example;
  extends
    Buildings.DHC.Plants.Cooling.Subsystems.Examples.BaseClasses.PartialCoolingTowersSubsystem(
    redeclare Buildings.DHC.Plants.Cooling.Subsystems.CoolingTowersParallel tow(
      TAirInWB_nominal=273.15+25.55,
      TWatIn_nominal=273.15+35,
      dT_nominal=5.56,
      dpValve_nominal = 6000,
      dp_nominal = 6000,
      PFan_nominal=250,
      use_strokeTime=false),
    weaDat(final computeWetBulbTemperature=true));

   Buildings.Controls.OBC.CDL.Reals.Sources.Constant TSetLea(
    k=273.15+18)
    "Setpoint for leaving temperature"
    annotation (Placement(transformation(extent={{-80,0},{-60,20}})));
  Buildings.Controls.OBC.CDL.Reals.PIDWithReset conFan(
    k=1,
    Ti=60,
    Td=10,
    reverseActing=false,
    u_s(
      unit="K",
      displayUnit="degC"),
    u_m(
      unit="K",
      displayUnit="degC"))
    "Controller for tower fan"
    annotation (Placement(transformation(extent={{-40,0},{-20,20}})));
equation
  connect(TSetLea.y, conFan.u_s)
    annotation (Line(points={{-58,10},{-42,10}},  color={0,0,127}));
  connect(tow.TLvg, conFan.u_m)
    annotation (Line(points={{43,-47},{50,-47},{50,-20},{-30,-20},{-30,-2}},
      color={0,0,127}));
  connect(conFan.y, tow.uFanSpe)
    annotation (Line(points={{-18,10},{10,10},{10,-48},{20,-48}},
      color={0,0,127}));
  connect(weaBus.TWetBul, tow.TWetBul)
   annotation (Line(points={{-59.95,50.05},{-4,50.05},{-4,-56},{20,-56}},
    color={255,204,51},thickness=0.5),
     Text(string="%first",index=-1,extent={{-6,3},{-6,3}},
     horizontalAlignment=TextAlignment.Right));
  connect(hys.y, tow.on[1]) annotation (Line(points={{42,-190},{50,-190},{50,
          -132},{0,-132},{0,-44},{20,-44}}, color={255,0,255}));
  connect(hys.y, tow.on[2]) annotation (Line(points={{42,-190},{50,-190},{50,
          -132},{0,-132},{0,-44},{20,-44}}, color={255,0,255}));
  connect(hys.y, conFan.trigger) annotation (Line(points={{42,-190},{50,-190},{
          50,-132},{0,-132},{0,-12},{-36,-12},{-36,-2}}, color={255,0,255}));
  annotation (
    Icon(
      coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}})),
    Diagram(
      coordinateSystem(
        preserveAspectRatio=false,
        extent={{-140,-260},{140,100}})),
    experiment(
      StartTime=15552000,
      StopTime=15724800,
      Tolerance=1e-06),
    __Dymola_Commands(
      file="modelica://Buildings/Resources/Scripts/Dymola/DHC/Plants/Cooling/Subsystems/Examples/CoolingTowersParallel.mos"
      "Simulate and Plot"),
    Documentation(
      info="<html>
<p>This model validates the parallel connected cooling tower subsystem in
<a href=\"modelica://Buildings.DHC.Plants.Cooling.Subsystems.CoolingTowersParallel\">
Buildings.DHC.Plants.Cooling.Subsystems.CoolingTowersParallel</a>.</p>
</html>",
      revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Reduced <code>PFan_nominal</code> in <code>tow</code> to keep <code>PFan_Q_flow_nominal</code> within bounds.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
August 6, 2020 by Jing Wang:<br/>
First implementation.
</li>
</ul>
</html>"));
end CoolingTowersParallel;
