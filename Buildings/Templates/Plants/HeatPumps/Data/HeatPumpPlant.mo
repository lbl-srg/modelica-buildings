within Buildings.Templates.Plants.HeatPumps.Data;
record HeatPumpPlant
  "Record for heat pump plant"
  extends Modelica.Icons.Record;
  // Generic
  parameter Buildings.Templates.Plants.HeatPumps.Configuration.HeatPumpPlant cfg
    "Configuration parameters"
    annotation(Dialog(enable=false));
  parameter String id = ""
    "System tag"
    annotation(Dialog(tab="Advanced"));
  parameter Buildings.Templates.Plants.HeatPumps.Components.Data.Controller ctl(
    final cfg=cfg,
    VChiWatHp_flow_nominal=if cfg.have_hp and cfg.have_chiWat
      then hp.mChiWatHp_flow_nominal / cfg.rhoChiWat_default else 0,
    VChiWatPhp_flow_nominal=if cfg.have_php and cfg.have_chiWat
      then hp.mChiWatPhp_flow_nominal / cfg.rhoChiWat_default else 0,
    VHeaWatHp_flow_nominal=if cfg.have_hp and cfg.have_heaWat
      then hp.mHeaWatHp_flow_nominal / cfg.rhoHeaWat_default else 0,
    VHeaWatPhp_flow_nominal=if cfg.have_php and cfg.have_heaWat
      then hp.mHeaWatPhp_flow_nominal / cfg.rhoHeaWat_default else 0)
    "Controller"
    annotation(Dialog(group="Controls"));
  parameter Buildings.Templates.Plants.HeatPumps.Components.Data.HeatPumpGroup hp(
    final have_hp=cfg.have_hp,
    final have_php=cfg.have_php,
    final typHp=cfg.typHp,
    final is_rev=cfg.is_rev,
    final cpHeaWat_default=cfg.cpHeaWat_default,
    final cpChiWatPhp_default=cfg.cpChiWat_default,
    final cpSou_default=cfg.cpSou_default,
    capCooHp_nominal=ctl.capCooHp_nominal,
    capCooPhp_nominal=ctl.capCooPhp_nominal,
    capCooShcPhp_nominal=ctl.capCooShcPhp_nominal,
    capHeaHp_nominal=ctl.capHeaHp_nominal,
    capHeaPhp_nominal=ctl.capHeaPhp_nominal,
    capHeaShcPhp_nominal=ctl.capHeaShcPhp_nominal,
    TChiWatSupHp_nominal=ctl.TChiWatSup_nominal,
    TChiWatSupPhp_nominal=ctl.TChiWatSup_nominal,
    THeaWatSupHp_nominal=ctl.THeaWatSup_nominal,
    THeaWatSupPhp_nominal=ctl.THeaWatSup_nominal)
    "Nominal conditions and performance data"
    annotation(Dialog(group="Heat pumps and polyvalent units"));
  parameter Modelica.Units.SI.PressureDifference dpBalHeaWatHp_nominal(
    final min=0,
    start=0) = 0
    "HP HW balancing valve pressure drop at design HW flow"
    annotation(Dialog(group="Heat pumps and polyvalent units"));
  parameter Modelica.Units.SI.PressureDifference dpBalChiWatHp_nominal(
    final min=0,
    start=0) = 0
    "HP CHW balancing valve pressure drop at design CHW flow"
    annotation(Dialog(group="Heat pumps and polyvalent units"));
  parameter Modelica.Units.SI.PressureDifference dpBalHeaWatPhp_nominal(
    final min=0,
    start=0) = 0
    "Polyvalent unit HW balancing valve pressure drop at design HW flow"
    annotation(Dialog(group="Heat pumps and polyvalent units"));
  parameter Modelica.Units.SI.PressureDifference dpBalChiWatPhp_nominal(
    final min=0,
    start=0) = 0
    "Polyvalent unit CHW balancing valve pressure drop at design CHW flow"
    annotation(Dialog(group="Heat pumps and polyvalent units"));
  // HW loop
  final parameter Modelica.Units.SI.MassFlowRate mPumHeaWatPriDed_flow_nominal[cfg.nPumHeaWatPri] =
    {if i <= cfg.nHp and cfg.have_hp
      then (if not cfg.have_chiWat or cfg.have_pumChiWatPriDedHp
        then hp.mHeaWatHp_flow_nominal
        else max(hp.mHeaWatHp_flow_nominal, hp.mChiWatHp_flow_nominal))
      elseif cfg.have_php then hp.mHeaWatPhp_flow_nominal
      else 0 for i in 1:cfg.nPumHeaWatPri}
    "Dedicated primary HW pump mass flow rate";
  parameter Buildings.Templates.Components.Data.PumpMultiple pumHeaWatPri(
    final nPum=cfg.nPumHeaWatPri,
    final rho_default=cfg.rhoHeaWat_default,
    final typ=if cfg.typPumHeaWatPri <>
      Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.None
      then Buildings.Templates.Components.Types.Pump.Multiple
      else Buildings.Templates.Components.Types.Pump.None,
    m_flow_nominal=if cfg.typArrPumPri ==
      Buildings.Templates.Components.Types.PumpArrangement.Dedicated
      then mPumHeaWatPriDed_flow_nominal
      else fill(
        ((if cfg.have_hp then cfg.nHp * hp.mHeaWatHp_flow_nominal else 0) +
          (if cfg.have_php then cfg.nPhp * hp.mHeaWatPhp_flow_nominal else 0)) /
          max(cfg.nPumHeaWatPri, 1),
        cfg.nPumHeaWatPri))
    "Primary HW pumps"
    annotation(Dialog(group="Primary HW loop"));
  parameter Modelica.Units.SI.PressureDifference dpValCheHeaWat_nominal[cfg.nPumHeaWatPri](
    each start=0) = fill(
    Buildings.Templates.Data.Defaults.dpValChe, cfg.nPumHeaWatPri)
    "Primary (HW or common HW and CHW) pump check valve pressure drop at design flow rate (selection conditions) – Each unit"
    annotation(Dialog(group="Primary HW loop"));
  parameter Buildings.Templates.Components.Data.Valve valHeaWatMinByp(
    final typ=Buildings.Templates.Components.Types.Valve.TwoWayModulating,
    m_flow_nominal=if cfg.have_valHeaWatMinByp
      then max(
        if cfg.have_hp then ctl.VHeaWatHp_flow_min else 0,
        if cfg.have_php then ctl.VHeaWatPhp_flow_min else 0) *
        cfg.rhoHeaWat_default
      else max(
        if cfg.have_hp then hp.mHeaWatHp_flow_nominal else 0,
        if cfg.have_php then hp.mHeaWatPhp_flow_nominal else 0),
    dpValve_nominal=Buildings.Templates.Data.Defaults.dpValBypMin)
    "HW minimum flow bypass valve"
    annotation(Dialog(group="Primary HW loop",
      enable=cfg.have_valHeaWatMinByp));
  parameter Modelica.Units.SI.Volume VTanHeaWat(start=0) = if cfg.have_heaWat
    then 4 * 60 * ((if cfg.have_hp then cfg.nHp * hp.mHeaWatHp_flow_nominal else 0) +
      (if cfg.have_php then cfg.nPhp * hp.mHeaWatPhp_flow_nominal else 0)) /
      cfg.rhoHeaWat_default
    else 0
    "Volume of HW buffer tank"
    annotation(Dialog(group="Primary HW loop",
      enable=cfg.typTanHeaWat <>
        Buildings.Templates.Components.Types.IntegrationPoint.None));
  parameter Buildings.Templates.Components.Data.PumpMultiple pumHeaWatSec(
    final nPum=cfg.nPumHeaWatSec,
    final rho_default=cfg.rhoHeaWat_default,
    final typ=if cfg.typPumHeaWatSec ==
      Buildings.Templates.Plants.HeatPumps.Types.PumpsSecondary.Centralized
      then Buildings.Templates.Components.Types.Pump.Multiple
      else Buildings.Templates.Components.Types.Pump.None,
    m_flow_nominal=fill(
      ctl.VHeaWatSec_flow_nominal * cfg.rhoHeaWat_default / max(
        1, cfg.nPumHeaWatSec),
      cfg.nPumHeaWatSec))
    "Secondary HW pumps"
    annotation(Dialog(group="Secondary HW loop",
      enable=cfg.have_heaWat
        and cfg.typPumHeaWatSec ==
          Buildings.Templates.Plants.HeatPumps.Types.PumpsSecondary.Centralized));
  // CHW loop
  final parameter Modelica.Units.SI.MassFlowRate mPumChiWatPriDed_flow_nominal[cfg.nPumChiWatPri] =
    {if cfg.have_php and i >= cfg.nPumChiWatPri - cfg.nPhp + 1
      then hp.mChiWatPhp_flow_nominal
      elseif cfg.have_hp and cfg.have_chiWat then hp.mChiWatHp_flow_nominal
      else 0 for i in 1:cfg.nPumChiWatPri}
    "Dedicated primary CHW pump mass flow rate";
  parameter Buildings.Templates.Components.Data.PumpMultiple pumChiWatPri(
    final nPum=cfg.nPumChiWatPri,
    final rho_default=cfg.rhoChiWat_default,
    final typ=if cfg.typPumChiWatPri <>
      Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.None
      then Buildings.Templates.Components.Types.Pump.Multiple
      else Buildings.Templates.Components.Types.Pump.None,
    m_flow_nominal=if cfg.typArrPumPri ==
      Buildings.Templates.Components.Types.PumpArrangement.Dedicated
      then mPumChiWatPriDed_flow_nominal
      else fill(
        ((if cfg.have_hp and cfg.have_chiWat
          then hp.mChiWatHp_flow_nominal * cfg.nHp else 0) +
          (if cfg.have_php and cfg.have_chiWat
          then hp.mChiWatPhp_flow_nominal * cfg.nPhp else 0)) /
          max(cfg.nPumChiWatPri, 1),
        cfg.nPumChiWatPri))
    "Primary CHW pumps"
    annotation(Dialog(group="Primary CHW loop",
      enable=cfg.typPumChiWatPri <>
        Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.None
        or cfg.have_php));
  parameter Modelica.Units.SI.PressureDifference dpValCheChiWat_nominal[cfg.nPumChiWatPri](
    each start=0) = fill(
    Buildings.Templates.Data.Defaults.dpValChe, cfg.nPumChiWatPri)
    "Primary CHW pump check valve pressure drop at design flow rate (selection conditions) – Each unit"
    annotation(Dialog(group="Primary CHW loop",
      enable=cfg.typPumChiWatPri <>
        Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.None));
  parameter Buildings.Templates.Components.Data.Valve valChiWatMinByp(
    final typ=Buildings.Templates.Components.Types.Valve.TwoWayModulating,
    m_flow_nominal=if cfg.have_valChiWatMinByp
      then max(
        if cfg.have_hp and cfg.have_chiWat then ctl.VChiWatHp_flow_min else 0,
        if cfg.have_php and cfg.have_chiWat then ctl.VChiWatPhp_flow_min else 0) *
        cfg.rhoChiWat_default
      else max(
        if cfg.have_hp and cfg.have_chiWat then hp.mChiWatHp_flow_nominal else 0,
        if cfg.have_php and cfg.have_chiWat then hp.mChiWatPhp_flow_nominal else 0),
    dpValve_nominal=Buildings.Templates.Data.Defaults.dpValBypMin)
    "CHW minimum flow bypass valve"
    annotation(Dialog(group="Primary CHW loop",
      enable=cfg.have_valChiWatMinByp));
  parameter Modelica.Units.SI.Volume VTanChiWat(start=0) = if cfg.have_chiWat
    then 2 * 60 * ((if cfg.have_hp then cfg.nHp * hp.mChiWatHp_flow_nominal else 0) +
      (if cfg.have_php then cfg.nPhp * hp.mChiWatPhp_flow_nominal else 0)) /
      cfg.rhoChiWat_default
    else 0
    "Volume of HW buffer tank"
    annotation(Dialog(group="Primary CHW loop",
      enable=cfg.typTanChiWat <>
        Buildings.Templates.Components.Types.IntegrationPoint.None));
  parameter Buildings.Templates.Components.Data.PumpMultiple pumChiWatSec(
    final nPum=cfg.nPumChiWatSec,
    final rho_default=cfg.rhoChiWat_default,
    final typ=if cfg.typPumChiWatSec ==
      Buildings.Templates.Plants.HeatPumps.Types.PumpsSecondary.Centralized
      then Buildings.Templates.Components.Types.Pump.Multiple
      else Buildings.Templates.Components.Types.Pump.None,
    m_flow_nominal=fill(
      ctl.VChiWatSec_flow_nominal * cfg.rhoChiWat_default / max(
        1, cfg.nPumChiWatSec),
      cfg.nPumChiWatSec))
    "Secondary CHW pumps"
    annotation(Dialog(group="Secondary CHW loop",
      enable=cfg.typPumChiWatSec ==
        Buildings.Templates.Plants.HeatPumps.Types.PumpsSecondary.Centralized));
  // Sidestream HRC
  parameter Buildings.Templates.Components.Data.Chiller hrc(
    typ=if cfg.have_hrc
      then Buildings.Templates.Components.Types.Chiller.WaterCooled
      else Buildings.Templates.Components.Types.Chiller.None,
    TChiWatSup_nominal=ctl.TChiWatSup_nominal)
    "Chiller"
    annotation (Dialog(group="Sidestream heat recovery chiller", enable=cfg.have_hrc));
  parameter Buildings.Templates.Components.Data.PumpSingle pumChiWatHrc(
    final rho_default=cfg.rhoChiWat_default,
    final typ=if cfg.have_hrc
      then Buildings.Templates.Components.Types.Pump.Single
      else Buildings.Templates.Components.Types.Pump.None,
    m_flow_nominal=hrc.mChiWat_flow_nominal,
    dp_nominal=hrc.dpChiWat_nominal)
    "HRC CHW pump"
    annotation(Dialog(group="Sidestream heat recovery chiller",
      enable=cfg.have_hrc));
  parameter Buildings.Templates.Components.Data.PumpSingle pumHeaWatHrc(
    final rho_default=cfg.rhoHeaWat_default,
    final typ=if cfg.have_hrc
      then Buildings.Templates.Components.Types.Pump.Single
      else Buildings.Templates.Components.Types.Pump.None,
    m_flow_nominal=hrc.mCon_flow_nominal,
    dp_nominal=hrc.dpCon_nominal)
    "HRC HW pump"
    annotation(Dialog(group="Sidestream heat recovery chiller",
      enable=cfg.have_hrc));
annotation(defaultComponentName="dat",
  Documentation(
    info="<html>
<p>
  This record provides the set of sizing and operating parameters for the heat
  pump plant models within
  <a href=\"modelica://Buildings.Templates.Plants.HeatPumps\">
    Buildings.Templates.Plants.HeatPumps</a>.
</p>
<p>
  Most of the parameters should be assigned through the sub-record dedicated
  to the controller. All parameters that are also needed to parameterize other
  plant components are propagated from the controller sub-record to the
  corresponding equipment sub-records. Note that those parameter bindings are
  not final so they may be overwritten in case a component is parameterized at
  nominal conditions that differ from the design conditions specified in the
  controller sub-record.
</p>
<p>Only identical heat pumps are currently supported.</p>
<p>
  The heat pump performance data are provided via the subrecords
  <code>hp.perHeaHp</code> and <code>hp.perCooHp</code> for the heating mode
  and the cooling mode, respectively. For the required format of the
  performance data files, please refer to the documentation of the block
  <a href=\"modelica://Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses.TableData2DLoadDep\">
    Buildings.Fluid.HeatPumps.ModularReversible.RefrigerantCycle.BaseClasses.TableData2DLoadDep</a>.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Guarded disabled heat pump, polyvalent unit, and chilled water flow rate
references in <code>ctl</code>, <code>mPumHeaWatPriDed_flow_nominal</code>,
<code>pumHeaWatPri</code>, <code>valHeaWatMinByp</code>,
<code>VTanHeaWat</code>, <code>mPumChiWatPriDed_flow_nominal</code>,
<code>pumChiWatPri</code>, <code>valChiWatMinByp</code>, and
<code>VTanChiWat</code>, and corrected the dialog enable condition for
<code>pumChiWatPri</code>.<br/>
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
end HeatPumpPlant;
