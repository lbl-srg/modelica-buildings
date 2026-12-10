within Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases9xx;
model Case950
  "Case 900, but cooling based on schedule, night venting, and no heating"
  extends Case900(
    TSetHea(table=[0, 273.15 -200]),
    TSetCoo(table=[      0, 273.15+100;
                    7*3600, 273.15+100;
                    7*3600, 273.15+27;
                   18*3600, 273.15+27;
                   18*3600, 273.15+100;
                   24*3600, 273.15+100]),
    staRes(
      annualHea(Min=0*3.6e9, Max=0*3.6e9, Mean=0*3.6e9),
      annualCoo(Min=-0.586*3.6e9, Max=-0.707*3.6e9, Mean=-0.634*3.6e9),
      peakHea(Min=0*1000, Max=0*1000, Mean=0*1000),
      peakCoo(Min=-2.054*1000, Max=-2.388*1000, Mean=-2.268*1000)),
    gaiHea(k=0),
    multiSum(nu=2),
    res(
      m_flow_nominal=0.5,
      dp_nominal=1,
      linearized=true),
   heaCri(lowerLimit=0*3.6e9, upperLimit=0*3.6e9),
   cooCri(lowerLimit=-0.43*3.6e9, upperLimit=-1.52*3.6e9));

  BaseClasses.DaySchedule vent(table=[      0, -1700/3600;
                                       7*3600, -1700/3600;
                                       7*3600,          0;
                                      18*3600,          0;
                                      18*3600, -1700/3600;
                                      24*3600, -1700/3600])
    "Ventilation air flow rate"
    annotation (Placement(transformation(extent={{-88,-68},{-80,-60}})));
equation
  connect(multiSum.u[2], vent.y[1]) annotation (Line(
      points={{-78,-74},{-76,-74},{-76,-64},{-79.2,-64}},
      color={0,0,127},
      smooth=Smooth.None));
    annotation (
              __Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/ThermalZones/Detailed/Validation/BESTEST/Cases9xx/Case950.mos"
        "Simulate and plot"),
        experiment(
      StopTime=3.1536e+07,
      Interval=3600,
      Tolerance=1e-06),
    Documentation(revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Changed <code>vent.table</code> to 1700 m3/h because <code>density.d</code> already accounts for site barometric pressure, and configured <code>res</code> for the night-ventilation flow rate.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
May 12, 2023, by Jianjun Hu:<br/>
Added test acceptance criteria limits.
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/3396\">issue 3396</a>.
</li> 
<li>
May 12, 2022, by Jianjun Hu:<br/>
Changed the ventilation fan capacity from 1703.16 m3/h to 1700 m3/h and consider the adjustment
for the altitude, eventually to be 1409 m3/h.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/3005\">#3005</a>.
</li>
<li>
July 16, 2012, by Michael Wetter:<br/>
Revised implementation to extend from base case to avoid duplicate code.
Merged model into the Buildings library.
</li>
<li>
June 5, 2012, by Sebastian Vock and Rafael Velazquez:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
This model is used for the test case 950 of the BESTEST validation suite.
Case950 is the same as Case900, but with the following modifications:
</p>
<ul>
<li>
From 1800 hours to 0700 hours, vent fan = on
</li>
<li>
From 0700 hours to 1800 hours, vent fan = off
</li>
<li>
Heating is always off
</li>
<li>
From 0700 hours to 1800 hours, cooling is on if zone temperature &gt; 27&deg;C,
otherwise cool = off.
</li>
<li>
From 1800 hours to 0700 hours, cooling is always off.
</li>
<li>
Ventilation fan capacity is 1700 m<sup>3</sup>/h at site altitude in addition to the specified
infiltration rate.
</li>
<li>
No waste heat from fan.
</li>
</ul>
</html>"));
end Case950;
