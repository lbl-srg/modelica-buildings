within Buildings.Fluid.Humidifiers.EvaporativeCoolers.Data.Pumps;
record DabFeka300 "Pump data for a Dab FEKA 300 pump"
  extends Buildings.Fluid.Movers.Data.Generic(
    final powerOrEfficiencyIsHydraulic=false,
    etaHydMet=Buildings.Fluid.Movers.BaseClasses.Types.HydraulicEfficiencyMethod.Power_VolumeFlowRate,
    power(V_flow={0.0,        2.083e-04,  4.167e-04,  6.250e-04,  8.333e-04,
                  1.042e-03,  1.250e-03,  1.458e-03,  1.667e-03,  1.875e-03,
                  2.083e-03,  2.292e-03,  2.500e-03,  2.667e-03,  2.840e-03},
           P={440, 440, 440, 440, 440,
              440, 440, 440, 440, 440,
              440, 440, 440, 440, 440}),
    pressure(V_flow={0.0,        2.083e-04,  4.167e-04,  6.250e-04,  8.333e-04,
                     1.042e-03,  1.250e-03,  1.458e-03,  1.667e-03,  1.875e-03,
                     2.083e-03,  2.292e-03,  2.500e-03,  2.667e-03,  2.840e-03},
             dp={50529.2, 49173.8, 47611.8, 45956.3, 44180.4,
                 42258.9, 40276.8, 38179.8, 36083.5, 33653.7,
                 31235.5, 28708.8, 26033.8, 23628.6, 21603.6}));
  annotation (
defaultComponentPrefixes="parameter",
defaultComponentName="per",
Documentation(info="<html>
<p>
This data record contains the performance data for a Dab FEKA 300 submersible
pump. The pressure rise versus flow rate data were digitized from the FEKA 300
performance curve in the manufacturer's datasheet, which spans flow rates from
<i>0 m3/h</i> at shut-off up to the maximum flow rate of about <i>10.2 m3/h</i>
(45 gpm). The head values in meters of water column were converted to pressure
rise in Pa using
</p>
<p align=\"center\">
<i>&Delta;p = &rho; g H</i>
</p>
<p>
with the water density <i>&rho; = 1000 kg/m<sup>3</sup></i> (as stated in the
datasheet) and the standard acceleration of gravity
<i>g = 9.80665 m/s<sup>2</sup></i>. The flow rates were converted from
<i>m<sup>3</sup>/h</i> to <i>m<sup>3</sup>/s</i>.
</p>
<p>
The digitized shut-off pressure rise of <i>50529 Pa</i> (corresponding to a
head of about <i>5.15 m</i>) agrees within about 3% with the shut-off head of
<i>5.0 m</i> listed in the tabulated curve data of the datasheet.
</p>
<p>
The datasheet does not provide electric power as a function of flow rate.
Therefore, the maximum electric power input of <i>P<sub>1</sub> = 440 W</i>
from the datasheet's electrical data table was used, and it was assumed to be
constant across the whole flow range.
</p>
<h4>References</h4>
<p>
<a href=\"https://webbsonline.com/media/ecom/prodpdf/60191732_NOVA-FEKA_TS_ENG-AMREG.pdf\">
NOVA-FEKA Submersible Pumps datasheet</a>, DAB PUMPS, document
60191732 - 10/2019.
</p>
</html>", revisions="<html>
<ul>
<li>
December 15, 2026, by Weiping Huang:<br/>
First implementation.
</li>
</ul>
</html>"));
end DabFeka300;
