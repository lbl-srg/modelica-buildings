within Buildings.ThermalZones.ISO13790.Validation.BESTEST.Cases6xx;
model Case620 "Case 600, but with windows on east and west side walls"
  extends Buildings.ThermalZones.ISO13790.Validation.BESTEST.Cases6xx.Case600(
    zonHVAC(
      AWin={0, 6, 0, 6},
      AWal={21.6, 10.2, 21.6, 10.2}));
 annotation(experiment(
      StopTime=31536000,
      Interval=3600,
      Tolerance=1e-06),
  __Dymola_Commands(file=
  "modelica://Buildings/Resources/Scripts/Dymola/ThermalZones/ISO13790/Validation/BESTEST/Cases6xx/Case620.mos"
        "Simulate and plot"), Documentation(info="<html>
<p>
This model is the case 620 of the BESTEST validation suite.
Case 620 differs from case 600 in that the west and east facing walls
have a window, but there is no window in the south facing wall.
</p>
</html>", revisions="<html><ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Updated net opaque wall areas <code>zonHVAC.AWal</code> for the east, south, and west orientations.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
Mar 2, 2024, by Alessandro Maccarini:<br/>
First implementation.
</li>
</ul></html>"));
end Case620;
