within Buildings.Electrical.AC.ThreePhasesBalanced.Interfaces;
connector Terminal_n "AC three-phase balanced terminal ('negative')"
  extends Buildings.Electrical.Interfaces.Terminal(
    redeclare replaceable package PhaseSystem = PhaseSystems.OnePhase);
  annotation (
    Diagram(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}},
        grid={2,2}), graphics={
        Text(
          extent={{-120,120},{100,60}},
          textColor={0,120,120},
          textString="%name"),
        Text(
          extent={{14,16},{114,-84}},
          textColor={255,255,255},
          textString=""),                    Polygon(
          points={{-100,50},{-100,-50},{0,-50},{0,50},{-100,50}},
          lineColor={0,120,120},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}),
    Icon(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}},
        grid={2,2}), graphics={           Text(
          extent={{-60,60},{60,-60}},
          textColor={255,255,255},
          textString=""),                    Polygon(
          points={{-100,100},{-100,-100},{100,-100},{100,100},{-100,100}},
          lineColor={0,120,120},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}),
    defaultComponentName="term_n",
    Documentation(info="<html>
<p>Electric connector with a vector of negative pins.</p>
</html>", revisions="<html>
<ul>
<li>
December 5, 2026, by Michael Wetter:<br/>
Corrected <code>defaultComponentName</code> from <code>term_p</code>
to <code>term_n</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4893\">Buildings, #4893</a>.
</li>
</ul>
</html>"));
end Terminal_n;