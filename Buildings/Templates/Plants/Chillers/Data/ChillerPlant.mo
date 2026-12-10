within Buildings.Templates.Plants.Chillers.Data;
record ChillerPlant
  "Record for chiller plant"
  extends Modelica.Icons.Record;
  parameter Buildings.Templates.Plants.Chillers.Configuration.ChillerPlant cfg
    "Configuration parameters"
    annotation(Evaluate=true,
      Dialog(group="Configuration",
        enable=false));
  parameter Buildings.Templates.Plants.Chillers.Components.Data.Controller ctl(
    final cfg=cfg)
    "Controller"
    annotation(Dialog(group="Controls"));
  parameter Buildings.Templates.Plants.Chillers.Components.Data.ChillerGroup chi(
    final nChi=cfg.nChi,
    final typ=cfg.typChi,
    final typArrChi=cfg.typArrChi,
    mChiWatChi_flow_nominal=ctl.VChiWatChi_flow_nominal * cfg.rhoChiWat_default,
    mConWatChi_flow_nominal=if cfg.typChi ==
      Buildings.Templates.Components.Types.Chiller.WaterCooled
      then ctl.VConWatChi_flow_nominal * cfg.rhoCon_default
      else fill(0, cfg.nChi),
    capChi_nominal=ctl.capChi_nominal,
    TChiWatSupChi_nominal=ctl.TChiWatSupChi_nominal,
    TConWatChi_nominal=if cfg.typChi ==
      Buildings.Templates.Components.Types.Chiller.WaterCooled
      then {if chi.perChi[i].use_TConOutForTab
        then ctl.TConWatRetChi_nominal[i]
        else ctl.TConWatSupChi_nominal[i] for i in 1:cfg.nChi}
      else fill(Buildings.Templates.Data.Defaults.TConWatSup, cfg.nChi))
    "Chiller group"
    annotation(Dialog(group="Chillers"));
  parameter Buildings.Templates.Components.Data.PumpMultiple pumChiWatPri(
    final nPum=cfg.nPumChiWatPri,
    final rho_default=cfg.rhoChiWat_default,
    final typ=Buildings.Templates.Components.Types.Pump.Multiple,
    m_flow_nominal=if cfg.typArrPumChiWatPri ==
      Buildings.Templates.Components.Types.PumpArrangement.Dedicated
      then chi.mChiWatChi_flow_nominal
      else fill(
        ctl.VChiWatPri_flow_nominal * cfg.rhoChiWat_default /
          max(1, cfg.nPumChiWatPri),
        cfg.nPumChiWatPri))
    "Primary CHW pumps"
    annotation(Dialog(group="Primary CHW loop"));
  parameter Buildings.Templates.Components.Data.Valve valChiWatMinByp(
    final typ=Buildings.Templates.Components.Types.Valve.TwoWayModulating,
    m_flow_nominal=max(ctl.VChiWatChi_flow_min) * cfg.rhoChiWat_default,
    dpValve_nominal=Buildings.Templates.Data.Defaults.dpValBypMin)
    "CHW minimum flow bypass valve"
    annotation(Dialog(group="Primary CHW loop",
      enable=cfg.typDisChiWat ==
        Buildings.Templates.Plants.Chillers.Types.Distribution.Variable1Only));
  parameter Buildings.Templates.Components.Data.PumpMultiple pumChiWatSec(
    final nPum=cfg.nPumChiWatSec,
    final rho_default=cfg.rhoChiWat_default,
    final typ=if cfg.have_pumChiWatSec
      then Buildings.Templates.Components.Types.Pump.Multiple
      else Buildings.Templates.Components.Types.Pump.None,
    m_flow_nominal=if cfg.have_pumChiWatSec
      then fill(
        ctl.VChiWatSec_flow_nominal[1] * cfg.rhoChiWat_default /
          max(1, cfg.nPumChiWatSec),
        cfg.nPumChiWatSec)
      else fill(0, cfg.nPumChiWatSec))
    "Secondary CHW pumps"
    annotation(Dialog(group="Secondary CHW loop",
      enable=cfg.have_pumChiWatSec));
  parameter Buildings.Templates.Plants.Chillers.Components.Data.CoolerGroup coo(
    final nCoo=cfg.nCoo,
    final typCoo=cfg.typCoo,
    mConWatCoo_flow_nominal=if cfg.typChi ==
      Buildings.Templates.Components.Types.Chiller.WaterCooled
      then fill(
        sum(chi.mConWatChi_flow_nominal) / max(1, cfg.nCoo),
        cfg.nCoo)
      else fill(0, cfg.nCoo),
    TWetBulEnt_nominal=if cfg.typChi ==
      Buildings.Templates.Components.Types.Chiller.WaterCooled
      then ctl.TWetBulCooEnt_nominal
      else Buildings.Templates.Data.Defaults.TWetBulTowEnt,
    TConWatRet_nominal=if cfg.typChi ==
      Buildings.Templates.Components.Types.Chiller.WaterCooled
      then max(ctl.TConWatRetChi_nominal)
      else Buildings.Templates.Data.Defaults.TConWatRet,
    TConWatSup_nominal=if cfg.typChi ==
      Buildings.Templates.Components.Types.Chiller.WaterCooled
      then min(ctl.TConWatSupChi_nominal)
      else Buildings.Templates.Data.Defaults.TConWatSup,
    y_min=ctl.yFanCoo_min)
    "Cooler group"
    annotation(Dialog(group="CW loop",
      enable=cfg.typChi ==
        Buildings.Templates.Components.Types.Chiller.WaterCooled));
  parameter Buildings.Templates.Components.Data.PumpMultiple pumConWat(
    final nPum=cfg.nPumConWat,
    final rho_default=cfg.rhoCon_default,
    final typ=if cfg.typChi ==
      Buildings.Templates.Components.Types.Chiller.WaterCooled
      then Buildings.Templates.Components.Types.Pump.Multiple
      else Buildings.Templates.Components.Types.Pump.None,
    m_flow_nominal=if cfg.typChi ==
      Buildings.Templates.Components.Types.Chiller.WaterCooled
      then fill(
        sum(coo.mConWatCoo_flow_nominal) / max(1, cfg.nPumConWat),
        cfg.nPumConWat)
      else fill(0, cfg.nPumConWat))
    "CW pumps"
    annotation(Dialog(group="CW loop",
      enable=cfg.typChi ==
        Buildings.Templates.Components.Types.Chiller.WaterCooled));
  parameter Buildings.Templates.Plants.Chillers.Components.Data.Economizer eco(
    final typ=cfg.typEco,
    final rhoChiWat_default=cfg.rhoChiWat_default,
    mChiWat_flow_nominal=if cfg.typEco <>
      Buildings.Templates.Plants.Chillers.Types.Economizer.None
      then ctl.VChiWatEco_flow_nominal * cfg.rhoChiWat_default else 0,
    mConWat_flow_nominal=if cfg.typEco <>
      Buildings.Templates.Plants.Chillers.Types.Economizer.None
      then ctl.VConWatEco_flow_nominal * cfg.rhoCon_default else 0,
    dpChiWat_nominal=if cfg.typEco <>
      Buildings.Templates.Plants.Chillers.Types.Economizer.None
      then ctl.dpChiWatEco_nominal
      else Buildings.Templates.Data.Defaults.dpChiWatEco)
    "Waterside economizer"
    annotation(Dialog(group="Waterside economizer",
      enable=cfg.typEco <>
        Buildings.Templates.Plants.Chillers.Types.Economizer.None));
annotation(Documentation(
  info="<html>
<p>
  This record provides the set of sizing and operating parameters for CHW
  plant models that can be found within
  <a href=\"modelica://Buildings.Templates.Plants.Chillers\">
    Buildings.Templates.Plants.Chillers</a>.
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
</html>",
  revisions="<html>
<ul>
  <li>
    December 9, 2026, by Michael Wetter:<br/>
    Sized <code>valChiWatMinByp.dpValve_nominal</code> using <code>Buildings.Templates.Data.Defaults.dpValBypMin</code>. Sized headered <code>pumChiWatPri.m_flow_nominal</code> from <code>ctl.VChiWatPri_flow_nominal</code> and guarded condenser water and economizer parameter bindings against zero equipment counts and disabled arrays.<br/>
    This is for
    <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
  </li>
</ul>
</html>"));
end ChillerPlant;
