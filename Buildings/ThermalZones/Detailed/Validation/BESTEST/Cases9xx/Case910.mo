within Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases9xx;
model Case910 "Case 900, but the window has an overhang"
  extends Buildings.ThermalZones.Detailed.Validation.BESTEST.Cases9xx.Case900(
  nConExtWin=2,
  roo(
     datConExtWin(
      layers={matExtWal, matExtWal},
      each A=4*2.7,
      glaSys={window600, window600},
      each wWin=3,
      each hWin=2,
      each fFra=1e-10,
      each til=Z_,
      each azi=S_,
      ove(
        wR={4.5, 0.5},
        wL={0.5, 4.5},
        each dep=1,
        each gap=0.5))),
   staRes(
    annualHea(Min=1.648*3.6e9, Max=2.163*3.6e9, Mean=1.971*3.6e9),
    annualCoo(Min=-1.191*3.6e9, Max=-1.490*3.6e9, Mean=-1.374*3.6e9),
    peakHea(Min=2.469*1000, Max=2.799*1000, Mean=2.648*1000),
    peakCoo(Min=-2.081*1000, Max=-2.722*1000, Mean=-2.306*1000)),
   heaCri(lowerLimit=1.56*3.6e9, upperLimit=2.3*3.6e9),
   cooCri(lowerLimit=-0.86*3.6e9, upperLimit=-2*3.6e9));

  annotation (__Dymola_Commands(file="modelica://Buildings/Resources/Scripts/Dymola/ThermalZones/Detailed/Validation/BESTEST/Cases9xx/Case910.mos"
        "Simulate and plot"),
        experiment(
      StopTime=3.1536e+07,
      Interval=3600,
      Tolerance=1e-06),
    Documentation(
    info="<html>
<p>
This model is the case 910 of the BESTEST validation suite.
Case 910 differs from case 900 in that the window has an overhang.
</p>
<h4>Implementation</h4>
<p>
Two overhangs have been added, one for each window, because
each window only sees its own overhang.
</p>
</html>",
revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Split <code>roo.datConExtWin</code> into two south windows with <code>ove</code> extensions <code>wL={0.5, 4.5}</code> and <code>wR={4.5, 0.5}</code>, and swapped <code>cooCri.lowerLimit</code> and <code>cooCri.upperLimit</code> to match the cooling acceptance limit convention.<br/>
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
May 18, 2022, by Jianjun Hu:<br/>
First implementation of Case 910.
</li>
</ul>
</html>"));
end Case910;
