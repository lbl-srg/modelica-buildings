within Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data;
record Generic_epsNTU
  "Generic data record for a CDU that uses the epsilon-NTU method to compute the thermal performance"
  extends Modelica.Icons.Record;

  parameter Modelica.Units.SI.HeatFlowRate Q_flow_nominal(max=0)
    "Nominal heat flow rate (negative as it is for cooling)"
    annotation (Dialog(group="Nominal thermal performance"));
  parameter Modelica.Units.SI.TemperatureDifference TApp_nominal(min=0)
    "Approach temperature on IT loop side (outlet to rack minus inlet from cooling plant)"
    annotation (Dialog(group="Nominal thermal performance"));
  parameter Modelica.Units.SI.Temperature TRacOut_nominal
    "Outlet temperature to IT rack loop"
    annotation (Dialog(group="Nominal thermal performance"));
  final parameter Modelica.Units.SI.Temperature TPlaIn_nominal=
    TRacOut_nominal - TApp_nominal
    "Inlet temperature from cooling plant loop";
  final parameter Modelica.Units.SI.Temperature TPlaOut_nominal=
    TPlaIn_nominal - Q_flow_nominal/CPla_flow_nominal
    "Outlet temperature to cooling plant loop";
  final parameter Modelica.Units.SI.Temperature TRacIn_nominal=
    TRacOut_nominal - Q_flow_nominal/CRac_flow_nominal "Inlet temperature from IT rack loop";

  // Design mass flow rates
  parameter Modelica.Units.SI.MassFlowRate mPla_flow_nominal(min=0)
    "Nominal mass flow rate on cooling plant side" annotation (Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.MassFlowRate mRac_flow_nominal(min=0)
    "Nominal mass flow rate on rack side" annotation (Dialog(group="Nominal condition"));

  // Flow resistances
  parameter Modelica.Units.SI.PressureDifference dpHexPla_nominal(
    min=0,
    displayUnit="Pa") "Heat exchanger design pressure drop at plant side"
    annotation (Dialog(group="Nominal condition"));
  parameter Real deltaMPla=0.1
    "Fraction of nominal flow rate where flow transitions to laminar on cooling plant side"
    annotation(Dialog(tab="Flow resistance", group="Medium 1"));
  parameter Modelica.Units.SI.PressureDifference dpHexRac_nominal(
    min=0,
    displayUnit="Pa") = dpHexPla_nominal "Heat exchanger design pressure drop at rack side"
    annotation (Dialog(group="Nominal condition"));

  parameter Modelica.Units.SI.PressureDifference dpFilRac_nominal(
    min=0,
    displayUnit="Pa")=65000
    "Clean filter design pressure drop at rack side"
    annotation (Dialog(group="Nominal condition"));



  parameter Real nPla(min=1, max=2) = 2
    "Flow exponent, n=1 for laminar, n=2 for turbulent"
    annotation (Evaluate=true, Dialog(
                tab="Flow resistance", group="Medium 1"));
  parameter Real nRac(min=1, max=2) = 2
    "Flow exponent, n=1 for laminar, n=2 for turbulent"
    annotation (Evaluate=true, Dialog(
                tab="Flow resistance", group="Medium 2"));
  parameter Real nFilRac(min=1, max=2) = 1.76
    "Flow exponent for filter on rack side, n=1 for laminar, n=2 for turbulent"
    annotation (Evaluate=true, Dialog(
                tab="Flow resistance", group="Medium 2"));

  parameter Real deltaMRac=0.1
    "Fraction of nominal flow rate where flow transitions to laminar on rack side"
    annotation(Dialog(tab="Flow resistance", group="Medium 2"));

  // Volume fractions
  parameter Buildings.Fluid.DataCenters.CDUs.Types.Media medPla=Buildings.Fluid.DataCenters.CDUs.Types.Media.Water
    "Medium for which performance data are specified"
    annotation (Dialog(group="Plant-side medium for performance data"));
  parameter Real phiGlyPla = 0
    "Glycol volume fraction for which performance data are specified"
    annotation(Dialog(group="Plant-side medium for performance data"));
  final parameter Modelica.Units.SI.MassFraction XGlyPla =
    if medPla == Buildings.Fluid.DataCenters.CDUs.Types.Media.Water
    then
      0
    elseif medPla == Buildings.Fluid.DataCenters.CDUs.Types.Media.EthyleneGlycol
    then
      Buildings.Media.Antifreeze.Functions.EthyleneGlycolWater.volumeToMassFraction(
        phi=phiGlyPla,
        T=TPlaIn_nominal)
    else
      Buildings.Media.Antifreeze.Functions.PropyleneGlycolWater.volumeToMassFraction(
        phi=phiGlyPla,
        T=TPlaIn_nominal)
      "Glycol mass fraction for which performance data are specified. Set to 0 if only water is used."
    annotation(Dialog(group="Plant-side medium for performance data"));

  parameter Buildings.Fluid.DataCenters.CDUs.Types.Media medRac
    "Medium for which performance data are specified"
    annotation (Dialog(group="Rack-side medium for performance data"));
  parameter Real phiGlyRac(
    min=0,
    final unit="1")
    "Glycol volume fraction for which performance data are specified. Set to 0 if only water is used."
    annotation(Dialog(group="Rack-side medium for performance data"));
  final parameter Modelica.Units.SI.MassFraction XGlyRac =
    if medRac == Buildings.Fluid.DataCenters.CDUs.Types.Media.Water
    then
      0
    elseif medRac == Buildings.Fluid.DataCenters.CDUs.Types.Media.EthyleneGlycol
    then
      Buildings.Media.Antifreeze.Functions.EthyleneGlycolWater.volumeToMassFraction(
        phi=phiGlyRac,
        T=TRacOut_nominal)
    else
      Buildings.Media.Antifreeze.Functions.PropyleneGlycolWater.volumeToMassFraction(
        phi=phiGlyRac,
        T=TRacOut_nominal)
    "Glycol mass fraction for which performance data are specified"
    annotation(Dialog(group="Rack-side medium for performance data"));

  // Plant-side fluid properties
  final parameter Modelica.Units.SI.DynamicViscosity etaPla_default =
    Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.dynamicViscosity_TX_a(
      medium=medPla, X_a=XGlyPla, T=TPlaIn_nominal)
    "Dynamic viscosity for plant-side performance data";
  final parameter Modelica.Units.SI.SpecificHeatCapacity cpPla_default =
    Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.specificHeatCapacityCp_TX_a(
      medium=medPla, X_a=XGlyPla, T=TPlaIn_nominal)
    "Specific heat capacity at constant pressure for plant-side performance data";
  final parameter Modelica.Units.SI.ThermalConductivity kPla_default =
    Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.thermalConductivity_TX_a(
      medium=medPla, X_a=XGlyPla, T=TPlaIn_nominal)
    "Thermal conductivity for plant-side performance data";
  final parameter Modelica.Units.SI.PrandtlNumber PrPla_default =
    Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.prandtlNumber_TX_a(
      medium=medPla, X_a=XGlyPla, T=TPlaIn_nominal)
    "Prandtl number for plant-side performance data";

  // Rack-side fluid properties
  final parameter Modelica.Units.SI.DynamicViscosity etaRac_default =
    Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.dynamicViscosity_TX_a(
      medium=medRac, X_a=XGlyRac, T=TRacOut_nominal)
    "Dynamic viscosity for rack-side performance data";
  final parameter Modelica.Units.SI.SpecificHeatCapacity cpRac_default =
    Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.specificHeatCapacityCp_TX_a(
      medium=medRac, X_a=XGlyRac, T=TRacOut_nominal)
    "Specific heat capacity at constant pressure for rack-side performance data";
  final parameter Modelica.Units.SI.ThermalConductivity kRac_default =
    Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.thermalConductivity_TX_a(
      medium=medRac, X_a=XGlyRac, T=TRacOut_nominal)
    "Thermal conductivity for rack-side performance data";
  final parameter Modelica.Units.SI.PrandtlNumber PrRac_default =
    Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.prandtlNumber_TX_a(
      medium=medRac, X_a=XGlyRac, T=TRacOut_nominal)
    "Prandtl number for rack-side performance data";
  final parameter Modelica.Units.SI.Density rhoRac_default =
    Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.BaseClasses.density_TX_a(
      medium=medRac, X_a=XGlyRac, T=TRacOut_nominal)
    "Mass density for rack-side performance data";

  // Valve
  parameter Modelica.Units.SI.PressureDifference dpValve_nominal(
    displayUnit="Pa") = dpHexPla_nominal
    "Nominal pressure drop of fully open valve on chiller plant side"
    annotation (Dialog(group="Valve"));

  parameter Modelica.Units.SI.Time strokeTime=120
    "Time needed to fully open or close actuator"
    annotation (Dialog(tab="Dynamics", group="Valve"));

  // Pump configuration
  parameter Modelica.Units.SI.Time riseTime=30
    "Time needed to change motor speed between zero and full speed"
    annotation (Dialog(tab="Dynamics", group="Pump"));

  parameter Buildings.Fluid.Movers.BaseClasses.Characteristics.efficiencyParameters
    pumpEfficiency(
      V_flow=mRac_flow_nominal/rhoRac_default*{1},
      eta={0.7}) "Total pump efficiency vs. volumetric flow rate";

  // Rack-side pump configuration
  parameter Modelica.Units.SI.PressureDifference dpPumpExt_nominal(
    displayUnit="Pa",
    min=0)
    "Pump head available for flow network that is connected to the CDU on the rack side at mRac_flow_nominal"
    annotation(Dialog(group="Pump"));
  parameter Buildings.Fluid.Movers.BaseClasses.Characteristics.flowParameters pumpExtHead
    "Pump head available for flow network that is connected to the CDU on the rack side"
    annotation(Dialog(group="Pump"));
  parameter Integer nPum_nominal(min=1)=1
    "Number of running pumps for which pumpExtHead and pumpEfficiency are specified"
    annotation(Dialog(group="Pump"));



  parameter Buildings.Fluid.Movers.BaseClasses.Characteristics.flowParameters pumpHead(
    V_flow=pumpExtHead.V_flow,
    dp=pumpExtHead.dp +
    {(pumpExtHead.V_flow[i]*rhoRac_default)^nRac * dpHexRac_nominal/mRac_flow_nominal^nRac for i in 1:size(pumpExtHead.V_flow, 1)} +
    {(pumpExtHead.V_flow[i]*rhoRac_default)^nFilRac * dpFilRac_nominal/mRac_flow_nominal^nFilRac for i in 1:size(pumpExtHead.V_flow, 1)})
    "Actual head of the pump, composed of external pump head, and head used for heat exchanger and filter"
    annotation(Dialog(group="Pump"));


  parameter Real r_nominal(min=0)=
    (kPla_default * (mPla_flow_nominal/etaPla_default)^nConPla * PrPla_default^(1/3)) /
    (kRac_default * (mRac_flow_nominal/etaRac_default)^nConRac * PrRac_default^(1/3))
    "Ratio between convective heat transfer coefficients at nominal conditions, r_nominal = hAPla_nominal/hARac_nominal"
    annotation(Dialog(tab="Advanced", group="Heat transfer coefficients"));

  parameter Real nConPla(
    min=0,
    max=1) = 0.8
    "Exponent for convective heat transfer coefficient, h~m_flow^nCon"
    annotation(Dialog(tab="Advanced", group="Heat transfer coefficients"));
  parameter Real nConRac(
    min=0,
    max=1) = nConPla
    "Exponent for convective heat transfer coefficient, h~m_flow^nCon"
    annotation (Dialog(tab="Advanced", group="Heat transfer coefficients"));

  final parameter Modelica.Units.SI.ThermalConductance CPla_flow_nominal=
    mPla_flow_nominal * cpPla_default
    "Capacity flow rate at nominal conditions on cooling plant side";
  final parameter Modelica.Units.SI.ThermalConductance CRac_flow_nominal=
    mRac_flow_nominal * cpRac_default
    "Capacity flow rate at nominal conditions on rack side";

  final parameter Modelica.Units.SI.TemperatureDifference dTPla_nominal(min=0)=
    -Q_flow_nominal / CPla_flow_nominal
    "Fluid temperature difference at nominal conditions on cooling plant side";
  final parameter Modelica.Units.SI.TemperatureDifference dTRac_nominal(max=0)=
    Q_flow_nominal / CRac_flow_nominal
    "Fluid temperature difference at nominal conditions on rack side";

  parameter Modelica.Units.SI.Volume VExp = -0.056/2E6*Q_flow_nominal
    "Size of expansion vessel on IT loop side"
    annotation(Dialog(tab="Advanced", group="Expansion vessel"));

  annotation (
  defaultComponentName="datCDU",
  defaultComponentPrefixes="parameter",
  Documentation(info="<html>
<p>
Generic record for a CDU that models the heat transfer using the epsilon-NTU method.
</p>
<p>
This is the base record that is used to characterize the performance data of a CDU.
The data record is structured as follows.
</p>
    <h4>Required Parameters</h4>
    <p>These parameters have no default values and must be provided by the user.</p>
    <table summary=\"Required parameters for CDU generic data record\">
        <thead>
            <tr>
                <th>Parameter</th>
                <th>Description</th>
                <th>Type / Unit</th>
            </tr>
        </thead>
        <tbody>
            <tr>
                <td><code>Q_flow_nominal</code></td>
                <td>Nominal heat flow rate (negative as it is for cooling).</td>
                <td><code>[W]</code></td>
            </tr>
            <tr>
                <td><code>TApp_nominal</code></td>
                <td>Approach temperature on IT loop side (outlet to rack minus inlet from cooling plant).</td>
                <td><code>[K]</code></td>
            </tr>
            <tr>
                <td><code>TRacOut_nominal</code></td>
                <td>Outlet temperature to IT rack loop.</td>
                <td><code>[K]</code></td>
            </tr>
            <tr>
                <td><code>mPla_flow_nominal</code></td>
                <td>Nominal mass flow rate on cooling plant side.</td>
                <td><code>[kg/s]</code></td>
            </tr>
            <tr>
                <td><code>mRac_flow_nominal</code></td>
                <td>Nominal mass flow rate on rack side.</td>
                <td><code>[kg/s]</code></td>
            </tr>
            <tr>
                <td><code>dpHexPla_nominal</code></td>
                <td>Heat exchanger design pressure drop at plant side.</td>
                <td><code>[Pa]</code></td>
            </tr>
            <tr>
                <td><code>medRac</code></td>
                <td>Medium for which performance data are specified.</td>
                <td><code>Types.Media</code></td>
            </tr>
            <tr>
                <td><code>phiGlyRac</code></td>
                <td>Glycol volume fraction for which rack-side performance data are specified.
                    Set to 0 if only water is used.</td>
                <td><code>[1]</code></td>
            </tr>
            <tr>
                <td><code>dpPumpExt_nominal</code></td>
                <td>Pump head available for flow network that is connected to the CDU on the rack side at mRac_flow_nominal.</td>
                <td><code>[Pa]</code></td>
            </tr>
            <tr>
                <td><code>pumpExtHead</code></td>
                <td>Pump head available for flow network that is connected to the CDU on the rack side.</td>
                <td><code>flowParameters</code></td>
            </tr>
        </tbody>
    </table>

    <h4>Defaulted Parameters (Overridable)</h4>
    <p>These parameters are pre-configured with default values or initial equations, but may be overridden by the user.
    </p>
    <table summary=\"Defaulted parameters for CDU generic data record\">
        <thead>
            <tr>
                <th>Parameter</th>
                <th>Description</th>
                <th>Type / Unit</th>
                <th>Default Value / Equation</th>
            </tr>
        </thead>
        <tbody>
            <tr>
                <td><code>deltaMPla</code></td>
                <td>Fraction of nominal flow rate where flow transitions to laminar on cooling plant side.</td>
                <td><code>[1]</code></td>
                <td><code>0.1</code></td>
            </tr>
            <tr>
                <td><code>dpHexRac_nominal</code></td>
                <td>Heat exchanger design pressure drop at rack side.</td>
                <td><code>[Pa]</code></td>
                <td><code>dpHexPla_nominal</code></td>
            </tr>
            <tr>
                <td><code>dpFilRac_nominal</code></td>
                <td>Clean filter design pressure drop at rack side.</td>
                <td><code>[Pa]</code></td>
                <td><code>65000</code></td>
            </tr>
            <tr>
                <td><code>nPla</code></td>
                <td>Flow exponent, n=1 for laminar, n=2 for turbulent (plant side).</td>
                <td><code>[1]</code></td>
                <td><code>2</code></td>
            </tr>
            <tr>
                <td><code>nRac</code></td>
                <td>Flow exponent, n=1 for laminar, n=2 for turbulent (rack side).</td>
                <td><code>[1]</code></td>
                <td><code>2</code></td>
            </tr>
            <tr>
                <td><code>nFilRac</code></td>
                <td>Flow exponent for filter on rack side, n=1 for laminar, n=2 for turbulent.</td>
                <td><code>[1]</code></td>
                <td><code>1.76</code></td>
            </tr>
            <tr>
                <td><code>deltaMRac</code></td>
                <td>Fraction of nominal flow rate where flow transitions to laminar on rack side.</td>
                <td><code>[1]</code></td>
                <td><code>0.1</code></td>
            </tr>
            <tr>
                <td><code>medPla</code></td>
                <td>Medium for which performance data are specified (plant side).</td>
                <td><code>Types.Media</code></td>
                <td><code>Water</code></td>
            </tr>
            <tr>
                <td><code>phiGlyPla</code></td>
                <td>Glycol volume fraction for which performance data are specified (plant side).
                    Set to 0 if only water is used.</td>
                <td><code>[1]</code></td>
                <td><code>0</code></td>
            </tr>
            <tr>
                <td><code>dpValve_nominal</code></td>
                <td>Nominal pressure drop of fully open valve on chiller plant side.</td>
                <td><code>[Pa]</code></td>
                <td><code>dpHexPla_nominal</code></td>
            </tr>
            <tr>
                <td><code>strokeTime</code></td>
                <td>Time needed to fully open or close actuator.</td>
                <td><code>[s]</code></td>
                <td><code>120</code></td>
            </tr>
            <tr>
                <td><code>riseTime</code></td>
                <td>Time needed to change motor speed between zero and full speed.</td>
                <td><code>[s]</code></td>
                <td><code>30</code></td>
            </tr>
            <tr>
                <td><code>pumpEfficiency</code></td>
                <td>Total pump efficiency vs. volumetric flow rate.</td>
                <td><code>efficiencyParameters</code></td>
                <td><code>V_flow = mRac_flow_nominal/rhoRac_default*{1}, eta = {0.7}</code></td>
            </tr>
            <tr>
                <td><code>nPum_nominal</code></td>
                <td>Number of running pumps for which <code>pumpExtHead</code> and <code>pumpEfficiency</code> are specified. Both use the total flow rate of these pumps.</td>
                <td><code>[1]</code></td>
                <td><code>1</code></td>
            </tr>
            <tr>
                <td><code>pumpHead</code></td>
                <td>Actual head of the pump, composed of external pump head, and head used for heat exchanger and filter.</td>
                <td><code>flowParameters</code></td>
                <td><code>Computed from pumpExtHead, dpHexRac_nominal, dpFilRac_nominal</code></td>
            </tr>
            <tr>
                <td><code>r_nominal</code></td>
                <td>Ratio between convective heat transfer coefficients at nominal conditions (hAPla_nominal/hARac_nominal).</td>
                <td><code>[1]</code></td>
                <td><code>(kPla_default * (mPla_flow_nominal/etaPla_default)^nConPla * PrPla_default^(1/3)) / (kRac_default * (mRac_flow_nominal/etaRac_default)^nConRac * PrRac_default^(1/3))</code></td>
            </tr>
            <tr>
                <td><code>nConPla</code></td>
                <td>Exponent for convective heat transfer coefficient (<i>h~m_flow<sup>nCon</sup></i>) on plant side.</td>
                <td><code>[1]</code></td>
                <td><code>0.8</code></td>
            </tr>
            <tr>
                <td><code>nConRac</code></td>
                <td>Exponent for convective heat transfer coefficient (<i>h~m_flow<sup>nCon</sup></i>) on rack side.</td>
                <td><code>[1]</code></td>
                <td><code>nConPla</code></td>
            </tr>
            <tr>
                <td><code>VExp</code></td>
                <td>Size of expansion vessel on IT loop side.</td>
                <td><code>[m<sup>3</sup>]</code></td>
                <td><code>-0.056/2E6*Q_flow_nominal</code></td>
            </tr>
        </tbody>
    </table>
<p>
The filter pressure drop and flow exponent are obtained from a data fit using catalog data
from Vertiv Liebert XDU 1350.
</p>
<p>
For the parameter <code>pumpExtHead</code>, it is recommended to specify the external head curve
by subtracting the internal heat exchanger and filter pressure drops from a strictly decreasing
total pump head curve, for example
</p>
<pre>
pumpExtHead(
  V_flow = mRac_flow_nominal/rhoRac_default * {0.000, 0.250, 0.500, 0.750, 1.000},
  dp     = (dpPumpExt_nominal + dpHexRac_nominal + dpFilRac_nominal) * {1.35, 1.32, 1.25, 1.15, 1.00}
         - {r^nRac*dpHexRac_nominal + r^nFilRac*dpFilRac_nominal
            for r in {0.000, 0.250, 0.500, 0.750, 1.000}})
</pre>
<p>
With this setting, at design flow rate (the last element of <code>V_flow</code>),
the pressure available to the flow network connected to the CDU is equal to <code>dpPumpExt_nominal</code>,
and the total pump head <code>pumpHead</code> decreases monotonically with flow rate from
<i>1.35</i> times its nominal head at shutoff to its nominal head at design flow rate.
</p>
<p>
The size of the expansion vessel <code>VExp</code> is by default set to the size used for the CDU
<a href=\"modelica://Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.GoogleProjectDeschutes_2MW\">
Buildings.Fluid.DataCenters.CDUs.LiquidToLiquid.Data.GoogleProjectDeschutes_2MW</a>, which is
<i>0.056</i> m<sup>3</sup> for a cooling capacity of <i>2</i> MW.
</p>
    <h4>Derived Parameters</h4>
    <p>These parameters are calculated by the model based on the above parameters and cannot be changed by the user.
    </p>
    <table summary=\"Derived parameters for CDU generic data record\">
        <thead>
            <tr>
                <th>Parameter</th>
                <th>Description</th>
                <th>Type / Unit</th>
            </tr>
        </thead>
        <tbody>
            <tr>
                <td><code>TPlaIn_nominal</code></td>
                <td>Inlet temperature from cooling plant loop.</td>
                <td><code>[K]</code></td>
            </tr>
            <tr>
                <td><code>TPlaOut_nominal</code></td>
                <td>Outlet temperature to cooling plant loop.</td>
                <td><code>[K]</code></td>
            </tr>
            <tr>
                <td><code>TRacIn_nominal</code></td>
                <td>Inlet temperature from IT rack loop.</td>
                <td><code>[K]</code></td>
            </tr>
            <tr>
                <td><code>XGlyPla</code></td>
                <td>Glycol mass fraction for performance data (plant side).</td>
                <td><code>[1]</code></td>
            </tr>
            <tr>
                <td><code>XGlyRac</code></td>
                <td>Glycol mass fraction for performance data (rack side).</td>
                <td><code>[1]</code></td>
            </tr>
            <tr>
                <td><code>etaPla_default</code></td>
                <td>Dynamic viscosity for plant-side performance data.</td>
                <td><code>[Pa.s]</code></td>
            </tr>
            <tr>
                <td><code>cpPla_default</code></td>
                <td>Specific heat capacity at constant pressure for plant-side performance data.</td>
                <td><code>[J/(kg.K)]</code></td>
            </tr>
            <tr>
                <td><code>kPla_default</code></td>
                <td>Thermal conductivity for plant-side performance data.</td>
                <td><code>[W/(m.K)]</code></td>
            </tr>
            <tr>
                <td><code>PrPla_default</code></td>
                <td>Prandtl number for plant-side performance data.</td>
                <td><code>[1]</code></td>
            </tr>
            <tr>
                <td><code>etaRac_default</code></td>
                <td>Dynamic viscosity for rack-side performance data.</td>
                <td><code>[Pa.s]</code></td>
            </tr>
            <tr>
                <td><code>cpRac_default</code></td>
                <td>Specific heat capacity at constant pressure for rack-side performance data.</td>
                <td><code>[J/(kg.K)]</code></td>
            </tr>
            <tr>
                <td><code>kRac_default</code></td>
                <td>Thermal conductivity for rack-side performance data.</td>
                <td><code>[W/(m.K)]</code></td>
            </tr>
            <tr>
                <td><code>PrRac_default</code></td>
                <td>Prandtl number for rack-side performance data.</td>
                <td><code>[1]</code></td>
            </tr>
            <tr>
                <td><code>rhoRac_default</code></td>
                <td>Mass density for rack-side performance data.</td>
                <td><code>[kg/m<sup>3</sup>]</code></td>
            </tr>
            <tr>
                <td><code>CPla_flow_nominal</code></td>
                <td>Capacity flow rate at nominal conditions on cooling plant side.</td>
                <td><code>[W/K]</code></td>
            </tr>
            <tr>
                <td><code>CRac_flow_nominal</code></td>
                <td>Capacity flow rate at nominal conditions on rack side.</td>
                <td><code>[W/K]</code></td>
            </tr>
            <tr>
                <td><code>dTPla_nominal</code></td>
                <td>Fluid temperature difference at nominal conditions on cooling plant side.</td>
                <td><code>[K]</code></td>
            </tr>
            <tr>
                <td><code>dTRac_nominal</code></td>
                <td>Fluid temperature difference at nominal conditions on rack side.</td>
                <td><code>[K]</code></td>
            </tr>
        </tbody>
    </table>

</html>", revisions="<html>
<ul>
<li>
December 30, 2026, by Nauman Rafique:<br/>
Added parameter <code>nPum_nominal</code>.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4932\">Buildings, #4932</a>.
</li>
<li>
November 13, 2026, by Michael Wetter:<br/>
Evaluated plant-side fluid properties at <code>TPlaIn_nominal</code> instead of
<code>TRacOut_nominal</code>, and updated documentation for <code>pumpExtHead</code>.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4926\">Buildings, #4926</a>.
</li>
<li>
April 13, 2026, by Michael Wetter:<br/>
First implementation.
</li>
</ul>
</html>"));
end Generic_epsNTU;
