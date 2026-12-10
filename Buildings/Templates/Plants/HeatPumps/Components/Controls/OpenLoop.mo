within Buildings.Templates.Plants.HeatPumps.Components.Controls;
block OpenLoop
  "Open-loop controller"
  extends Buildings.Templates.Plants.HeatPumps.Components.Interfaces.PartialController(
    final typ=Buildings.Templates.Plants.HeatPumps.Types.Controller.OpenLoop);
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant THeaWatSupSet[nHp + nPhp](
    y(each final unit="K", each displayUnit="degC"),
    each k=Buildings.Templates.Data.Defaults.THeaWatSupMed)
    "HW supply temperature set point"
    annotation(Placement(transformation(extent={{-20,310},{-40,330}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TChiWatSupSet[nHp + nPhp](
    y(each final unit="K", each displayUnit="degC"),
    each k=Buildings.Templates.Data.Defaults.TChiWatSup)
    "CHW supply temperature set point"
    annotation(Placement(transformation(extent={{-20,270},{-40,290}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1ValHeaWatHpInlIso[nHp](
    each table=[0, 0; 1, 1; 3, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_hp and cfg.have_heaWat and cfg.have_valHpInlIso
    "Heat pump inlet HW isolation valve opening signal"
    annotation(Placement(transformation(extent={{-100,250},{-120,270}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1ValHeaWatHpOutIso[nHp](
    each table=[0, 0; 1, 1; 3, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_hp and cfg.have_heaWat and cfg.have_valHpOutIso
    "Heat pump outlet HW isolation valve opening signal"
    annotation(Placement(transformation(extent={{-100,210},{-120,230}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1ValChiWatHpInlIso[nHp](
    each table=[0, 0; 3.1, 1; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_hp and cfg.have_chiWat and cfg.have_valHpInlIso
    "Heat pump inlet CHW isolation valve opening signal"
    annotation(Placement(transformation(extent={{-100,-90},{-120,-70}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1ValChiWatHpOutIso[nHp](
    each table=[0, 0; 3.1, 1; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_hp and cfg.have_chiWat and cfg.have_valHpOutIso
    "Heat pump outlet CHW isolation valve opening signal"
    annotation(Placement(transformation(extent={{-100,-130},{-120,-110}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1Hp[nHp](
    each table=if cfg.is_rev then [0, 0; 1, 1; 3, 0; 3.1, 1; 5, 0] else [0, 0; 1, 1; 3, 0; 5, 0],
    each timeScale=1000,
    each period=5000) if cfg.have_hp
    "Heat pump start/stop command"
    annotation(Placement(transformation(extent={{-100,330},{-120,350}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1HeaHp[nHp](
    each table=[0, 1; 3.05, 0; 5, 0],
    each timeScale=1000,
    each period=5000) if cfg.have_hp and cfg.is_rev
    "Heat pump heating mode command"
    annotation(Placement(transformation(extent={{-100,290},{-120,310}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1PumHeaWatPri[cfg.nPumHeaWatPri](
    table={
      if cfg.typArrPumPri ==
        Buildings.Templates.Components.Types.PumpArrangement.Headered
      then (if cfg.have_php
        then [0, 0; 1, 1; 3, 1; 4, 0; 5, 0]
        else [0, 0; 1, 1; 3, 0; 4, 0; 5, 0])
      elseif i > cfg.nHp
      then [0, 0; 1, 1; 3, 1; 4, 0; 5, 0]
      elseif cfg.is_rev and not cfg.have_pumChiWatPriDedHp
      then [0, 0; 1, 1; 3, 0; 3.1, 1; 5, 0]
      else [0, 0; 1, 1; 3, 0; 4, 0; 5, 0]
      for i in 1:cfg.nPumHeaWatPri},
    each timeScale=1000,
    each period=5000)
    if cfg.typPumHeaWatPri <> Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.None
    "Primary HW pump start/stop command"
    annotation (Placement(transformation(extent={{-100,170},{-120,190}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1PumChiWatPri[cfg.nPumChiWatPri](
    each table=[0, 0; 3.1, 1; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.typPumChiWatPri <> Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.None
    "Primary CHW pump start/stop command"
    annotation(Placement(transformation(extent={{-100,-210},{-120,-190}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1PumHeaWatSec[cfg.nPumHeaWatSec](
    each table=if cfg.have_php or cfg.have_hrc
      then [0, 0; 1, 1; 4, 0; 5, 0]
      else [0, 0; 1, 1; 3, 0; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.typPumHeaWatSec <>
      Buildings.Templates.Plants.HeatPumps.Types.PumpsSecondary.None
    "Secondary HW pump start/stop command"
    annotation(Placement(transformation(extent={{-100,130},{-120,150}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1PumChiWatSec[cfg.nPumChiWatSec](
    each table=[0, 0; 3.1, 1; 5, 1],
    each timeScale=1000,
    each period=5000)
    if cfg.typPumChiWatSec <>
      Buildings.Templates.Plants.HeatPumps.Types.PumpsSecondary.None
    "Secondary CHW pump start/stop command"
    annotation(Placement(transformation(extent={{-100,-250},{-120,-230}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yPumHeaWatSec(k=1)
    if cfg.typPumHeaWatSec <>
      Buildings.Templates.Plants.HeatPumps.Types.PumpsSecondary.None
    "Secondary HW pump speed signal"
    annotation(Placement(transformation(extent={{-60,130},{-80,150}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yPumChiWatSec(k=1)
    if cfg.typPumChiWatSec <>
      Buildings.Templates.Plants.HeatPumps.Types.PumpsSecondary.None
    "Secondary CHW pump speed signal"
    annotation(Placement(transformation(extent={{-140,-250},{-160,-230}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yPumHeaWatPriHdr(
    k=dat.yPumHeaWatPriHdrSet)
    if cfg.typPumHeaWatPri == Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.Variable
    and cfg.typArrPumPri ==
        Buildings.Templates.Components.Types.PumpArrangement.Headered
    "Headered primary HW pump speed signal"
    annotation(Placement(transformation(extent={{-60,170},{-80,190}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yPumChiWatPriHdr(
    k=dat.yPumChiWatPriHdrSet)
    if cfg.typPumChiWatPri == Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.Variable
     and cfg.typArrPumPri == Buildings.Templates.Components.Types.PumpArrangement.Headered
    "Headered primary CHW pump speed signal"
    annotation(Placement(transformation(extent={{-60,-210},{-80,-190}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yPumHeaWatPriDed[cfg.nPumHeaWatPri](
     k=cat(1, fill(dat.yPumHeaWatPriDedHpSet, cfg.nHp), fill(dat.yPumHeaWatPriDedPhpSet,
        cfg.nPhp))) if cfg.typPumHeaWatPri == Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.Variable
     and cfg.typArrPumPri == Buildings.Templates.Components.Types.PumpArrangement.Dedicated
    "Dedicated primary HW pump speed signal"
    annotation (Placement(transformation(extent={{-20,170},{-40,190}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yPumChiWatPriDed[cfg.nPumChiWatPri](
     k=if cfg.have_pumChiWatPriDedHp then cat(1, fill(dat.yPumChiWatPriDedHpSet,
        cfg.nHp), fill(dat.yPumChiWatPriDedPhpSet, cfg.nPhp)) else fill(dat.yPumChiWatPriDedPhpSet,
        cfg.nPhp)) if cfg.typArrPumPri == Buildings.Templates.Components.Types.PumpArrangement.Dedicated
     and cfg.typPumChiWatPri == Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.Variable
    "Dedicated primary CHW pump speed signal"
    annotation (Placement(transformation(extent={{-20,-210},{-40,-190}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1ValChiWatPhpInlIso[nPhp](
    each table=[0, 0; 3.1, 1; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_php and cfg.have_chiWat and cfg.have_valPhpInlIso
    "Polyvalent HP inlet CHW isolation valve opening signal"
    annotation(Placement(transformation(extent={{-40,-90},{-60,-70}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1ValChiWatPhpOutIso[nPhp](
    each table=[0, 0; 3.1, 1; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_php and cfg.have_chiWat and cfg.have_valPhpOutIso
    "Polyvalent HP outlet CHW isolation valve opening signal"
    annotation(Placement(transformation(extent={{-40,-130},{-60,-110}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1ValHeaWatPhpInlIso[nPhp](
    each table=[0, 0; 1, 1; 4, 0; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_php and cfg.have_heaWat and cfg.have_valPhpInlIso
    "Polyvalent HP inlet HW isolation valve opening signal"
    annotation(Placement(transformation(extent={{-60,250},{-80,270}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1ValHeaWatPhpOutIso[nPhp](
    each table=[0, 0; 1, 1; 4, 0; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_php and cfg.have_heaWat and cfg.have_valPhpOutIso
    "Polyvalent HP outlet HW isolation valve opening signal"
    annotation(Placement(transformation(extent={{-60,210},{-80,230}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1HeaPhp[nPhp](
    each table=[0, 0; 1, 1; 4, 0; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_php
    "Polyvalent HP heating on/off command"
    annotation(Placement(transformation(extent={{-60,350},{-80,370}})));
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1CooPhp[nPhp](
    each table=[0, 0; 3.1, 1; 5, 0],
    each timeScale=1000,
    each period=5000)
    if cfg.have_php
    "Polyvalent HP cooling on/off command"
    annotation(Placement(transformation(extent={{-60,310},{-80,330}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yValHeaWatMinByp(
    y(final unit="1"),
    k=0.5)
    if cfg.have_valHeaWatMinByp
    "HW minimum flow bypass valve opening signal";
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant yValChiWatMinByp(
    y(final unit="1"),
    k=0.5)
    if cfg.have_valChiWatMinByp
    "CHW minimum flow bypass valve opening signal";
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1Hrc(
    table=[0, 0; 3.1, 1; 4, 0; 5, 0],
    timeScale=1000,
    period=5000)
    if cfg.have_hrc
    "Sidestream HRC start/stop command";
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1CooHrc(
    table=[0, 1; 3.5, 0; 5, 0],
    timeScale=1000,
    period=5000)
    if cfg.have_hrc
    "Sidestream HRC cooling mode command";
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant THeaWatSupHrcSet(
    y(final unit="K", displayUnit="degC"),
    k=Buildings.Templates.Data.Defaults.THeaWatSupMed)
    if cfg.have_hrc
    "Sidestream HRC HW supply temperature setpoint";
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant TChiWatSupHrcSet(
    y(final unit="K", displayUnit="degC"),
    k=Buildings.Templates.Data.Defaults.TChiWatSup)
    if cfg.have_hrc
    "Sidestream HRC CHW supply temperature setpoint";
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1PumChiWatHrc(
    table=[0, 0; 3.1, 1; 4, 0; 5, 0],
    timeScale=1000,
    period=5000)
    if cfg.have_hrc
    "Sidestream HRC CHW pump start/stop command";
  Buildings.Controls.OBC.CDL.Logical.Sources.TimeTable y1PumHeaWatHrc(
    table=[0, 0; 3.1, 1; 4, 0; 5, 0],
    timeScale=1000,
    period=5000)
    if cfg.have_hrc
    "Sidestream HRC HW pump start/stop command";
equation
  /* Control point connection - start */
  connect(TChiWatSupSet[nHp + 1:nHp + nPhp].y, busPhp.TChiWatSet);
  connect(THeaWatSupSet[nHp + 1:nHp + nPhp].y, busPhp.THeaWatSet);
  connect(y1Hp.y[1], busHp.y1);
  connect(y1HeaHp.y[1], busHp.y1Hea);
  connect(y1PumChiWatPri.y[1], busPumChiWatPri.y1);
  connect(yPumChiWatPriHdr.y, busPumChiWatPri.y);
  connect(yPumChiWatPriDed.y, busPumChiWatPri.y);
  connect(y1PumChiWatSec.y[1], busPumChiWatSec.y1);
  connect(yPumChiWatSec.y, busPumChiWatSec.y);
  connect(y1PumHeaWatPri.y[1], busPumHeaWatPri.y1);
  connect(yPumHeaWatPriHdr.y, busPumHeaWatPri.y);
  connect(yPumHeaWatPriDed.y, busPumHeaWatPri.y);
  connect(y1PumHeaWatSec.y[1], busPumHeaWatSec.y1);
  connect(yPumHeaWatSec.y, busPumHeaWatSec.y);
  connect(TChiWatSupSet[1:nHp].y, busHp.TChiWatSet);
  connect(THeaWatSupSet[1:nHp].y, busHp.THeaWatSet);
  connect(y1CooPhp.y[1], busPhp.y1Coo);
  connect(y1HeaPhp.y[1], busPhp.y1Hea);
  connect(y1ValChiWatHpInlIso.y[1], busValChiWatHpInlIso.y1);
  connect(y1ValChiWatHpOutIso.y[1], busValChiWatHpOutIso.y1);
  connect(y1ValHeaWatHpInlIso.y[1], busValHeaWatHpInlIso.y1);
  connect(y1ValHeaWatHpOutIso.y[1], busValHeaWatHpOutIso.y1);
  connect(y1ValChiWatPhpInlIso.y[1], busValChiWatPhpInlIso.y1);
  connect(y1ValChiWatPhpOutIso.y[1], busValChiWatPhpOutIso.y1);
  connect(y1ValHeaWatPhpInlIso.y[1], busValHeaWatPhpInlIso.y1);
  connect(y1ValHeaWatPhpOutIso.y[1], busValHeaWatPhpOutIso.y1);
  connect(yValHeaWatMinByp.y, busValHeaWatMinByp.y);
  connect(yValChiWatMinByp.y, busValChiWatMinByp.y);
  connect(y1Hrc.y[1], busHrc.y1);
  connect(y1CooHrc.y[1], busHrc.y1Coo);
  connect(THeaWatSupHrcSet.y, busHrc.THeaWatSet);
  connect(TChiWatSupHrcSet.y, busHrc.TChiWatSet);
  connect(y1PumChiWatHrc.y[1], busPumChiWatHrc.y1);
  connect(y1PumHeaWatHrc.y[1], busPumHeaWatHrc.y1);
  /* Control point connection - stop */
annotation(defaultComponentName="ctl",
  Documentation(
    info="<html>
<p>
  This is an open loop controller providing control inputs for the plant model
  <a href=\"modelica://Buildings.Templates.Plants.HeatPumps.AirToWater\">
    Buildings.Templates.Plants.HeatPumps.AirToWater</a>. It is only used for
  testing purposes.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Added open-loop control signals for minimum-flow bypass valves and sidestream
heat recovery chiller sub-buses, guarded <code>y1PumHeaWatPri</code> with
<code>cfg.typPumHeaWatPri</code>, and aligned heat pump, isolation valve, and
pump time tables.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
July 10, 2026, by Antoine Gautier:<br/>
Updated for plants with polyvalent heat pumps.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4512\">#4512</a>.
</li>
<li>
  March 29, 2024, by Antoine Gautier:<br />
  First implementation.
</li>
</ul>
</html>"));
end OpenLoop;
