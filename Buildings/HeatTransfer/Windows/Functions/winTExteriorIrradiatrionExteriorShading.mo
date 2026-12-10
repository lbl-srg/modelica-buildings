within Buildings.HeatTransfer.Windows.Functions;
function winTExteriorIrradiatrionExteriorShading
  "Angular and hemispherical transmittance of a window system (glass + shading device) for exterior irradiation with exterior shading"
  extends
    Buildings.HeatTransfer.Windows.Functions.BaseClasses.partialWindowShadingRadiation;
  output Real traExtIrrExtSha[HEM, NSta](each min=0, each max=1)
    "Angular and hemispherical transmittance of a window system (glass + shading device) for exterior irradiation with exterior shading";

protected
  Real c;

algorithm
  for iSta in 1:NSta loop
    for iD in 1:HEM loop
      c := traExtShaDev*(1 + traRef[Ra, 1, N, iD, iSta]*traRefShaDev[2, 2]/
           (1 - traRef[Ra, 1, N, HEM, iSta]*traRefShaDev[2, 2])) "Equation (A.4.88a)";
      traExtIrrExtSha[iD, iSta] := c*traRef[TRA, 1, N, iD, iSta]
        "Equation (A.4.88c)";
     end for;
  end for;

  annotation (Documentation(info="<html>
<p>
This function computes the angular and hemispherical transmittance of a window system (glass + shading device) for exterior irradiation with exterior shading.
Pane <code>1</code> is facing outside and pane <code>N</code> is facing the room.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Used glass-side shade reflectance <code>traRefShaDev[2, 2]</code> instead of air-side reflectance <code>refExtShaDev</code> for inter-reflection between the exterior shade and pane <code>1</code>.<br/>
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
end winTExteriorIrradiatrionExteriorShading;
