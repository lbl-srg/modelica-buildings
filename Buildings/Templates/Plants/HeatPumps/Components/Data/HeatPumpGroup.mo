within Buildings.Templates.Plants.HeatPumps.Components.Data;
record HeatPumpGroup
  extends Modelica.Icons.Record;
  parameter Buildings.Templates.Components.Types.HeatPump typHp
    "Equipment type"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  parameter Boolean have_hp
    "Set to true for plants with non-reversible or reversible heat pumps"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  parameter Boolean have_php
    "Set to true for plants with polyvalent heat pumps"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  parameter Boolean is_rev
    "Set to true for reversible heat pumps, false for heating only"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  // Default fluid properties
  parameter Modelica.Units.SI.SpecificHeatCapacity cpHeaWat_default =
    Buildings.Utilities.Psychrometrics.Constants.cpWatLiq
    "HW default specific heat capacity"
    annotation(Dialog(group="Configuration"));
  parameter Modelica.Units.SI.SpecificHeatCapacity cpChiWatPhp_default=
      cpHeaWat_default "CHW default specific heat capacity"
    annotation(Dialog(group="Configuration",
      enable=have_php));
  final parameter Modelica.Units.SI.SpecificHeatCapacity cpChiWat_default =
    if have_php then cpChiWatPhp_default else cpHeaWat_default
    "CHW default specific heat capacity";
  parameter Modelica.Units.SI.SpecificHeatCapacity cpSou_default =
    if typHp == Buildings.Templates.Components.Types.HeatPump.AirToWater
    then Buildings.Utilities.Psychrometrics.Constants.cpAir
    else Buildings.Utilities.Psychrometrics.Constants.cpWatLiq
    "Source fluid default specific heat capacity"
    annotation(Dialog(group="Configuration"));
  // RFE: Declare array parameters for unequally sized units.
  // The current implementation only supports equally sized units.
  parameter Modelica.Units.SI.HeatFlowRate capHeaHp_nominal(start=0)
    "Heating capacity - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps",
      enable=have_hp));
  parameter Modelica.Units.SI.MassFlowRate mHeaWatHp_flow_nominal(
    min=0,
    start=1)
    "HW mass flow rate - Each unit"
    annotation(Evaluate=true,
      Dialog(group="Nominal condition – Heat pumps",
        enable=have_hp));
  parameter Modelica.Units.SI.PressureDifference dpHeaWatHp_nominal(
    min=0,
    start=Buildings.Templates.Data.Defaults.dpChiWatChi)
    "Pressure drop at design HW mass flow rate - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps",
      enable=have_hp));
  parameter Modelica.Units.SI.Temperature THeaWatSupHp_nominal(
    min=273.15,
    start=Buildings.Templates.Data.Defaults.THeaWatSupMed)
    "HW supply temperature - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps",
      enable=have_hp));
  final parameter Modelica.Units.SI.Temperature THeaWatRetHp_nominal =
    if have_hp
    then THeaWatSupHp_nominal - abs(capHeaHp_nominal) / cpHeaWat_default /
      mHeaWatHp_flow_nominal
    else Buildings.Templates.Data.Defaults.THeaWatRetMed
    "HW return temperature - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps"));
  parameter Modelica.Units.SI.Temperature TSouHeaHp_nominal(
    min=220,
    start=Buildings.Templates.Data.Defaults.TOutHpHeaLow)
    "OAT or source fluid supply temperature (evaporator entering) in heating mode - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps",
      enable=have_hp));
  parameter Modelica.Units.SI.MassFlowRate mSouWwHeaHp_flow_nominal(
    min=0,
    start=mHeaWatHp_flow_nominal)
    "Source fluid mass flow rate in heating mode - Each unit"
    annotation(Evaluate=true,
      Dialog(group="Nominal condition – Heat pumps",
        enable=have_hp
          and typHp ==
            Buildings.Templates.Components.Types.HeatPump.WaterToWater));
  parameter Modelica.Units.SI.PressureDifference dpSouWwHeaHp_nominal(
    min=0,
    start=Buildings.Templates.Data.Defaults.dpChiWatChi)
    "Source fluid pressure drop in heating mode - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps",
      enable=have_hp
        and typHp ==
          Buildings.Templates.Components.Types.HeatPump.WaterToWater));
  final parameter Modelica.Units.SI.MassFlowRate mSouHeaHp_flow_nominal =
    if have_hp
    then (if typHp == Buildings.Templates.Components.Types.HeatPump.WaterToWater
      then mSouWwHeaHp_flow_nominal
      else Buildings.Templates.Data.Defaults.ratMFloAirByCapChi * abs(
        capHeaHp_nominal))
    else 1
    "Source fluid mass flow rate in heating mode - Each unit"
    annotation(Evaluate=true);
  final parameter Modelica.Units.SI.PressureDifference dpSouHeaHp_nominal =
    if have_hp
      and typHp == Buildings.Templates.Components.Types.HeatPump.WaterToWater
    then dpSouWwHeaHp_nominal else Buildings.Templates.Data.Defaults.dpAirChi
    "Source fluid pressure drop in heating mode - Each unit";
  parameter Modelica.Units.SI.HeatFlowRate capCooHp_nominal(start=0)
    "Cooling capacity - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps",
      enable=have_hp and is_rev));
  parameter Modelica.Units.SI.MassFlowRate mChiWatHp_flow_nominal(
    min=0,
    start=1)
    "CHW mass flow rate - Each unit"
    annotation(Evaluate=true,
      Dialog(group="Nominal condition – Heat pumps",
        enable=have_hp and is_rev));
  final parameter Modelica.Units.SI.PressureDifference dpChiWatHp_nominal =
    if have_hp and is_rev
    then dpHeaWatHp_nominal * (mChiWatHp_flow_nominal / mHeaWatHp_flow_nominal) ^ 2
    else 0
    "Pressure drop at design CHW mass flow rate - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps"));
  parameter Modelica.Units.SI.Temperature TChiWatSupHp_nominal(
    min=253.15,
    start=Buildings.Templates.Data.Defaults.TChiWatSup)
    "(Lowest) CHW supply temperature - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps",
      enable=have_hp and is_rev));
  final parameter Modelica.Units.SI.Temperature TChiWatRetHp_nominal =
    if have_hp and is_rev
    then TChiWatSupHp_nominal + abs(capCooHp_nominal) / cpChiWat_default /
      mChiWatHp_flow_nominal
    else Buildings.Templates.Data.Defaults.TChiWatRet
    "CHW return temperature - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps"));
  parameter Modelica.Units.SI.Temperature TSouCooHp_nominal(
    min=273.15,
    start=Buildings.Templates.Data.Defaults.TOutHpCoo)
    "OAT or source fluid supply temperature (condenser entering) in cooling mode - Each unit"
    annotation(Dialog(group="Nominal condition – Heat pumps",
      enable=have_hp and is_rev));
  parameter Modelica.Units.SI.MassFlowRate mSouWwCooHp_flow_nominal(
    min=0,
    start=mChiWatHp_flow_nominal)
    "Source fluid mass flow rate in cooling mode - Each unit"
    annotation(Evaluate=true,
      Dialog(group="Nominal condition – Heat pumps",
        enable=have_hp
          and typHp ==
            Buildings.Templates.Components.Types.HeatPump.WaterToWater
          and is_rev));
  final parameter Modelica.Units.SI.MassFlowRate mSouCooHp_flow_nominal =
    if have_hp and is_rev
    then (if typHp == Buildings.Templates.Components.Types.HeatPump.WaterToWater
      then mSouWwCooHp_flow_nominal
      else Buildings.Templates.Data.Defaults.ratMFloAirByCapChi * abs(
        capCooHp_nominal))
    else 1
    "Source fluid mass flow rate in cooling mode - Each unit"
    annotation(Evaluate=true);
  final parameter Modelica.Units.SI.PressureDifference dpSouCooHp_nominal =
    dpSouHeaHp_nominal * (mSouCooHp_flow_nominal / mSouHeaHp_flow_nominal) ^ 2
    "Source fluid pressure drop in cooling mode - Each unit";
  replaceable parameter Fluid.HeatPumps.ModularReversible.Data.TableData2DLoadDep.GenericHeatPump perHeaHp(
    fileName="",
    PLRSup={1},
    tabUppBou=if have_hp
      then [TSouHeaHp_nominal - 5, THeaWatSupHp_nominal;
        TSouHeaHp_nominal + 30, THeaWatSupHp_nominal]
      else [Buildings.Templates.Data.Defaults.TOutHpHeaLow - 5,
        Buildings.Templates.Data.Defaults.THeaWatSupMed;
        Buildings.Templates.Data.Defaults.TOutHpHeaLow + 30,
        Buildings.Templates.Data.Defaults.THeaWatSupMed],
    devIde="",
    use_TConOutForTab=true,
    use_TEvaOutForTab=false)
    constrainedby Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2DLoadDep.GenericHeatPump(
      mCon_flow_nominal=if have_hp then mHeaWatHp_flow_nominal else 1,
      mEva_flow_nominal=mSouHeaHp_flow_nominal,
      dpCon_nominal=if have_hp then dpHeaWatHp_nominal else 0,
      dpEva_nominal=dpSouHeaHp_nominal)
    "Performance data in heating mode"
    annotation(Dialog(group="Performance data – Heat pumps",
      enable=have_hp),
      choicesAllMatching=true,
      Placement(transformation(extent={{-40,10},{-20,30}})));
  replaceable parameter Fluid.Chillers.ModularReversible.Data.TableData2DLoadDep.Generic perCooHp(
    fileName="",
    PLRSup={1},
    tabLowBou=if have_hp and is_rev
      then [TSouCooHp_nominal - 30, TChiWatSupHp_nominal;
        TSouCooHp_nominal + 10, TChiWatSupHp_nominal]
      else [Buildings.Templates.Data.Defaults.TOutHpCoo - 30,
        Buildings.Templates.Data.Defaults.TChiWatSup;
        Buildings.Templates.Data.Defaults.TOutHpCoo + 10,
        Buildings.Templates.Data.Defaults.TChiWatSup],
    devIde="",
    use_TConOutForTab=false,
    use_TEvaOutForTab=true)
    constrainedby Buildings.Fluid.Chillers.ModularReversible.Data.TableData2DLoadDep.Generic(
      mCon_flow_nominal=mSouCooHp_flow_nominal,
      mEva_flow_nominal=if have_hp and is_rev then mChiWatHp_flow_nominal else 1,
      dpCon_nominal=dpSouCooHp_nominal,
      dpEva_nominal=dpChiWatHp_nominal)
    "Performance data in cooling mode"
    annotation(choicesAllMatching=true,
      Dialog(group="Performance data – Heat pumps",
        enable=have_hp and is_rev),
      Placement(transformation(extent={{-40,-28},{-20,-8}})));
  parameter Modelica.Units.SI.Power PHp_min(min=0) = 0
    "Minimum power when system is enabled with compressor cycled off - Each unit"
    annotation(Dialog(group="Performance data – Heat pumps",
      enable=have_hp));
  // RFE: Declare array parameters for unequally sized units.
  // The current implementation only supports equally sized units.
  parameter Modelica.Units.SI.HeatFlowRate capHeaPhp_nominal(start=0)
    "Heating capacity - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  parameter Modelica.Units.SI.MassFlowRate mHeaWatPhp_flow_nominal(
    min=0,
    start=1)
    "HW mass flow rate - Each unit"
    annotation(Evaluate=true,
      Dialog(group="Nominal condition – Polyvalent heat pumps",
        enable=have_php));
  parameter Modelica.Units.SI.PressureDifference dpHeaWatPhp_nominal(
    min=0,
    start=Buildings.Templates.Data.Defaults.dpChiWatChi)
    "Pressure drop at design HW mass flow rate - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  parameter Modelica.Units.SI.Temperature THeaWatSupPhp_nominal(
    min=273.15,
    start=Buildings.Templates.Data.Defaults.THeaWatSupMed)
    "(Highest) HW supply temperature - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  final parameter Modelica.Units.SI.Temperature THeaWatRetPhp_nominal =
    if have_php
    then THeaWatSupPhp_nominal - abs(capHeaPhp_nominal) / cpHeaWat_default /
      mHeaWatPhp_flow_nominal
    else Buildings.Templates.Data.Defaults.THeaWatRetMed
    "HW return temperature - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps"));
  parameter Modelica.Units.SI.Temperature TSouHeaPhp_nominal(
    min=220,
    start=Buildings.Templates.Data.Defaults.TOutHpHeaLow) =
    if have_hp then TSouHeaHp_nominal
    else Buildings.Templates.Data.Defaults.TOutHpHeaLow
    "OAT or source fluid supply temperature (evaporator entering) in heating mode - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  parameter Modelica.Units.SI.MassFlowRate mSouWwHeaPhp_flow_nominal(
    min=0,
    start=mHeaWatPhp_flow_nominal)
    "Source fluid mass flow rate in heating mode - Each unit"
    annotation(Evaluate=true,
      Dialog(group="Nominal condition – Polyvalent heat pumps",
        enable=have_php
          and typHp ==
            Buildings.Templates.Components.Types.HeatPump.WaterToWater));
  parameter Modelica.Units.SI.PressureDifference dpSouWwHeaPhp_nominal(
    min=0,
    start=Buildings.Templates.Data.Defaults.dpChiWatChi)
    "Source fluid pressure drop in heating mode - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php
        and typHp ==
          Buildings.Templates.Components.Types.HeatPump.WaterToWater));
  final parameter Modelica.Units.SI.MassFlowRate mSouHeaPhp_flow_nominal =
    if have_php
    then (if typHp == Buildings.Templates.Components.Types.HeatPump.WaterToWater
      then mSouWwHeaPhp_flow_nominal
      else Buildings.Templates.Data.Defaults.ratMFloAirByCapChi * abs(
      capHeaPhp_nominal))
    else 1
    "Source fluid mass flow rate in heating mode - Each unit"
    annotation(Evaluate=true);
  final parameter Modelica.Units.SI.PressureDifference dpSouHeaPhp_nominal =
    if have_php
      and typHp == Buildings.Templates.Components.Types.HeatPump.WaterToWater
    then dpSouWwHeaPhp_nominal else Buildings.Templates.Data.Defaults.dpAirChi
    "Source fluid pressure drop in heating mode - Each unit";
  parameter Modelica.Units.SI.HeatFlowRate capCooPhp_nominal(start=0)
    "Cooling capacity - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  parameter Modelica.Units.SI.MassFlowRate mChiWatPhp_flow_nominal(
    min=0,
    start=1)
    "CHW mass flow rate - Each unit"
    annotation(Evaluate=true,
      Dialog(group="Nominal condition – Polyvalent heat pumps",
        enable=have_php));
  parameter Modelica.Units.SI.PressureDifference dpChiWatPhp_nominal(start=0)
    "Pressure drop at design CHW mass flow rate - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  parameter Modelica.Units.SI.Temperature TChiWatSupPhp_nominal(
    min=253.15,
    start=Buildings.Templates.Data.Defaults.TChiWatSup)
    "(Lowest) CHW supply temperature - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  final parameter Modelica.Units.SI.Temperature TChiWatRetPhp_nominal =
    if have_php
    then TChiWatSupPhp_nominal + abs(capCooPhp_nominal) / cpChiWat_default /
      mChiWatPhp_flow_nominal
    else Buildings.Templates.Data.Defaults.TChiWatRet
    "CHW return temperature - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  parameter Modelica.Units.SI.Temperature TSouCooPhp_nominal(
    min=273.15,
    start=Buildings.Templates.Data.Defaults.TOutHpCoo) =
    if have_hp and is_rev then TSouCooHp_nominal
    else Buildings.Templates.Data.Defaults.TOutHpCoo
    "OAT or source fluid supply temperature (condenser entering) in cooling mode - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  parameter Modelica.Units.SI.MassFlowRate mSouWwCooPhp_flow_nominal(
    min=0,
    start=mChiWatPhp_flow_nominal)
    "Source fluid mass flow rate in cooling mode - Each unit"
    annotation(Evaluate=true,
      Dialog(group="Nominal condition – Polyvalent heat pumps",
        enable=have_php
          and typHp ==
            Buildings.Templates.Components.Types.HeatPump.WaterToWater));
  final parameter Modelica.Units.SI.MassFlowRate mSouCooPhp_flow_nominal =
    if have_php
    then (if typHp == Buildings.Templates.Components.Types.HeatPump.WaterToWater
      then mSouWwCooPhp_flow_nominal
      else Buildings.Templates.Data.Defaults.ratMFloAirByCapChi * abs(
        capCooPhp_nominal))
    else 1
    "Source fluid mass flow rate in cooling mode - Each unit"
    annotation(Evaluate=true);
  final parameter Modelica.Units.SI.PressureDifference dpSouCooPhp_nominal =
    dpSouHeaPhp_nominal *
      (mSouCooPhp_flow_nominal / mSouHeaPhp_flow_nominal) ^ 2
    "Source fluid pressure drop in cooling mode - Each unit";
  parameter Modelica.Units.SI.HeatFlowRate capHeaShcPhp_nominal(start=0)
    "Heating capacity in SHC mode - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  parameter Modelica.Units.SI.HeatFlowRate capCooShcPhp_nominal(start=0)
    "Cooling capacity in SHC mode - Each unit"
    annotation(Dialog(group="Nominal condition – Polyvalent heat pumps",
      enable=have_php));
  replaceable parameter
    Fluid.HeatPumps.ModularReversible.Data.TableData2DLoadDepSHC.Generic perPhp(
    devIde="",
    PLRHeaSup={1},
    PLRCooSup={1},
    PLRShcSup={1},
    fileNameHea="",
    fileNameCoo="",
    fileNameShc="",
    use_TConOutForTab=true,
    use_TEvaOutForTab=true,
    mCon_flow_nominal=if have_php then mHeaWatPhp_flow_nominal else 1,
    mEva_flow_nominal=if have_php then mChiWatPhp_flow_nominal else 1,
    dpCon_nominal=if have_php then dpHeaWatPhp_nominal else 0,
    dpEva_nominal=if have_php then dpChiWatPhp_nominal else 0)
    constrainedby Buildings.Fluid.HeatPumps.ModularReversible.Data.TableData2DLoadDepSHC.Generic(
      mCon_flow_nominal=if have_php then mHeaWatPhp_flow_nominal else 1,
      mEva_flow_nominal=if have_php then mChiWatPhp_flow_nominal else 1,
      dpCon_nominal=if have_php then dpHeaWatPhp_nominal else 0,
      dpEva_nominal=if have_php then dpChiWatPhp_nominal else 0)
    "Performance data - Each unit"
    annotation(Dialog(group="Performance data – Polyvalent heat pumps",
      enable=have_php),
      choicesAllMatching=true,
    Placement(transformation(extent={{20,-10},{40,10}})));
  parameter Modelica.Units.SI.Power PPhp_min(
    min=0,
    start=0) = 0
    "Minimum power when system is enabled with compressor cycled off - Each unit"
    annotation(Dialog(group="Performance data – Polyvalent heat pumps",
      enable=have_php));
annotation(defaultComponentPrefixes="parameter",
  defaultComponentName="datHp",
  Documentation(
    info="<html>
<p>
  This record provides the set of parameters for heat pump group models that
  can be found within
  <a href=\"modelica://Buildings.Templates.Plants.HeatPumps.Components.HeatPumpGroups\">
    Buildings.Templates.Plants.HeatPumps.Components.HeatPumpGroups</a>.
</p>
<p>Only identical heat pumps are currently supported.</p>
<p>
  The heat pump performance data are provided via the subrecords
  <code>perHeaHp</code> and <code>perCooHp</code> for the heating mode and the
  cooling mode, respectively. For the required format of the performance data
  files, please refer to the documentation of the block
  <a href=\"modelica://Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses.TableData2DLoadDep\">
    Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses.TableData2DLoadDep</a>.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Corrected default table lookup temperature flags <code>use_TConOutForTab</code> and <code>use_TEvaOutForTab</code> in <code>perHeaHp</code>, bound <code>mEva_flow_nominal</code> and <code>dpEva_nominal</code> in <code>perPhp</code> to chilled water parameters, and guarded disabled equipment parameter expressions with <code>have_hp</code>, <code>have_php</code>, and <code>is_rev</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
July 10, 2026, by Antoine Gautier:<br/>
Refactored for plants with polyvalent heat pumps.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4512\">#4512</a>.
</li>
<li>
  March 29, 2024, by Antoine Gautier:<br />
  First implementation.
</li>
</ul>
</html>"));
end HeatPumpGroup;
