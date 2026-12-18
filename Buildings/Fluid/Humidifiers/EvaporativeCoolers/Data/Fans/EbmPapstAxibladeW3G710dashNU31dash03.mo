within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Fans;
record EbmPapstAxibladeW3G710dashNU31dash03
  "Fan data for ebm-papst AxiBlade W3G 710-NU31-03 axial fan"
  extends Buildings.Fluid.Movers.Data.Generic(
    final powerOrEfficiencyIsHydraulic=false,
    etaHydMet=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod.Power_VolumeFlowRate,
    power(V_flow={4.3069, 4.5861, 4.8653, 5.1444,
                   5.4236, 5.6479, 5.8722, 6.0965,
                   6.3208, 6.5177, 6.7146, 6.9115,
                   7.1083},
               P={  3800.0, 3719.9, 3617.9, 3498.4,
                    3366.0, 3242.7, 3098.7, 2941.8,
                    2780.0, 2633.8, 2479.6, 2318.0,
                    2150.0}),
    pressure(V_flow={4.3069, 4.5861, 4.8653, 5.1444,
                      5.4236, 5.6479, 5.8722, 6.0965,
                      6.3208, 6.5177, 6.7146, 6.9115,
                      7.1083},
                 dp={  420.0, 396.5, 368.0, 335.6,
                       300.0, 267.4, 230.2, 190.4,
                       150.0, 114.2,  77.3,  39.2,
                         0.0}));

  annotation (
defaultComponentPrefixes="parameter",
defaultComponentName="per",
Documentation(info="<html>
<p>
Fan performance data for the ebm-papst AxiBlade axial fan
W3G 710-NU31-03.
</p>
<p>
The pressure rise versus flow rate data and the electric power data are
for the 100% speed curve of the fan, which corresponds to the operating
points 1 to 4 in the data sheet, i.e. a rotational speed of
<i>1680 min<sup>-1</sup></i> at <i>400 V</i> and <i>50 Hz</i>,
three-phase.
The data points at these operating points are taken directly from the
measured values in the data sheet, which are:
</p>
<table summary=\"summary\" border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Operating point</th><th>V&#775; [m<sup>3</sup>/h]</th>
    <th>V&#775; [m<sup>3</sup>/s]</th><th>&Delta;p [Pa]</th>
    <th>P<sub>el</sub> [W]</th></tr>
<tr><td>4</td><td>15505</td><td>4.3069</td><td>420</td><td>3800</td></tr>
<tr><td>3</td><td>19525</td><td>5.4236</td><td>300</td><td>3366</td></tr>
<tr><td>2</td><td>22755</td><td>6.3208</td><td>150</td><td>2780</td></tr>
<tr><td>1</td><td>25590</td><td>7.1083</td><td>0</td><td>2150</td></tr>
</table>
<p>
The intermediate data points between these four operating points were
obtained by digitizing the 100% speed fan curve on page 8 of the data
sheet and interpolating the pressure rise with a monotonic cubic
interpolation that passes exactly through the four operating points.
The electric power at the intermediate data points, which is not shown
in the curve, was interpolated with the same monotonic cubic
interpolation based on the four electric power values given in the data
sheet, i.e. <i>2150 W</i>, <i>2780 W</i>, <i>3366 W</i>, and <i>3800 W</i>
at the operating points 1, 2, 3, and 4, respectively.
The electric power in the data sheet is the power consumption
<i>P<sub>ed</sub></i>, therefore
<code>powerOrEfficiencyIsHydraulic=false</code> is set in this record.
</p>
<p>
The portion of the fan curve to the left of the highest pressure point,
where the pressure rise increases as the flow rate decreases, is not
included in this data record to ensure convergence, following the same
consideration as described in the documentation of
<a href=\"modelica://Buildings.Fluid.Movers.Data.Fans.Greenheck\">
Buildings.Fluid.Movers.Data.Fans.Greenheck</a>.
</p>
<h4>References</h4>
<p>
<a href=\"https://ebmpapst.se/sv/dat/media_manager/pid/3342/product-documents/Data_sheet_US_-_W3G710NU3103_KM289792_.pdf\">
ebm-papst AxiBlade EC axial fan W3G 710-NU31-03 data sheet</a>,
ebm-papst Mulfingen GmbH &amp; Co. KG, Item no. 57489-5-9980,
Change 289792, approved 2024-02-20.
</p>
</html>",
revisions="<html>
<ul>
<li>
December 15, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end EbmPapstAxibladeW3G710dashNU31dash03;
