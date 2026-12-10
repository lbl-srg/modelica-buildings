within Buildings.HeatTransfer.Windows.Functions;
function glassAbsExteriorIrradiationInteriorShading
  "Angular and hemispherical absorptance of each glass pane for exterior irradiation with interior shading"
  input Real absExtIrrNoSha[N, HEM, NSta](each min=0, each max=1)
    "Absorptance for exterior irradiation without shading";
  extends
    Buildings.HeatTransfer.Windows.Functions.BaseClasses.partialWindowShadingRadiation;
  output Real absExtIrrNoShaIntSha[N, HEM, NSta](each min=0, each max=1)
    "Angular and hemispherical absorptance of each glass pane for exterior irradiation with interior shading";

protected
  constant Real SMALL=Modelica.Constants.small "Small value";
  Real fac;
  Real absFro "Front (outside-facing) absorptance";
  Real absBac "Back (room-facing) absorptance";
  Real deno1 "Denominator";
  Real deno2 "Denominator";
  Integer i "Index of glass pane";

algorithm
  for iSta in 1:NSta loop
    for iD in 1:HEM loop
      i := 1;
      fac := if 1 - traRef[Rb, N, 1, HEM, iSta]*refIntShaDev < SMALL then 0
        else traRef[TRA, 1, N, iD, iSta]*refIntShaDev/(1 - traRef[Rb, N, 1, HEM, iSta]*
          refIntShaDev) "Equation (A.4.90)";
      absBac := 1 - traRef[TRA, i, i, HEM, iSta] - traRef[Rb, i, i, HEM, iSta]
        "Equation (A.4.81b)";

      if N >= 2 then
        deno2 := 1 - traRef[Rb, i, 1, HEM, iSta]*traRef[Ra, i + 1, N, HEM, iSta];
        absExtIrrNoShaIntSha[i, iD, iSta] := absExtIrrNoSha[i, iD, iSta] +
          (if deno2 < SMALL then 0 else fac*traRef[TRA, N, i + 1, HEM, iSta]*absBac/deno2)
          "Equation (A.4.90)";

        for i in 2:N - 1 loop
          absFro := 1 - traRef[TRA, i, i, HEM, iSta] - traRef[Ra, i, i, HEM, iSta]
            "Equation (A.4.81a)";
          absBac := 1 - traRef[TRA, i, i, HEM, iSta] - traRef[Rb, i, i, HEM, iSta]
            "Equation (A.4.81b)";
          deno1 := 1 - traRef[Ra, i, N, HEM, iSta]*traRef[Rb, i - 1, 1, HEM, iSta];
          deno2 := 1 - traRef[Rb, i, 1, HEM, iSta]*traRef[Ra, i + 1, N, HEM, iSta];
          absExtIrrNoShaIntSha[i, iD, iSta] := absExtIrrNoSha[i, iD, iSta] + fac*(
            (if deno1 < SMALL then 0 else traRef[TRA, N, i, HEM, iSta]*
              traRef[Rb, i - 1, 1, HEM, iSta]*absFro/deno1) +
            (if deno2 < SMALL then 0 else traRef[TRA, N, i + 1, HEM, iSta]*
              absBac/deno2)) "Equation (A.4.90)";
        end for;

        i := N;
        absFro := 1 - traRef[TRA, i, i, HEM, iSta] - traRef[Ra, i, i, HEM, iSta]
          "Equation (A.4.81a)";
        absBac := 1 - traRef[TRA, i, i, HEM, iSta] - traRef[Rb, i, i, HEM, iSta]
          "Equation (A.4.81b)";
        deno1 := 1 - traRef[Ra, i, N, HEM, iSta]*traRef[Rb, i - 1, 1, HEM, iSta];
        absExtIrrNoShaIntSha[i, iD, iSta] := absExtIrrNoSha[i, iD, iSta] + fac*(
          (if deno1 < SMALL then 0 else traRef[TRA, N, i, HEM, iSta]*
            traRef[Rb, i - 1, 1, HEM, iSta]*absFro/deno1) + absBac)
          "Equation (A.4.90)";

      else
        absExtIrrNoShaIntSha[i, iD, iSta] := absExtIrrNoSha[i, iD, iSta] + fac*absBac
          "Equation (A.4.90)";
      end if;
    end for;
  end for;

  annotation (Documentation(info="<html>
<p>
This function computes angular and hemispherical absorptance of each glass pane for exterior irradiation with interior shading.
Pane <code>1</code> is facing the outside and pane <code>N</code> is facing the room.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Used hemispherical absorptance at index <code>HEM</code> for diffuse radiation reflected from the interior shade and added inter-pane multiple-reflection denominators.<br/>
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
end glassAbsExteriorIrradiationInteriorShading;
