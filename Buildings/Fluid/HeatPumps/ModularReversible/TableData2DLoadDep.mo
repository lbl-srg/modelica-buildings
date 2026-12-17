within Buildings.Fluid.HeatPumps.ModularReversible;
model TableData2DLoadDep
  "Grey-box model for reversible and non-reversible heat pumps"
  extends Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses.PartialReversibleRefrigerantMachine(
    final use_busConOnl=true,
    final use_COP=true,
    final use_EER=use_rev,
    final PEle_nominal=refCyc.refCycHeaPumHea.PEle_nominal,
    dpEva_nominal=datHea.dpEva_nominal * scaFacHea ^ 2,
    dpCon_nominal=datHea.dpCon_nominal * scaFacHea ^ 2,
    redeclare replaceable
      Buildings.Fluid.HeatPumps.ModularReversible.Controls.Safety.Data.TableData2DLoadDep safCtrPar
      constrainedby Buildings.Fluid.HeatPumps.ModularReversible.Controls.Safety.Data.Generic(
        final use_maxCycRat=false,
        final tabUppHea=datHea.tabUppBou,
        final tabLowCoo=datCoo.tabLowBou,
        final use_TConOutHea=datHea.use_TConOutForOpeEnv,
        final use_TEvaOutHea=datHea.use_TEvaOutForOpeEnv,
        final use_TConOutCoo=datCoo.use_TConOutForOpeEnv,
        final use_TEvaOutCoo=datCoo.use_TEvaOutForOpeEnv),
    dTEva_nominal=(QHea_flow_nominal - PEle_nominal) / cpEva / mEva_flow_nominal,
    dTCon_nominal=QHea_flow_nominal / cpCon / mCon_flow_nominal,
    GEvaIns=0,
    GEvaOut=0,
    CEva=0,
    use_evaCap=false,
    GConIns=0,
    GConOut=0,
    CCon=0,
    use_conCap=false,
    mEva_flow_nominal=datHea.mEva_flow_nominal * scaFacHea,
    mCon_flow_nominal=datHea.mCon_flow_nominal * scaFacHea,
    use_rev=false,
    redeclare final Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses.RefrigerantCycleConditional refCyc(
      redeclare final model RefrigerantCycleHeatPumpHeating=
        RefrigerantCycleHeatPumpHeating,
      redeclare final model RefrigerantCycleHeatPumpCooling=
        RefrigerantCycleHeatPumpCooling,
      final devIdeCoo=datCoo.devIde,
      final allowDifferentDeviceIdentifiers=allowDifferentDeviceIdentifiers));
  final model RefrigerantCycleHeatPumpHeating=Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.TableData2DLoadDep(
    final use_TLoaLvgForCtl=use_TLoaLvgForCtl,
    final useInHeaPum=true,
    final use_rev=use_rev,
    final QHea_flow_nominal=QHea_flow_nominal,
    final TCon_nominal=TConHea_nominal,
    final TEva_nominal=TEvaHea_nominal,
    final cpCon=cpCon,
    final cpEva=cpEva,
    redeclare Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.Frosting.NoFrosting iceFacCal,
    final dat=datHea,
    final P_min=P_min)
    "Refrigerant cycle module for the heating mode";
  final model RefrigerantCycleHeatPumpCooling=Buildings.Fluid.Chillers.ModularReversible.RefrigerantCycle.TableData2DLoadDep(
    final use_TLoaLvgForCtl=use_TLoaLvgForCtl,
    final useInChi=false,
    final have_switchover=false,
    final QCoo_flow_nominal=QCoo_flow_nominal,
    final TCon_nominal=TEvaCoo_nominal,
    final TEva_nominal=TConCoo_nominal,
    final cpCon=cpCon,
    final cpEva=cpEva,
    redeclare final Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.Frosting.NoFrosting iceFacCal,
    final dat=datCoo,
    final P_min=P_min)
    "Refrigerant cycle module for the cooling mode";
  parameter Boolean use_TLoaLvgForCtl=true
    "Set to true for leaving temperature control, false for entering temperature control"
    annotation (Evaluate=true);
  parameter Modelica.Units.SI.HeatFlowRate QHea_flow_nominal(min=Modelica.Constants.eps)
    "Nominal heating capacity"
    annotation (Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.HeatFlowRate QCoo_flow_nominal(max=0, start=0)
    "Nominal cooling capacity"
    annotation (Dialog(group="Nominal condition - Cooling",
      enable=use_rev));
  final parameter Real scaFacHea=refCyc.refCycHeaPumHea.scaFac
    "Scaling factor of heat pump";
  replaceable parameter Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2DLoadDep.GenericHeatPump datHea
    constrainedby Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2DLoadDep.GenericHeatPump
    "Heating performance data"
    annotation (choicesAllMatching=true,
    Placement(transformation(extent={{82,-18},{98,-2}})));
  replaceable parameter Buildings.Fluid.Chillers.ModularReversible.Data.TableData2DLoadDep.Generic datCoo(
    devIde="",
    dpCon_nominal=0,
    dpEva_nominal=0,
    fileName="",
    mCon_flow_nominal=0,
    mEva_flow_nominal=0,
    PLRSup={1.0},
    tabLowBou=fill(0.0, 0, 2),
    use_TConOutForTab=datHea.use_TConOutForTab,
    use_TEvaOutForTab=datHea.use_TEvaOutForTab)
    constrainedby Buildings.Fluid.Chillers.ModularReversible.Data.TableData2DLoadDep.Generic
    "Cooling performance data"
    annotation (choicesAllMatching=true,
    Dialog(enable=use_rev),
    Placement(transformation(extent={{114,-18},{130,-2}})));
  parameter Modelica.Units.SI.Power P_min(min=0)=0
    "Minimum power when system is enabled with compressor cycled off";
  parameter Modelica.Units.SI.Temperature TConHea_nominal
    "HW temperature: leaving if datHea.use_TConOutForTab=true, entering otherwise"
    annotation (Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.Temperature TEvaHea_nominal
    "Evaporator heating fluid temperature: leaving if datHea.use_TEvaOutForTab=true, entering otherwise"
    annotation (Dialog(group="Nominal condition"));
  parameter Modelica.Units.SI.Temperature TConCoo_nominal
    "CHW temperature: leaving if datCoo.use_TEvaOutForTab=true, entering otherwise"
    annotation (Dialog(enable=use_rev,group="Nominal condition - Cooling"));
  parameter Modelica.Units.SI.Temperature TEvaCoo_nominal
    "Condenser cooling fluid temperature: leaving if datCoo.use_TConOutForTab=true, entering otherwise"
    annotation (Dialog(enable=use_rev,group="Nominal condition - Cooling"));
  Modelica.Blocks.Sources.BooleanConstant conHea(
    final k=true)
    if not use_busConOnl and not use_rev
    "Locks the device in heating mode if designated to be not reversible"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}},rotation=0,
      origin={-110,-130})));
  Buildings.Fluid.HeatPumps.ModularReversible.BaseClasses.CalculateCommandSignal
    calYSet(
      final use_rev=use_rev,
      final useInHeaPum=true) "Calculate command signal from required PLR"
    annotation (Placement(transformation(extent={{-50,-20},{-70,0}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput on
    "On/off command: true to enable heat pump, false to disable heat pump"
    annotation (Placement(transformation(extent={{-180,-40},{-140,0}}),
      iconTransformation(extent={{-138,-38},{-102,-2}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput THwSet(
    final unit="K",
    displayUnit="degC")
    "HW temperature setpoint - Supply or return depending on use_TLoaLvgForCtl"
    annotation (Placement(transformation(extent={{-180,40},{-140,80}}),
        iconTransformation(extent={{-138,22},{-102,58}})));
  Buildings.Controls.OBC.CDL.Interfaces.RealInput TChwSet(
    final unit="K",
    displayUnit="degC") if use_rev
    "CHW temperature setpoint - Supply or return depending on use_TLoaLvgForCtl"
    annotation (Placement(transformation(extent={{-180,20},{-140,60}}),
        iconTransformation(extent={{-138,-18},{-102,18}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput hea
    if use_rev "Switchover signal: true for heating, false for cooling"
    annotation (Placement(transformation(extent={{-180,-100},{-140,-60}}),
      iconTransformation(extent={{-138,-58},{-102,-22}})));
  Modelica.Blocks.Interfaces.RealOutput PLR(
    final unit="1")
    "Compressor part load ratio"
    annotation (Placement(transformation(extent={{140,-70},{160,-50}}),
      iconTransformation(extent={{-10,-10},{10,10}}, rotation=-90, origin={80,-110})));
  Modelica.Blocks.Sources.BooleanConstant conHeaBus(final k=true)
    if use_busConOnl and not use_rev
    "Locks the device in heating mode if not reversible - Case with use_busConOnl=true"
    annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={-110,-90})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderReal phTChwSet(
    final have_inp=use_rev,
    u_internal=273.15) "Placeholder value"
    annotation (Placement(transformation(extent={{-120,70},{-100,90}})));
initial equation
  assert(not use_rev or allowDifferentDeviceIdentifiers or datCoo.devIde == datHea.devIde,
    "In " + getInstanceName() +
    ": Device identifiers devIde for reversible operation are not equal.\n" +
    "Heating device identifier is '" + datHea.devIde +
    "' and cooling device identifier is '" + datCoo.devIde +
    "'. Set allowDifferentDeviceIdentifiers=true to allow different identifiers.");
equation
  if not use_intSafCtr then
    connect(calYSet.ySet, sigBus.yMea)
      annotation (Line(points={{-72,-10},{-74,-10},{-74,-38},{-136,-38},{-136,-41},
            {-141,-41}},
        color={0,0,127}));
  end if;
  connect(conHea.y, sigBus.hea)
    annotation (Line(points={{-99,-130},{-76,-130},{-76,-40},{-140,-40},{-140,-41},{-141,-41}},
      color={255,0,255}));
  connect(hea, sigBus.hea)
    annotation (Line(points={{-160,-80},{-130,-80},{-130,-40},{-134,-40},{-134,-41},
          {-141,-41}},
      color={255,0,255}));
  connect(eff.QUse_flow, refCycIneCon.y)
    annotation (Line(points={{98,37},{48,37},{48,66},{8.88178e-16,66},{8.88178e-16,61}},
      color={0,0,127}));
  connect(eff.hea, sigBus.hea)
    annotation (Line(points={{98,30},{48,30},{48,0},{26,0},{26,-30},{-20,-30},{-20,-41},{-141,-41}},
      color={255,0,255}),Text(string="%second",index=1,extent={{-6,3},{-6,3}},
      horizontalAlignment=TextAlignment.Right));
  connect(sigBus.PLRHea, calYSet.PLRHea)
    annotation (Line(points={{-141,-41},{-141,-42},{-46,-42},{-46,-4},{-48,-4}},
                                                               color={255,204,51},thickness=0.5));
  connect(calYSet.ySet, sigBus.ySet)
    annotation (Line(points={{-72,-10},{-74,-10},{-74,-38},{-138,-38},{-138,-41},
          {-141,-41}},
      color={0,0,127}));
  connect(calYSet.ySet, safCtr.ySet)
    annotation (Line(points={{-72,-10},{-74,-10},{-74,-28},{-118,-28},{-118,-10},
          {-113.333,-10}},
      color={0,0,127}));
  connect(sigBus.PLRCoo, calYSet.PLRCoo)
    annotation (Line(points={{-141,-41},{-141,-42},{-46,-42},{-46,-16},{-48,-16}},
                                                               color={255,204,51},thickness=0.5));
  connect(on, sigBus.onOffMea)
    annotation (Line(points={{-160,-20},{-130,-20},{-130,-38},{-142,-38},{-142,
          -41},{-141,-41}},                                    color={255,0,255}));
  connect(conHeaBus.y, sigBus.hea) annotation (Line(points={{-99,-90},{-76,-90},
          {-76,-41},{-141,-41}}, color={255,0,255}));
  connect(PLR, sigBus.yMea) annotation (Line(points={{150,-60},{130,-60},{130,
          -36},{-138,-36},{-138,-40},{-140,-40},{-140,-41},{-141,-41}}, color={
          0,0,127}));
  connect(THwSet, sigBus.THwSet) annotation (Line(points={{-160,60},{-120,60},{
          -120,-41},{-141,-41}}, color={0,0,127}), Text(
      string="%second",
      index=1,
      extent={{6,3},{6,3}},
      horizontalAlignment=TextAlignment.Left));
  connect(TChwSet, phTChwSet.u) annotation (Line(points={{-160,40},{-134,40},{
          -134,80},{-122,80}}, color={0,0,127}));
  connect(phTChwSet.y, sigBus.TChwSet) annotation (Line(points={{-98,80},{-80,
          80},{-80,-41},{-141,-41}}, color={0,0,127}));
  annotation (
    Icon(
      coordinateSystem(
        extent={{-100,-100},{100,100}}, grid={2,2}),
      graphics={
        Text(
          extent={{-100,-12},{-72,-30}},
          textColor={255,85,255},
          visible=not use_busConOnl and use_rev,
          textString="hea")}),
    Diagram(
      coordinateSystem(
        extent={{-140,-160},{140,160}})),
    Documentation(
      revisions="<html>
<ul>
<li>
November 25, 2026, by Michael Wetter:<br/>
Added assertion checking that <code>datCoo.devIde</code> equals <code>datHea.devIde</code> in reversible mode unless <code>allowDifferentDeviceIdentifiers</code> is true.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4931\">Buildings, #4931</a>.
</li>
<li>
March 23, 2026, by Antoine Gautier:<br/>
Refactored with two separate connectors
for HW and CHW temperature setpoints.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4507\">#4507</a>.
</li>
<li>
March 21, 2025, by Antoine Gautier:<br/>
First implementation.
</li>
</ul>
</html>",
      info="<html>
<p>
This is a model for reversible or non-reversible heat pumps
where the capacity and power are interpolated from manufacturer
data along three variables.
</p>
<ul>
<li>Condenser entering or leaving temperature: the choice
between the entering or leaving temperature depends on the
value of the parameter <code>use_TConOutForTab</code>
specified in the parameter record
(<a href=\"modelica://Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2DLoadDep.GenericHeatPump\">
Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2DLoadDep.GenericHeatPump</a>
or
<a href=\"modelica://Buildings.Fluid.Chillers.ModularReversible.Data.TableData2DLoadDep.Generic\">
Buildings.Fluid.Chillers.ModularReversible.Data.TableData2DLoadDep.Generic</a>).
</li>
<li>Evaporator entering or leaving temperature: the choice
between the entering or leaving temperature depends on the
value of the parameter <code>use_TEvaOutForTab</code>
specified in the parameter record.
</li>
<li>Part load ratio (PLR): the part load ratio is used as
a proxy variable for the actual capacity modulation observable.
A discrete observable such as the number of operating compressors
for systems with multiple on/off compressors is converted into
a continuous PLR value and the model only approximates the system
performance on a time average.
</li>
</ul>
<p>
The model includes ideal controls that solve for the HW or CHW supply
or return temperature setpoint within the capacity limit.
The Boolean parameter <code>use_TLoaLvgForCtl</code> is used
for toggling between supply or return temperature control.
The default setting <code>use_TLoaLvgForCtl=true</code> corresponds to
supply temperature control.
</p>
<p>
For a comprehensive description of the algorithm and the calculations
for capacity and power, please refer to the documentation of
<a href=\"modelica://Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses.TableData2DLoadDep\">
Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses.TableData2DLoadDep</a>.
This documentation also details the required format for the performance data file.
</p>
<h4>Control points</h4>
<p>
The following input points are available.
</p>
<ul>
<li>
Heat pump on/off command signal: <code>on</code>
(Boolean, scalar)
</li>
<li>For reversible heat pumps only (<code>use_rev=true</code>),
heat pump switchover signal: <code>hea</code>
(Boolean, scalar)<br/>
Set <code>hea=true</code> for heating mode, <code>hea=false</code> for cooling mode.
</li>
<li>
HW temperature setpoint: <code>THwSet</code>
(real, scalar)<br/>
This is either the supply or return temperature setpoint
depending on the value of <code>use_TLoaLvgForCtl</code>.
</li>
<li>For reversible heat pumps only (<code>use_rev=true</code>),
CHW temperature setpoint: <code>TChwSet</code>
(real, scalar)<br/>
This is either the supply or return temperature setpoint
depending on the value of <code>use_TLoaLvgForCtl</code>.
</li>
</ul>
<h4>Implementation details</h4>
<p>
This model introduces structural changes compared to other models within
<a href=\"modelica://Buildings.Fluid.HeatPumps.ModularReversible\">
Buildings.Fluid.HeatPumps.ModularReversible</a>.
</p>
<p>First, the Boolean parameter <code>use_rev</code> is used
for toggling between reversible and non-reversible systems.
This differs from other models which require <i>redeclaring</i> the
component modeling the reversed cycle.
</p>
<p>
Second, the model includes new input variables that match
the control points found in heat pump onboard controllers
(see the previous section for their description).
</p>
</html>"));
end TableData2DLoadDep;