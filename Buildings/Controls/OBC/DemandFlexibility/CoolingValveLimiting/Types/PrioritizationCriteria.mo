within Buildings.Controls.OBC.DemandFlexibility.CoolingValveLimiting.Types;
type PrioritizationCriteria = enumeration(
    CurrentValvePosition "Prioritize air handling units by current cooling coil valve position",
    FanSize "Prioritize air handling units by supply fan size")
  "Prioritization criteria"
  annotation (Documentation(revisions="<html>
<ul>
<li>
December 23, 2026, by Weiping Huang and Liam Cochrane:<br/>
First implementation.
</li>
</ul>
</html>", info="<html>
<p>
Enumeration to define the cooling valve limiting prioritization criteria.
Possible values are:
</p>
<table border=\"1\" summary=\"Explanation of the enumeration\">
<tr>
<th>Enumeration</th>
<th>Description</th></tr>
<tr><td><code>CurrentValvePosition</code></td>
<td>
Prioritize air handling units by current cooling coil valve position.
</td></tr>
<tr><td><code>FanSize</code></td>
<td>
Prioritize air handling units by supply fan size.
</td></tr>
</table>
</html>"));
