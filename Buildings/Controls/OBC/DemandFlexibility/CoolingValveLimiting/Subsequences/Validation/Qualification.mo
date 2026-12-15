within Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Validation;
model Qualification "Qualification"

  Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Qualification
    qua(
    nAHU=5,
    TZonMax=fill(301.15, 5),
    RHumMax=fill(0.65, 5),
    TZonHys(displayUnit="K") = 0.5,
    RHumHys=0.02)
    annotation (Placement(transformation(extent={{40,-40},{80,40}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TZon12[2](k={273.15 + 22,
        273.15 + 24})
    "Zone temperature values for the air handling unit number 1 and 2"
    annotation (Placement(transformation(extent={{-140,200},{-120,220}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Sin TZon3(
    amplitude=2,
    freqHz=1/86400,
    phase=1.5707963267949,
    offset=301.15)
    "Zone temperature for the air handling unit number 3, oscillating around the maximum zone temperature"
    annotation (Placement(transformation(extent={{-140,160},{-120,180}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TZon45[2](k={273.15 + 22,
        273.15 + 23})
    "Zone temperature values for the air handling unit number 4 and 5"
    annotation (Placement(transformation(extent={{-140,120},{-120,140}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant RHum123[3](k={0.45,0.4,0.5})
    "Relative humidity values for the air handling unit number 1 through 3"
    annotation (Placement(transformation(extent={{-140,60},{-120,80}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Sin RHum4(
    amplitude=0.1,
    freqHz=1/86400,
    phase=3.1415926535898,
    offset=0.65)
    "Relative humidity for the air handling unit number 4, oscillating around the maximum relative humidity"
    annotation (Placement(transformation(extent={{-140,20},{-120,40}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant RHum5(k=0.42)
    "Relative humidity for the air handling unit number 5"
    annotation (Placement(transformation(extent={{-140,-20},{-120,0}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant noFau1(k=false)
    "The air handling unit number 1 is not faulted"
    annotation (Placement(transformation(extent={{-140,-80},{-120,-60}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant fau2(k=true)
    "The air handling unit number 2 is faulted"
    annotation (Placement(transformation(extent={{-140,-120},{-120,-100}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant noFau34[2](k=fill(false, 2))
    "The air handling unit number 3 and 4 are not faulted"
    annotation (Placement(transformation(extent={{-140,-160},{-120,-140}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.Pulse fau5(
    width=0.5,
    period=43200)
    "Fault signal of the air handling unit number 5, alternating between faulted and not faulted"
    annotation (Placement(transformation(extent={{-140,-200},{-120,-180}})));
equation
  connect(TZon12.y, qua.TZon[1:2]) annotation (Line(points={{-118,210},{24,210},
          {24,22},{38,22}}, color={0,0,127}));
  connect(TZon3.y, qua.TZon[3]) annotation (Line(points={{-118,170},{24,170},{
          24,24},{38,24}}, color={0,0,127}));
  connect(TZon45.y, qua.TZon[4:5]) annotation (Line(points={{-118,130},{24,130},
          {24,26},{38,26}}, color={0,0,127}));
  connect(RHum123.y, qua.RHum[1:3]) annotation (Line(points={{-118,70},{16,70},
          {16,-2},{38,-2}}, color={0,0,127}));
  connect(RHum4.y, qua.RHum[4]) annotation (Line(points={{-118,30},{16,30},{16,
          1},{38,1}}, color={0,0,127}));
  connect(RHum5.y, qua.RHum[5]) annotation (Line(points={{-118,-10},{16,-10},{
          16,3},{38,3}}, color={0,0,127}));
  connect(noFau1.y, qua.uAhuFau[1]) annotation (Line(points={{-118,-70},{8,-70},
          {8,-27},{38,-27}}, color={255,0,255}));
  connect(fau2.y, qua.uAhuFau[2]) annotation (Line(points={{-118,-110},{8,-110},
          {8,-26},{38,-26}}, color={255,0,255}));
  connect(noFau34.y, qua.uAhuFau[3:4]) annotation (Line(points={{-118,-150},{8,
          -150},{8,-23},{38,-23}}, color={255,0,255}));
  connect(fau5.y, qua.uAhuFau[5]) annotation (Line(points={{-118,-190},{8,-190},
          {8,-21},{38,-21}}, color={255,0,255}));
  annotation (experiment(StopTime=86400, Interval=1, Tolerance=1e-06),
  __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/Controls/OBC/DemandFlexibility/CoolingValveLimiting/Subsequences/Validation/Qualification.mos"
    "Simulate and plot"),
  Documentation(info="<html>
<p>
This example validates
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Qualification\">
Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Subsequences.Qualification</a>.
</p>
<p>
Five air handling units are simulated:
</p>
<ul>
<li>
Air handling unit 1 is not faulted and its zone temperature and relative
humidity are below the maximum values. It is qualified at all times.
</li>
<li>
Air handling unit 2 is faulted at all times. It is not qualified
at any time.
</li>
<li>
The zone temperature of air handling unit 3 oscillates around the
maximum zone temperature. Its qualification switches between
qualified and not qualified.
</li>
<li>
The relative humidity of air handling unit 4 oscillates around the
maximum relative humidity. Its qualification switches between
qualified and not qualified.
</li>
<li>
Air handling unit 5 alternates between being faulted and not being
faulted. Its qualification switches between qualified and not qualified.
</li>
</ul>
</html>", revisions="<html>
<ul>
<li>
December 8, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=false,extent={{-100,-100},{100,100}}),
        graphics={
        Ellipse(lineColor = {75,138,73},
                fillColor={255,255,255},
                fillPattern = FillPattern.Solid,
                extent = {{-100,-100},{100,100}}),
        Polygon(lineColor = {0,0,255},
                fillColor = {75,138,73},
                pattern = LinePattern.None,
                fillPattern = FillPattern.Solid,
                points = {{-36,60},{64,0},{-36,-60},{-36,60}})}),
    Diagram(coordinateSystem(preserveAspectRatio=false,
      extent={{-180,-240},{180,240}})));
end Qualification;