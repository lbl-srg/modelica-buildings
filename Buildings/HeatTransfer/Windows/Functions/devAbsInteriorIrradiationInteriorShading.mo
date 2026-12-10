within Buildings.HeatTransfer.Windows.Functions;
function devAbsInteriorIrradiationInteriorShading
  "Hemiperical absorptance of a shading device for interior irradiation with interior shading"
  extends
    Buildings.HeatTransfer.Windows.Functions.BaseClasses.partialWindowShadingRadiation;

  output Real absIntIrrIntShaDev[NSta](each min=0, each max=1)
    "Hemiperical absorbtance of a shading device for interior irradiation with interior shading";
protected
  Real rRho;

algorithm
  for iSta in 1:NSta loop
    rRho := traRef[Rb, N, 1, HEM, iSta]*traRefShaDev[2, 2] "Part of equation (A.4.103)";
    absIntIrrIntShaDev[iSta] := (1 - traRefShaDev[1, 1] - traRefShaDev[2, 1])
      + (1 - traRefShaDev[1, 2] - traRefShaDev[2, 2])*traRefShaDev[1, 1]
      *traRef[Rb, N, 1, HEM, iSta]/(1 - rRho)
      "Equation (4.103)";
  end for;

  annotation (Documentation(info="<html>
<p>
This function computes the hemiperical absorbtance of a shading device for interior irradiation with interior shading.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Used air-side and glass-side shade properties from <code>traRefShaDev</code> for interior irradiation.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
October 24, 2016, by Michael Wetter:<br/>
Added missing <code>each</code>.
</li>
<li>
August 7, 2015, by Michael Wetter:<br/>
Revised model to allow modeling of electrochromic windows.
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/445\">issue 445</a>.
</li>
<li>
August 29, 2010, by Wangda Zuo:<br/>
First implementation.
</li>
</ul>
</html>"));
end devAbsInteriorIrradiationInteriorShading;
