within Buildings.Templates.Plants.Chillers.Components.Controls;
block G36
  "Guideline 36 controller for CHW plant"
  extends Buildings.Templates.Plants.Chillers.Components.Interfaces.PartialController(
    final typ=Buildings.Templates.Plants.Chillers.Types.Controller.G36);
  final parameter Boolean closeCoupledPlant = is_clsCpl
    "True: the plant is close coupled, i.e. the pipe length from the chillers to cooling towers does not exceed approximately 30 m";
  // ---- General: Chiller configuration ----
  final parameter Boolean have_parChi = cfg.typArrChi ==
    Buildings.Templates.Plants.Chillers.Types.ChillerArrangement.Parallel
    "Flag: true means that the plant has parallel chillers";
  parameter Boolean have_ponChi = false
    "True: have pony chiller"
    annotation(Evaluate=true,
      Dialog(group="Chiller configuration"));
  parameter Boolean use_loadShed = false
    "Set to true if a load shed logic is used"
    annotation(Dialog(group="Plant configuration",
      enable=cfg.typDisChiWat <>
        Buildings.Templates.Plants.Chillers.Types.Distribution.Variable1Only));
  parameter Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.ChillersAndStages chiTyp[cfg.nChi] =
    fill(
      Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.ChillersAndStages.VariableSpeedCentrifugal,
      cfg.nChi)
    "Chiller type. Recommended staging order: positive displacement, variable speed centrifugal, constant speed centrifugal"
    annotation(Dialog(group="Chiller configuration"));
  final parameter Real chiDesCap[cfg.nChi](each final unit="W") =
    dat.capChi_nominal
    "Design chiller capacities vector";
  final parameter Real chiMinCap[cfg.nChi](each final unit="W") =
    dat.capUnlChi_min
    "Chiller minimum cycling loads vector";
  final parameter Real TChiWatSupMin[cfg.nChi](
    each final unit="K",
    each displayUnit="degC") = dat.TChiWatSupChi_nominal
    "Minimum chilled water supply temperature";
  final parameter Real dTChiMinLif[cfg.nChi] = dat.dTLifChi_min
    "Minimum LIFT of each chiller";
  final parameter Real dTChiMaxLif[cfg.nChi] = dat.dTLifChi_nominal
    "Maximum LIFT of each chiller";
  // ---- General: Waterside economizer ----
  final parameter Boolean have_WSE = cfg.typEco <>
    Buildings.Templates.Plants.Chillers.Types.Economizer.None
    "True if the plant has a waterside economizer. When the plant has a waterside economizer, the condenser water pump speed must be variable";
  final parameter Real heaExcAppDes(unit="K", displayUnit="K") =
    dat.dTAppEco_nominal
    "Design heat exchanger approach";
  final parameter Boolean have_byPasValCon = cfg.typEco ==
    Buildings.Templates.Plants.Chillers.Types.Economizer.HeatExchangerWithValve
    "True: chilled water flow through economizer is controlled using heat exchanger bypass valve";
  // ----- General: Chilled water pump ---
  final parameter Integer nChiWatPum = cfg.nPumChiWatPri
    "Total number of chilled water pumps";
  final parameter Integer nSenChiWatPum = cfg.nSenDpChiWatRem
    "Total number of remote differential pressure sensors hardwired to the plant controller";
  // ---- General: Condenser water pump ----
  final parameter Integer nConWatPum = cfg.nPumConWat
    "Total number of condenser water pumps";
  final parameter Boolean have_fixSpeConWatPum = not cfg.have_pumConWatVar
    "True: the plant has fixed speed condenser water pumps. When the plant has waterside economizer, it must be false";
  final parameter Boolean have_heaConWatPum = cfg.typArrPumConWat ==
    Buildings.Templates.Components.Types.PumpArrangement.Headered
    "True: headered condenser water pumps";
  // ---- General: Cooling tower ----
  final parameter Integer nTowCel = cfg.nCoo
    "Total number of cooling tower cells";
  final parameter Real cooTowAppDes(unit="K", displayUnit="K") =
    dat.dTAppCoo_nominal
    "Design cooling tower approach";
  // ---- Plant enable ----
  final parameter Real TChiLocOut(final unit="K", displayUnit="degC") =
    dat.TOutChiWatLck
    "Outdoor air lockout temperature below which the chiller plant should be disabled";
  // ---- Waterside economizer ----
  final parameter Real TOutWetDes(final unit="K", displayUnit="degC") =
    dat.TWetBulCooEnt_nominal
    "Design outdoor air wet bulb temperature";
  final parameter Real VHeaExcDes_flow(final unit="m3/s") =
    dat.VChiWatEco_flow_nominal
    "Design heat exchanger chilled water volume flow rate";
  final parameter Real dpDes = dat.dpChiWatEco_nominal
    "Design pressure difference across the chilled water side economizer";
  // ---- Head pressure ----
  final parameter Real minConWatPumSpe(final unit="1") = dat.yPumConWat_min
    "Minimum condenser water pump speed";
  final parameter Real minHeaPreValPos(final unit="1") =
    dat.yValConWatChiIso_min
    "Minimum head pressure control valve position";
  // ---- Minimum flow bypass ----
  final parameter Real minFloSet[cfg.nChi](each final unit="m3/s") =
    dat.VChiWatChi_flow_min
    "Minimum chilled water flow through each chiller";
  final parameter Real maxFloSet[cfg.nChi](each final unit="m3/s") =
    dat.VChiWatChi_flow_nominal
    "Maximum chilled water flow through each chiller";
  // ---- Chilled water pumps ----
  final parameter Real minChiWatPumSpe(unit="1") = dat.yPumChiWatPri_min
    "Minimum pump speed";
  final parameter Real maxChiWatPumSpe(unit="1") = 1 "Maximum pump speed";
  final parameter Integer nPum_nominal(final max=nChiWatPum, final min=1) =
    dat.cfg.nPumChiWatPri
    "Total number of pumps that operate at design conditions";
  final parameter Real VChiWat_flow_nominal(unit="m3/s") =
    dat.VChiWatPri_flow_nominal
    "Total plant design chilled water flow rate";
  final parameter Real maxLocDp(unit="Pa") = dat.dpChiWatLocSet_max
    "Maximum chilled water loop local differential pressure setpoint";
  // ---- Plant reset ----
  final parameter Real dpChiWatMin[nSenChiWatPum](
    each final unit="Pa",
    each displayUnit="Pa") = dat.dpChiWatRemSet_min
    "Minimum chilled water differential pressure setpoint, the array size equals the number of remote pressure sensors";
  final parameter Real dpChiWatMax[nSenChiWatPum](
    each final unit="Pa",
    each displayUnit="Pa") = dat.dpChiWatRemSet_max
    "Maximum chilled water differential pressure setpoint, the array size equals the number of remote pressure sensors";
  final parameter Real TPlaChiWatSupMax(final unit="K", displayUnit="degC") =
    dat.TChiWatSup_max
    "Maximum chilled water supply temperature setpoint used in plant reset logic";
  // ---- Staging up and down process ----
  final parameter Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator chiIsoValTyp =
    if cfg.typValChiWatChiIso ==
    Buildings.Templates.Components.Types.Valve.TwoWayTwoPosition
    then Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition
    else Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating
    "Chilled water isolation valve type"
    annotation(Evaluate=true);
  parameter Boolean have_twoPosEndSwiChiVal = false
    "True for chiller CHW isolation valves with end switch status feedback"
    annotation(Dialog(group="Chiller configuration",
      enable=chiIsoValTyp ==
        Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.TwoPosition));
  parameter Boolean have_modPosChiVal = false
    "True for chiller CHW isolation valves with position feedback"
    annotation(Dialog(group="Chiller configuration",
      enable=chiIsoValTyp ==
        Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Types.Actuator.Modulating));
  // ---- Cooling tower: fan speed ----
  final parameter Real fanSpeMin(unit="1") = dat.yFanCoo_min
    "Minimum tower fan speed";
  // Fan speed control: controlling condenser return water temperature when WSE is not enabled
  final parameter Real TConWatSup_nominal[cfg.nChi](
    each final unit="K",
    each displayUnit="degC") = dat.TConWatSupChi_nominal
    "Condenser water supply temperature (condenser entering) of each chiller";
  final parameter Real TConWatRet_nominal[cfg.nChi](
    each final unit="K",
    each displayUnit="degC") = dat.TConWatRetChi_nominal
    "Condenser water return temperature (condenser leaving) of each chiller";
  // ---- Cooling tower: staging ----
  parameter Boolean have_towInlIsoVal = cfg.typValCooInlIso ==
    Buildings.Templates.Components.Types.Valve.TwoWayTwoPosition
    "True: tower cells have the inlet isolation valve"
    annotation(Evaluate=true,
      Dialog(group="Cooling tower configuration"));
  parameter Boolean have_towOutIsoVal = cfg.typValCooOutIso ==
    Buildings.Templates.Components.Types.Valve.TwoWayTwoPosition
    "True: tower cells have the outlet isolation valve"
    annotation(Evaluate=true,
      Dialog(group="Cooling tower configuration"));
  parameter Boolean have_towIsoValEndSwi = false
    "True: tower cells isolation valves have end switch status feedback"
    annotation(Dialog(group="Cooling tower configuration",
      enable=cfg.typChi ==
        Buildings.Templates.Components.Types.Chiller.WaterCooled
        and (cfg.typValCooInlIso ==
          Buildings.Templates.Components.Types.Valve.TwoWayTwoPosition
          or cfg.typValCooOutIso ==
            Buildings.Templates.Components.Types.Valve.TwoWayTwoPosition)));
  // ---- Cooling tower: Water level control ----
  final parameter Modelica.Units.SI.Height watLevMin = dat.hLevCoo_min
    "Minimum cooling tower water level recommended by manufacturer";
  final parameter Modelica.Units.SI.Height watLevMax = dat.hLevCoo_max
    "Maximum cooling tower water level recommended by manufacturer";
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Controller ctl(
    final have_airCoo=cfg.typChi ==
      Buildings.Templates.Components.Types.Chiller.AirCooled,
    final chiDesCap=chiDesCap,
    final chiHeaPreCon=typCtlHea,
    final chiIsoValTyp=chiIsoValTyp,
    final chiMinCap=chiMinCap,
    final chiTyp=chiTyp,
    final have_senDpChiWatRemWir=have_senDpChiWatRemWir,
    kMinFloBypCon=0.5,
    final closeCoupledPlant=closeCoupledPlant,
    final conWatPumStaMat=dat.staPumConWat,
    final cooTowAppDes=cooTowAppDes,
    final desConWatPumSpe=dat.yPumConWatSta_nominal,
    TiEcoVal=60,
    TiChiWatPum=60,
    final dpChiWatMax=dpChiWatMax,
    final dpChiWatMin=dpChiWatMin,
    final dpDes=dpDes,
    final dTChiMinLif=dTChiMinLif,
    final dTChiMaxLif=dTChiMaxLif,
    final fanSpeMin=fanSpeMin,
    final have_byPasValCon=have_byPasValCon,
    final have_fixSpeConWatPum=have_fixSpeConWatPum,
    final have_heaConWatPum=have_heaConWatPum,
    final have_modPosChiVal=have_modPosChiVal,
    final have_towInlIsoVal=have_towInlIsoVal or have_towOutIsoVal,
    final have_towOutIsoVal=have_towOutIsoVal,
    final have_towIsoValEndSwi=have_towIsoValEndSwi,
    final have_twoPosEndSwiChiVal=have_twoPosEndSwiChiVal,
    final have_parChi=have_parChi,
    final have_ponChi=have_ponChi,
    final have_WSE=have_WSE,
    final heaExcAppDes=heaExcAppDes,
    final maxChiWatPumSpe=maxChiWatPumSpe,
    final maxFloSet=maxFloSet,
    final maxLocDp=maxLocDp,
    final minChiWatPumSpe=minChiWatPumSpe,
    final minConWatPumSpe=minConWatPumSpe,
    final minFloSet=minFloSet,
    final minHeaPreValPos=minHeaPreValPos,
    final nChi=cfg.nChi,
    final nChiWatPum=nChiWatPum,
    final nConWatPum=nConWatPum,
    final nPum_nominal=nPum_nominal,
    final nSenChiWatPum=nSenChiWatPum,
    final nTowCel=nTowCel,
    final use_loadShed=use_loadShed,
    final staMat=dat.staChi,
    final TChiLocOut=TChiLocOut,
    final TChiWatSupMin=TChiWatSupMin,
    final TConWatRet_nominal=TConWatRet_nominal,
    final TConWatSup_nominal=TConWatSup_nominal,
    final TOutWetDes=TOutWetDes,
    final towCelOnSet=dat.staCoo,
    final TPlaChiWatSupMax=TPlaChiWatSupMax,
    final VChiWat_flow_nominal=VChiWat_flow_nominal,
    final VHeaExcDes_flow=VHeaExcDes_flow,
    kCouPla=0.1,
    TiCouPla=60,
    final watLevMax=watLevMax,
    final watLevMin=watLevMin,
    wseSta(
      final desSpe=if cfg.typEco ==
        Buildings.Templates.Plants.Chillers.Types.Economizer.HeatExchangerWithPump
        then dat.yPumChiWatEco_nominal else 1))
    "Plant controller"
    annotation(Placement(transformation(extent={{0,-40},{20,40}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant RFE_watLev(
    k=0.1,
    y(final unit="m"))
    "Add tower basin model with water level and heating demand signal"
    annotation(Placement(transformation(extent={{-110,-190},{-90,-170}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqResChiWatAirHan(
    final nin=nAirHan)
    "Sum of CHW reset requests from AHU"
    annotation(Placement(transformation(extent={{230,110},{210,130}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqPlaChiWatEquZon(
    final nin=nEquZon)
    "Sum of CHW plant requests from zone equipment"
    annotation(Placement(transformation(extent={{230,-130},{210,-110}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqResChiWatEquZon(
    final nin=nEquZon)
    "Sum of CHW reset requests from zone equipment"
    annotation(Placement(transformation(extent={{230,-170},{210,-150}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqPlaChiWatAirHan(
    final nin=nAirHan)
    "Sum of CHW plant requests from AHU"
    annotation(Placement(transformation(extent={{230,150},{210,170}})));
  Buildings.Controls.OBC.CDL.Integers.Add reqPlaChiWat
    "Sum of CHW plant requests of all loads served"
    annotation(Placement(transformation(extent={{190,144},{170,164}})));
  Buildings.Controls.OBC.CDL.Integers.Add reqResChiWat
    "Sum of CHW reset requests of all loads served"
    annotation(Placement(transformation(extent={{190,104},{170,124}})));
  Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Pumps.ChilledWater.Subsequences.LocalDp_setpoint resDpChiWatLoc(
    final nSen=cfg.nSenDpChiWatRem,
    final nPum=if cfg.typDisChiWat ==
      Buildings.Templates.Plants.Chillers.Types.Distribution.Variable1Only
      then cfg.nPumChiWatPri else cfg.nPumChiWatSec,
    final minLocDp=dat.dpChiWatLocSet_min,
    final maxLocDp=dat.dpChiWatLocSet_max,
    k=0.1,
    Ti=60)
    if not have_senDpChiWatRemWir
    "Local CHW differential pressure reset"
    annotation(Placement(transformation(extent={{-60,16},{-40,36}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderLogical y1PumChiWatRes[if cfg.typDisChiWat ==
    Buildings.Templates.Plants.Chillers.Types.Distribution.Variable1Only
    then cfg.nPumChiWatPri else cfg.nPumChiWatSec](
    each final have_inp=cfg.typDisChiWat ==
      Buildings.Templates.Plants.Chillers.Types.Distribution.Variable1Only,
    each final have_inpPh=true)
    "Select appropriate CHW pump status for CHW differential pressure reset"
    annotation(Placement(transformation(extent={{-188,30},{-168,50}})));
protected
  Buildings.Controls.OBC.CDL.Logical.Sources.Constant u1TowInlIsoValPh[nTowCel](
    each final k=true)
    if cfg.typChi <> Buildings.Templates.Components.Types.Chiller.AirCooled
      and cfg.typValCooInlIso == Buildings.Templates.Components.Types.Valve.None
      and (have_towInlIsoVal or have_towOutIsoVal)
      and have_towIsoValEndSwi
    "Placeholder inlet valve end-switch status when only outlet tower isolation valves are present"
    annotation(Placement(transformation(extent={{-188,-150},{-168,-130}})));
equation
  /* Control point connection - start */
  connect(busChi.y1ReqFloChiWat, ctl.uChiWatReq);
  connect(busChi.y1ReqFloConWat, ctl.uConWatReq);
  connect(bus.pumChiWatPri.y1_actual, ctl.uChiWatPum);
  connect(bus.dpChiWatLoc, ctl.dpChiWat_local);
  connect(bus.dpChiWatRem, ctl.dpChiWat_remote);
  connect(bus.VChiWatPri_flow, ctl.VChiWat_flow);
  connect(bus.TConWatRet, ctl.TConWatTowRet);
  connect(busChi.TChiWatSup, ctl.TChiWatSupChi);
  connect(busChi.TConWatRet, ctl.TConWatRet);
  connect(busChi.y1_actual, ctl.uChi);
  connect(bus.TChiWatEcoAft, ctl.TChiWatRetDow);
  connect(bus.TChiWatEcoBef, ctl.TChiWatRetUp);
  connect(bus.TChiWatPlaRet, ctl.TChiWatEntChi);
  connect(bus.TConWatSup, ctl.TConWatSup);
  connect(bus.TChiWatPriSup, ctl.TChiWatSup);
  connect(bus.dpChiWatEco, ctl.dpChiWat);
  connect(busPumChiWatEco.y1_actual, ctl.uEcoPum);
  connect(busPumConWat.y1_actual, ctl.uConWatPum);
  connect(bus.TChiWatEcoEnt, ctl.TEntHex);
  connect(busCoo.y1_actual, ctl.uTowSta);
  connect(busChi.yCtlHea, ctl.uHeaPreCon);
  connect(bus.VChiWatPri_flow, ctl.VChiWat_flow);
  connect(bus.TOut, ctl.TOut);
  connect(bus.phiOut, ctl.phi);
  connect(bus.u1SchEna, ctl.uPlaSchEna);
  connect(bus.dpChiWatRem, resDpChiWatLoc.dpChiWat_remote);
  connect(busValChiWatChiIso.y0_actual, ctl.u1ChiWatIsoValClo);
  connect(busValChiWatChiIso.y1_actual, ctl.u1ChiWatIsoValOpe);
  connect(busValChiWatChiIso.y_actual, ctl.uChiWatIsoVal);
  connect(busValCooInlIso.y0_actual, ctl.u1TowInlIsoValClo);
  connect(busValCooInlIso.y1_actual, ctl.u1TowInlIsoValOpe);
  connect(u1TowInlIsoValPh.y, ctl.u1TowInlIsoValClo);
  connect(u1TowInlIsoValPh.y, ctl.u1TowInlIsoValOpe);
  connect(busValCooOutIso.y0_actual, ctl.u1TowOutIsoValClo);
  connect(busValCooOutIso.y1_actual, ctl.u1TowOutIsoValOpe);
  // Controller outputs
  connect(ctl.TChiWatSupSet, busChi.TChiWatSet);
  connect(ctl.y1WseChiWatBypVal, busValChiWatChiBypPar.y1);
  connect(ctl.yChi, busChi.y1);
  connect(ctl.y1ChiWatIsoVal, busValChiWatChiIso.y1);
  connect(ctl.yChiWatIsoVal, busValChiWatChiIso.y);
  connect(ctl.yChiWatPum, busPumChiWatPri.y1);
  connect(ctl.y1ConWatIsoVal, busValConWatChiIso.y1);
  connect(ctl.yConWatIsoVal, busValConWatChiIso.y);
  connect(ctl.yConWatPum, busPumConWat.y1);
  connect(ctl.yEcoConWatIsoVal, busValConWatEcoIso.y1);
  connect(ctl.yMinValPosSet, busValChiWatMinByp.y);
  connect(ctl.yTowCel, busCoo.y1);
  connect(ctl.yWsePumOn, busPumChiWatEco.y1);
  connect(ctl.yWsePumSpe, busPumChiWatEco.y);
  connect(ctl.yWseRetVal, busValChiWatEcoByp.y);
  connect(ctl.yChiPumSpe, busPumChiWatPri.y);
  connect(ctl.yConWatPumSpe, busPumConWat.y);
  connect(ctl.yTowCelIsoVal, busValCooInlIso.y1);
  connect(ctl.yTowCelIsoVal, busValCooOutIso.y1);
  connect(ctl.yTowFanSpe, busCoo.y);
  /* Control point connection - stop */
  connect(reqPlaChiWat.y, ctl.chiPlaReq)
    annotation(Line(points={{168,154},{-18,154},{-18,-16},{-2,-16}},
      color={255,127,0}));
  connect(reqResChiWat.y, ctl.TChiWatSupResReq)
    annotation(Line(points={{168,114},{-16,114},{-16,-14},{-2,-14}},
      color={255,127,0}));
  connect(busAirHan.reqPlaChiWat, reqPlaChiWatAirHan.u)
    annotation(Line(points={{260,140},{240,140},{240,160},{232,160}},
      color={255,204,51},
      thickness=0.5));
  connect(busAirHan.reqResChiWat, reqResChiWatAirHan.u)
    annotation(Line(points={{260,140},{240,140},{240,120},{232,120}},
      color={255,204,51},
      thickness=0.5));
  connect(busEquZon.reqResChiWat, reqResChiWatEquZon.u)
    annotation(Line(points={{260,-140},{240,-140},{240,-160},{232,-160}},
      color={255,204,51},
      thickness=0.5));
  connect(busEquZon.reqPlaChiWat, reqPlaChiWatEquZon.u)
    annotation(Line(points={{260,-140},{240,-140},{240,-120},{232,-120}},
      color={255,204,51},
      thickness=0.5));
  connect(reqPlaChiWatAirHan.y, reqPlaChiWat.u1)
    annotation(Line(points={{208,160},{192,160}},
      color={255,127,0}));
  connect(reqResChiWatAirHan.y, reqResChiWat.u1)
    annotation(Line(points={{208,120},{192,120}},
      color={255,127,0}));
  connect(reqPlaChiWatEquZon.y, reqPlaChiWat.u2)
    annotation(Line(points={{208,-120},{200,-120},{200,148},{192,148}},
      color={255,127,0}));
  connect(reqResChiWatEquZon.y, reqResChiWat.u2)
    annotation(Line(points={{208,-160},{198,-160},{198,108},{192,108}},
      color={255,127,0}));
  connect(resDpChiWatLoc.dpChiWatSet_local, ctl.dpChiWatSet_local)
    annotation(Line(points={{-38,26},{-2,26},{-2,27}},
      color={0,0,127}));
  connect(RFE_watLev.y, ctl.watLev)
    annotation(Line(points={{-88,-180},{-18,-180},{-18,-37},{-2,-37}},
      color={0,0,127}));
  connect(ctl.dpChiWatSet, resDpChiWatLoc.dpChiWatSet_remote)
    annotation(Line(
      points={{22,22.8},{40,22.8},{40,60},{-80,60},{-80,21},{-62,21}},
      color={0,0,127}));
  connect(busPumChiWatPri.y1_actual, y1PumChiWatRes.u)
    annotation(Line(points={{-240,40},{-190,40}},
      color={255,204,51},
      thickness=0.5));
  connect(busPumChiWatSec.y1_actual, y1PumChiWatRes.uPh)
    annotation(Line(
      points={{-240,0},{-230,0},{-230,2},{-220,2},{-220,34},{-190,34}},
      color={255,204,51},
      thickness=0.5));
  connect(y1PumChiWatRes.y, resDpChiWatLoc.uChiWatPum)
    annotation(Line(points={{-166,40},{-70,40},{-70,32},{-62,32}},
      color={255,0,255}));
annotation(Documentation(
  info="<html>
<h4>Description</h4>
<p>
  This is an implementation of the control sequence specified in ASHRAE (2021)
  for chilled water plants. It is based on
  <a href=\"modelica://Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Controller\">
    Buildings.Controls.OBC.ASHRAE.G36.Plants.Chillers.Controller</a>.
</p>
<h4>Control points</h4>
<p>
  The control sequence requires the following external input points in
  addition to those already included in the chiller plant template.
</p>
<ul>
  <li>
    Plant enable schedule <code>u1SchEna</code>: DI signal with a
    dimensionality of zero
  </li>
  <li>
    Outdoor air temperature <code>TOut</code>: AI signal with a dimensionality
    of zero
  </li>
  <li>
    CHW differential pressure from remote sensor(s) <code>dpChiWatRem</code>:
    AI signal with a dimensionality of one, the number of remote sensors is
    specified by the parameter <code>nSenDpChiWatRem</code>.
  </li>
  <li>
    Inside the sub-bus <code>busAirHan[:]</code> or <code>busEquZon[:]</code>,
    with a dimensionality of one
    <ul>
      <li>
        CHW plant requests yielded by the air handler or zone equipment
        controller <code>bus(AirHan|EquZon)[:].reqPlaChiWat</code>: AI signal
        (Integer), with a dimensionality of one
      </li>
      <li>
        CHW reset requests yielded by the air handler or zone equipment
        controller <code>bus(AirHan|EquZon)[:].reqResChiWat</code>: AI signal
        (Integer), with a dimensionality of one
      </li>
    </ul>
  </li>
</ul>
<h4>References</h4>
<ul>
  <li>
    ASHRAE, 2021. Guideline 36-2021, High-Performance Sequences of Operation
    for HVAC Systems. Atlanta, GA.
  </li>
</ul>
</html>",
  revisions="<html>
<ul>
  <li>
    December 9, 2026, by Michael Wetter:<br/>
    Connected <code>ctl.y1ChiWatIsoVal</code> to <code>busValChiWatChiIso.y1</code>, propagated <code>have_towIsoValEndSwi</code> and <code>dat.yPumChiWatEco_nominal</code> to <code>ctl</code>, enabled <code>ctl.yTowCelIsoVal</code> when only outlet tower isolation valves are selected, and set meter units on <code>watLevMin</code>, <code>watLevMax</code>, and <code>RFE_watLev.y</code>.<br/>
    This is for
    <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
  </li>
  <li>
    September 1, 2026, by Antoine Gautier:<br />
    First implementation.
  </li>
</ul>
</html>"));
end G36;
