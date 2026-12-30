within Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Munters;
record CELdek7090dash15slash100mm
  "Data for CELdek 7090-15/100mm rigid media pad"
  extends Buildings.Fluid.Humidifiers.EvaporativeCoolers.RigidMediaPads.Data.Generic(
    final efficiency(
      v={0,0.5,1,1.5,2,2.5,3,3.5,4,5,10},
      eta={0.836,0.815,0.768,0.73,0.699,0.672,0.649,0.628,0.61,0.551,0.364}),
    final dp_nominal=173.84,
    final v_nominal=4.5,
    final n=1.9259);

  annotation (defaultComponentPrefixes="parameter",
    defaultComponentName="per",
    Documentation(info="<html>
<p>
This data record contains performance data for a CELdek 7090-15/100mm evaporative
pad from Munters.
</p>
<p>
The data points are digitized from the Munters CELdek 7090-15 Evaporative Pad
Specification Sheet. Data points for pressure drop were extracted from the graph for
air velocities between <i>0.74 - 4.5 m/s</i>. An equation of the following form was
fitted into the pressure drop data points:
</p>
<p align=\"center\">
<i>dp = a v<sup>n</sup></i>
</p>
<p>
We found <i>a = 9.5970</i> and <code>n = 1.9259</code>. By setting the nominal air
velocity <code>v_nominal = 4.5 m/s</code> and plug this into the fitted equation, the
nominal pressure drop <code>dp_nominal = 173.84 Pa</code>. Only
<code>dp_nominal</code>, <code>v_nominal</code>, and the flow exponent for pressure
drop <code>n</code> are included in this data record.
</p>
<p>
Data points for saturation efficiency were extracted from the graph for air
velocities between <i>0.5 - 4 m/s</i>. An equation of the following form was fitted
into the saturation efficiency data points:
</p>
<p align=\"center\">
<i>&eta; = e<sup>-b (v - c)</sup></i>
</p>
<p>
We found <i>b = 0.08318623</i> and <i>c = -2.15514767</i>. This fitted equation was
used to calculate the saturation efficiency for air velocities at <i>0 m/s</i>,
<i>5 m/s</i>, and <i>10 m/s</i>. These additional saturation efficiency values were
then added to the original set of saturation efficiency data points in this data
record.
</p>
<h4>References</h4>
<p>
<a href=\"https://munters.sies.si/images/pdf/celdek7090.pdf\">Munters CELdek 7090-15
Evaporative Pad Specification Sheet</a>, July 26, 2026.
</p>
</html>",
      revisions="<html>
<ul>
<li>
July 08, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end CELdek7090dash15slash100mm;
