within Buildings.HeatTransfer.Windows.Functions;
function winTRInteriorIrradiationExteriorShading
  "Hemispherical transmittance and back reflectance of a window system (glass and shading device) for interior irradiation with exterior shading"
  extends
    Buildings.HeatTransfer.Windows.Functions.BaseClasses.partialWindowShadingRadiation;
  output Real traRefIntIrrExtSha[3, NSta](each min=0, each max=1)
    "Hemispherical transmittance and back reflectance of a window system (glass and shading device) for interior irradiation with exterior shading";
algorithm
  for iSta in 1:NSta loop
    traRefIntIrrExtSha[TRA, iSta] := traRef[TRA, N, 1, HEM, iSta]*traRefShaDev[1, 2]/(1 -
      traRefShaDev[2, 2]*traRef[Ra, 1, N, HEM, iSta]) "Equation (A.4.95)";
    traRefIntIrrExtSha[Rb, iSta] := traRef[Rb, N, 1, HEM, iSta] + traRef[TRA, N, 1, HEM, iSta]*
      traRefShaDev[2, 2]*traRef[TRA, 1, N, HEM, iSta]/(1 - traRef[Ra, 1, N, HEM, iSta]*traRefShaDev[2, 2])
      "Equation (A.4.97)";
    traRefIntIrrExtSha[Ra, iSta] := 0 "Dummy value";
  end for;
  annotation (Documentation(info="<html>
<p>
This function computes hemispherical transmittance and back reflectance of a window for interior irradiation with exterior shading.
Pane <code>1</code> is facing the outside and pane <code>N</code> is facing the room.
The variables are
</p>
<pre>
traRefIntIrrExtSha[1]: Transmittance;
traRefIntIrrExtSha[2]: Dummy value;
traRefIntIrrExtSha[3]: Back reflectance
</pre>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Used glass-side shade transmittance <code>traRefShaDev[1, 2]</code> and reflectance <code>traRefShaDev[2, 2]</code> for interior irradiation striking the exterior shade, and corrected the index documentation of <code>traRefIntIrrExtSha</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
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
end winTRInteriorIrradiationExteriorShading;
