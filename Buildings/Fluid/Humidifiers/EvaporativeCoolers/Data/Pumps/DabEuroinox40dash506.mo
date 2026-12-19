within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps;
record DabEuroinox40dash506 "Pump data for a Dab EUROINOX 40/506 pump"
  extends Buildings.Fluid.Movers.Data.Generic(
    final powerOrEfficiencyIsHydraulic=false,
    etaHydMet=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod.Power_VolumeFlowRate,
    power(V_flow={0.0,        1.111e-04,  2.222e-04,  3.333e-04,  4.444e-04,
                  5.556e-04,  6.667e-04,  7.778e-04,  8.889e-04,  1.000e-03,
                  1.111e-03,  1.222e-03,  1.305e-03},
           P={1300, 1300, 1300, 1300, 1300,
              1300, 1300, 1300, 1300, 1300,
              1300, 1300, 1300}),
    pressure(V_flow={0.0,        1.111e-04,  2.222e-04,  3.333e-04,  4.444e-04,
                     5.556e-04,  6.667e-04,  7.778e-04,  8.889e-04,  1.000e-03,
                     1.111e-03,  1.222e-03,  1.305e-03},
             dp={564583, 545530, 525636, 507704, 491734,
                 474922, 443541, 412160, 376856, 337349,
                 297001, 265237, 217147}));
  annotation (
defaultComponentPrefixes="parameter",
defaultComponentName="per",
Documentation(info="<html>
<p>
This data record contains the performance data for a Dab EUROINOX 40/506
centrifugal pump. The pressure rise versus flow rate data were digitized from
the EUROINOX 40/506 performance curve on page 2 of the manufacturer's data
sheet, which spans flow rates from <i>0 m3/h</i> at shut-off up to the maximum
flow rate of about <i>4.7 m3/h</i>. The head values in meters of water column
were converted to pressure rise in Pa using
</p>
<p align=\"center\">
<i>&Delta;p = &rho; g H</i>
</p>
<p>
with the water density <i>&rho; = 1000 kg/m<sup>3</sup></i> and the standard
acceleration of gravity <i>g = 9.80665 m/s<sup>2</sup></i>. The flow rates were
converted from <i>m<sup>3</sup>/h</i> to <i>m<sup>3</sup>/s</i>.
</p>
<p>
The data sheet does not provide electric power as a function of flow rate.
Therefore, the electric power input of <i>P = 1300 W</i> was used, and it was
assumed to be constant across the whole flow range.
</p>
<h4>References</h4>
<p>
<a href=\"https://dabpumps.us/sites/dabpumps.us/files/2021-08/EUROINOX%20Data%20sheets.pdf\">
EUROINOX Data sheets</a>, DAB PUMPS.
</p>
</html>", revisions="<html>
<ul>
<li>
December 15, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end DabEuroinox40dash506;
