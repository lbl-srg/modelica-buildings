within Buildings.Templates.Plants.HeatPumps.Components.Controls;
model AirToWater
  "Controller for AWHP plant"
  extends Buildings.Templates.Plants.HeatPumps.Components.Interfaces.PartialController(
    final typ=Buildings.Templates.Plants.HeatPumps.Types.Controller.AirToWater,
    final have_senVHeaWatPri=ctl.have_senVHeaWatPri,
    final have_senVHeaWatLoo=ctl.have_senVHeaWatLoo,
    final have_senVHeaWatSec=ctl.have_senVHeaWatSec,
    final have_senVChiWatPri=ctl.have_senVChiWatPri,
    final have_senVChiWatLoo=ctl.have_senVChiWatLoo,
    final have_senVChiWatSec=ctl.have_senVChiWatSec,
    final have_senTHeaWatPriRet=ctl.have_senTHeaWatPriRet,
    final have_senTChiWatPriRet=ctl.have_senTChiWatPriRet,
    final have_senTHeaWatLooRet=ctl.have_senTHeaWatLooRet,
    final have_senTChiWatLooRet=ctl.have_senTChiWatLooRet,
    final have_senTHeaWatSecSup=ctl.have_senTHeaWatSecSup,
    final have_senTChiWatSecSup=ctl.have_senTChiWatSecSup,
    final have_senTHeaWatSecRet=ctl.have_senTHeaWatSecRet,
    final have_senTChiWatSecRet=ctl.have_senTChiWatSecRet);
  Buildings.Templates.Plants.Controls.HeatPumps.AirToWater ctl(
    final typ=cfg.typ,
    final is_priOnl=cfg.typDis ==
      Buildings.Templates.Plants.HeatPumps.Types.Distribution.Variable1Only,
    final TChiWatSupSet_max=dat.TChiWatSupSet_max,
    final TChiWatSup_nominal=dat.TChiWatSup_nominal,
    final THeaWatSupSet_min=dat.THeaWatSupSet_min,
    final THeaWatSup_nominal=dat.THeaWatSup_nominal,
    final TOutChiWatLck=dat.TOutChiWatLck,
    final TOutHeaWatLck=dat.TOutHeaWatLck,
    final VChiWatHp_flow_min=fill(dat.VChiWatHp_flow_min, cfg.nHp),
    final VChiWatHp_flow_nominal=fill(dat.VChiWatHp_flow_nominal, cfg.nHp),
    final VChiWatPhp_flow_min=fill(dat.VChiWatPhp_flow_min, cfg.nPhp),
    final VChiWatPhp_flow_nominal=fill(dat.VChiWatPhp_flow_nominal, cfg.nPhp),
    final VChiWatPri_flow_nominal=dat.VChiWatPri_flow_nominal,
    final VChiWatSec_flow_nominal=dat.VChiWatSec_flow_nominal,
    final VHeaWatHp_flow_min=fill(dat.VHeaWatHp_flow_min, cfg.nHp),
    final VHeaWatHp_flow_nominal=fill(dat.VHeaWatHp_flow_nominal, cfg.nHp),
    final VHeaWatPhp_flow_min=fill(dat.VHeaWatPhp_flow_min, cfg.nPhp),
    final VHeaWatPhp_flow_nominal=fill(dat.VHeaWatPhp_flow_nominal, cfg.nPhp),
    final VHeaWatPri_flow_nominal=dat.VHeaWatPri_flow_nominal,
    final VHeaWatSec_flow_nominal=dat.VHeaWatSec_flow_nominal,
    final capCooHp_nominal=fill(dat.capCooHp_nominal, cfg.nHp),
    final capCooPhp_nominal=fill(dat.capCooPhp_nominal, cfg.nPhp),
    final capCooShcPhp_nominal=fill(dat.capCooShcPhp_nominal, cfg.nPhp),
    final capHeaHp_nominal=fill(dat.capHeaHp_nominal, cfg.nHp),
    final capHeaPhp_nominal=fill(dat.capHeaPhp_nominal, cfg.nPhp),
    final capHeaShcPhp_nominal=fill(dat.capHeaShcPhp_nominal, cfg.nPhp),
    final cp_default=if cfg.have_heaWat
      then cfg.cpHeaWat_default else cfg.cpChiWat_default,
    final dpChiWatRemSet_max=dat.dpChiWatRemSet_max,
    final dpChiWatRemSet_min=dat.dpChiWatRemSet_min,
    final dpHeaWatRemSet_max=dat.dpHeaWatRemSet_max,
    final dpHeaWatRemSet_min=dat.dpHeaWatRemSet_min,
    final capCooHrc_min=dat.capCooHrc_min,
    final capHeaHrc_min=dat.capHeaHrc_min,
    final COPHeaHrc_nominal=dat.COPHeaHrc_nominal,
    final TChiWatSupHrc_min=dat.TChiWatSupHrc_min,
    final THeaWatSupHrc_max=dat.THeaWatSupHrc_max,
    final have_inpSch=have_inpSch,
    final have_pumChiWatPriDedHp_select=cfg.have_pumChiWatPriDedHp,
    final have_pumPriHdr=cfg.typArrPumPri ==
      Buildings.Templates.Components.Types.PumpArrangement.Headered,
    final have_pumHeaWatPriVar_select=cfg.typPumHeaWatPri ==
      Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.Variable,
    final have_pumChiWatPriVar_select=cfg.typPumChiWatPri ==
      Buildings.Templates.Plants.HeatPumps.Types.PumpsPrimary.Variable,
    final have_senDpChiWatRemWir=cfg.have_senDpChiWatRemWir,
    final have_senDpHeaWatRemWir=cfg.have_senDpHeaWatRemWir,
    final have_senTPriRet_select=have_senTPriRet_select,
    final have_senTLooRet_select=have_senTLooRet_select,
    final have_valHpInlIso=cfg.have_valHpInlIso,
    final have_valHpOutIso=cfg.have_valHpOutIso,
    final have_valPhpInlIso=cfg.have_valPhpInlIso,
    final have_valPhpOutIso=cfg.have_valPhpOutIso,
    final nHp_select=cfg.nHp,
    final nPhp_select=cfg.nPhp,
    final nPumChiWatPri_select=cfg.nPumChiWatPri,
    final nPumChiWatSec_select=cfg.nPumChiWatSec,
    final nPumHeaWatPri_select=cfg.nPumHeaWatPri,
    final nPumHeaWatSec_select=cfg.nPumHeaWatSec,
    final nSenDpChiWatRem=nSenDpChiWatRem,
    final nSenDpHeaWatRem=nSenDpHeaWatRem,
    final plrSta=dat.plrSta,
    final rho_default=if cfg.have_heaWat
      then cfg.rhoHeaWat_default else cfg.rhoChiWat_default,
    final schCoo=dat.schCoo,
    final schHea=dat.schHea,
    final staHp=dat.staHp,
    final idxAltHp_select=dat.idxAltHp,
    final yPumChiWatPri_min=dat.yPumChiWatPri_min,
    yPumChiWatPriDedHpSet=dat.yPumChiWatPriDedHpSet,
    yPumChiWatPriDedPhpSet=dat.yPumChiWatPriDedPhpSet,
    yPumChiWatPriHdrSet=dat.yPumChiWatPriHdrSet,
    final yPumChiWatSec_min=dat.yPumChiWatSec_min,
    final yPumHeaWatPri_min=dat.yPumHeaWatPri_min,
    yPumHeaWatPriDedHpSet=dat.yPumHeaWatPriDedHpSet,
    yPumHeaWatPriDedPhpSet=dat.yPumHeaWatPriDedPhpSet,
    yPumHeaWatPriHdrSet=dat.yPumHeaWatPriHdrSet,
    final yPumHeaWatSec_min=dat.yPumHeaWatSec_min)
    "Plant controller"
    annotation(Placement(transformation(extent={{-20,-52},{20,40}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqPlaHeaWatAirHan(
    final nin=nAirHan)
    if cfg.have_heaWat
    "Sum of HW plant requests from AHU"
    annotation(Placement(transformation(extent={{210,190},{190,210}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqPlaHeaWatEquZon(
    final nin=nEquZon)
    if cfg.have_heaWat
    "Sum of HW plant requests from zone equipment"
    annotation(Placement(transformation(extent={{210,-90},{190,-70}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqResHeaWatAirHan(
    final nin=nAirHan)
    if cfg.have_heaWat
    "Sum of HW reset requests from AHU"
    annotation(Placement(transformation(extent={{210,110},{190,130}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqResHeaWatEquZon(
    final nin=nEquZon)
    if cfg.have_heaWat
    "Sum of HW reset requests from zone equipment"
    annotation(Placement(transformation(extent={{210,-170},{190,-150}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqResChiWatAirHan(
    final nin=nAirHan)
    if cfg.have_chiWat
    "Sum of CHW reset requests from AHU"
    annotation(Placement(transformation(extent={{210,70},{190,90}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqPlaChiWatEquZon(
    final nin=nEquZon)
    if cfg.have_chiWat
    "Sum of CHW plant requests from zone equipment"
    annotation(Placement(transformation(extent={{210,-130},{190,-110}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqResChiWatEquZon(
    final nin=nEquZon)
    if cfg.have_chiWat
    "Sum of CHW reset requests from zone equipment"
    annotation(Placement(transformation(extent={{210,-210},{190,-190}})));
  Buildings.Controls.OBC.CDL.Integers.MultiSum reqPlaChiWatAirHan(
    final nin=nAirHan)
    if cfg.have_chiWat
    "Sum of CHW plant requests from AHU"
    annotation(Placement(transformation(extent={{210,150},{190,170}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderInteger phReqPlaHeaWatAirHan(
    final have_inp=cfg.have_heaWat,
    final u_internal=0)
    "Placeholder value if signal is not available"
    annotation(Placement(transformation(extent={{170,190},{150,210}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderInteger phReqPlaChiWatAirHan(
    final have_inp=cfg.have_chiWat,
    final u_internal=0)
    "Placeholder value if signal is not available"
    annotation(Placement(transformation(extent={{170,150},{150,170}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderInteger phReqResHeaWatAirHan(
    final have_inp=cfg.have_heaWat,
    final u_internal=0)
    "Placeholder value if signal is not available"
    annotation(Placement(transformation(extent={{170,110},{150,130}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderInteger phReqResChiWatAirHan(
    final have_inp=cfg.have_chiWat,
    final u_internal=0)
    "Placeholder value if signal is not available"
    annotation(Placement(transformation(extent={{170,70},{150,90}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderInteger phReqPlaHeaWatEquZon(
    final have_inp=cfg.have_heaWat,
    final u_internal=0)
    "Placeholder value if signal is not available"
    annotation(Placement(transformation(extent={{170,-90},{150,-70}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderInteger phReqPlaChiWatEquZon(
    final have_inp=cfg.have_chiWat,
    final u_internal=0)
    "Placeholder value if signal is not available"
    annotation(Placement(transformation(extent={{170,-130},{150,-110}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderInteger phReqResHeaWatEquZon(
    final have_inp=cfg.have_heaWat,
    final u_internal=0)
    "Placeholder value if signal is not available"
    annotation(Placement(transformation(extent={{170,-170},{150,-150}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderInteger phReqResChiWatEquZon(
    final have_inp=cfg.have_chiWat,
    final u_internal=0)
    "Placeholder value if signal is not available"
    annotation(Placement(transformation(extent={{170,-210},{150,-190}})));
  Buildings.Controls.OBC.CDL.Integers.Add reqPlaHeaWat
    "Sum of HW plant requests of all loads served"
    annotation(Placement(transformation(extent={{110,184},{90,204}})));
  Buildings.Controls.OBC.CDL.Integers.Add reqPlaChiWat
    "Sum of CHW plant requests of all loads served"
    annotation(Placement(transformation(extent={{110,144},{90,164}})));
  Buildings.Controls.OBC.CDL.Integers.Add reqResHeaWat
    "Sum of HW reset requests of all loads served"
    annotation(Placement(transformation(extent={{110,104},{90,124}})));
  Buildings.Controls.OBC.CDL.Integers.Add reqResChiWat
    "Sum of CHW reset requests of all loads served"
    annotation(Placement(transformation(extent={{110,64},{90,84}})));
  Buildings.Templates.Plants.Controls.Pumps.Generic.ResetLocalDifferentialPressure resDpHeaWatLoc[nSenDpHeaWatRem](
    dpLocSet_min=fill(dat.dpHeaWatLocSet_min, nSenDpHeaWatRem),
    dpLocSet_max=fill(dat.dpHeaWatLocSet_max, nSenDpHeaWatRem))
    if cfg.have_heaWat and not have_senDpHeaWatRemWir
    "Local HW DP reset"
    annotation(Placement(transformation(extent={{-90,-30},{-70,-10}})));
  Buildings.Templates.Plants.Controls.Pumps.Generic.ResetLocalDifferentialPressure resDpChiWatLoc[nSenDpChiWatRem](
    dpLocSet_min=fill(dat.dpChiWatLocSet_min, nSenDpChiWatRem),
    dpLocSet_max=fill(dat.dpChiWatLocSet_max, nSenDpChiWatRem))
    if cfg.have_chiWat and not have_senDpChiWatRemWir
    "Local CHW DP reset"
    annotation(Placement(transformation(extent={{-88,-70},{-68,-50}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderReal
    THeaWatLooOrSecRet(final have_inp=have_senTHeaWatLooRet, have_inpPh=true)
    if have_senTHeaWatLooRet or have_senTHeaWatSecRet
    "Select sensor based on plant configuration"
    annotation (Placement(transformation(extent={{-210,10},{-190,30}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderReal
    TChiWatLooOrSecRet(final have_inp=have_senTChiWatLooRet, have_inpPh=true)
    if have_senTChiWatLooRet or have_senTChiWatSecRet
    "Select sensor based on plant configuration"
    annotation (Placement(transformation(extent={{-170,10},{-150,30}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderReal VHeaWatLooOrSec(
      final have_inp=have_senVHeaWatLoo, have_inpPh=true)
    if have_senVHeaWatLoo or have_senVHeaWatSec
    "Select sensor based on plant configuration"
    annotation (Placement(transformation(extent={{-130,10},{-110,30}})));
  Buildings.Templates.Plants.Controls.Utilities.PlaceholderReal VChiWatLooOrSec(
      final have_inp=have_senVChiWatLoo, have_inpPh=true)
    if have_senVChiWatLoo or have_senVChiWatSec
    "Select sensor based on plant configuration"
    annotation (Placement(transformation(extent={{-90,10},{-70,30}})));
equation
  /* Control point connection - start */
  // Inputs from plant control bus
  connect(bus.TChiWatPriRet, ctl.TChiWatPriRet);
  connect(bus.TChiWatPriSup, ctl.TChiWatPriSup);
  connect(bus.TChiWatSecSup, ctl.TChiWatSecSup);
  connect(bus.THeaWatPriRet, ctl.THeaWatPriRet);
  connect(bus.THeaWatPriSup, ctl.THeaWatPriSup);
  connect(bus.THeaWatSecSup, ctl.THeaWatSecSup);
  connect(bus.TOut, ctl.TOut);
  connect(bus.VChiWatPri_flow, ctl.VChiWatPri_flow);
  connect(bus.VHeaWatPri_flow, ctl.VHeaWatPri_flow);
  connect(bus.dpChiWatLoc, ctl.dpChiWatLoc);
  connect(bus.dpChiWatLocSet, ctl.dpChiWatLocSet);
  connect(bus.dpChiWatRem, ctl.dpChiWatRem);
  connect(bus.dpChiWatRem, resDpChiWatLoc.dpRem);
  connect(bus.dpHeaWatLoc, ctl.dpHeaWatLoc);
  connect(bus.dpHeaWatLocSet, ctl.dpHeaWatLocSet);
  connect(bus.dpHeaWatRem, ctl.dpHeaWatRem);
  connect(bus.dpHeaWatRem, resDpHeaWatLoc.dpRem);
  connect(busHp.y1_actual, ctl.u1Hp_actual);
  connect(busPhp.y1_actual, ctl.u1Php_actual);
  connect(rouPumChiWatPri.y1Hdr_actual, ctl.u1PumChiWatPriHdr_actual);
  connect(rouPumChiWatPri.y1DedHp_actual, ctl.u1PumChiWatPriDedHp_actual);
  connect(rouPumChiWatPri.y1DedPhp_actual, ctl.u1PumChiWatPriDedPhp_actual);
  connect(busPumChiWatSec.y1_actual, ctl.u1PumChiWatSec_actual);
  connect(rouPumHeaWatPri.y1Hdr_actual, ctl.u1PumHeaWatPriHdr_actual);
  connect(rouPumHeaWatPri.y1DedHp_actual, ctl.u1PumHeaWatPriDedHp_actual);
  connect(rouPumHeaWatPri.y1DedPhp_actual, ctl.u1PumHeaWatPriDedPhp_actual);
  connect(busPumHeaWatSec.y1_actual, ctl.u1PumHeaWatSec_actual);
  connect(bus.u1SchCoo, ctl.u1SchCoo);
  connect(bus.u1SchHea, ctl.u1SchHea);
  connect(busHrc.y1_actual, ctl.u1Hrc_actual);
  connect(bus.TChiWatRetUpsHrc, ctl.TChiWatRetUpsHrc);
  connect(bus.THeaWatRetUpsHrc, ctl.THeaWatRetUpsHrc);
  // Outputs to plant control bus
  connect(ctl.THeaWatSupHpSet, busHp.THeaWatSet);
  connect(ctl.TChiWatSupHpSet, busHp.TChiWatSet);
  connect(ctl.THeaWatSupPhpSet, busPhp.THeaWatSet);
  connect(ctl.TChiWatSupPhpSet, busPhp.TChiWatSet);
  connect(ctl.TChiWatSupSet, bus.TChiWatSupSet);
  connect(ctl.THeaWatSupSet, bus.THeaWatSupSet);
  connect(ctl.dpChiWatRemSet, bus.dpChiWatRemSet);
  connect(ctl.dpHeaWatRemSet, bus.dpHeaWatRemSet);
  connect(ctl.y1HeaHp, busHp.y1Hea);
  connect(ctl.y1Hp, busHp.y1);
  connect(ctl.y1HeaPhp, busPhp.y1Hea);
  connect(ctl.y1CooPhp, busPhp.y1Coo);
  connect(ctl.y1PumChiWatPriDedHp, rouPumChiWatPri.y1DedHp);
  connect(ctl.y1PumChiWatPriDedPhp, rouPumChiWatPri.y1DedPhp);
  connect(ctl.y1PumChiWatPriHdr, rouPumChiWatPri.y1Hdr);
  connect(ctl.y1PumChiWatSec, busPumChiWatSec.y1);
  connect(ctl.y1PumHeaWatPriDedHp, rouPumHeaWatPri.y1DedHp);
  connect(ctl.y1PumHeaWatPriDedPhp, rouPumHeaWatPri.y1DedPhp);
  connect(ctl.y1PumHeaWatPriHdr, rouPumHeaWatPri.y1Hdr);
  connect(ctl.y1PumHeaWatSec, busPumHeaWatSec.y1);
  connect(ctl.y1ValChiWatHpInlIso, busValChiWatHpInlIso.y1);
  connect(ctl.y1ValChiWatHpOutIso, busValChiWatHpOutIso.y1);
  connect(ctl.y1ValHeaWatHpInlIso, busValHeaWatHpInlIso.y1);
  connect(ctl.y1ValHeaWatHpOutIso, busValHeaWatHpOutIso.y1);
  connect(ctl.y1ValChiWatPhpInlIso, busValChiWatPhpInlIso.y1);
  connect(ctl.y1ValChiWatPhpOutIso, busValChiWatPhpOutIso.y1);
  connect(ctl.y1ValHeaWatPhpInlIso, busValHeaWatPhpInlIso.y1);
  connect(ctl.y1ValHeaWatPhpOutIso, busValHeaWatPhpOutIso.y1);
  connect(ctl.yValHeaWatMinByp, busValHeaWatMinByp.y);
  connect(ctl.yValChiWatMinByp, busValChiWatMinByp.y);
  connect(ctl.yPumChiWatPriDedHp, rouPumChiWatPri.yDedHp);
  connect(ctl.yPumChiWatPriDedPhp, rouPumChiWatPri.yDedPhp);
  connect(ctl.yPumChiWatPriHdr, rouPumChiWatPri.yHdr);
  connect(ctl.yPumChiWatSec, busPumChiWatSec.y);
  connect(ctl.yPumHeaWatPriDedHp, rouPumHeaWatPri.yDedHp);
  connect(ctl.yPumHeaWatPriDedPhp, rouPumHeaWatPri.yDedPhp);
  connect(ctl.yPumHeaWatPriHdr, rouPumHeaWatPri.yHdr);
  connect(ctl.yPumHeaWatSec, busPumHeaWatSec.y);
  connect(ctl.y1Hrc, busHrc.y1);
  connect(ctl.y1CooHrc, busHrc.y1Coo);
  connect(ctl.THeaWatSupHrcSet, busHrc.THeaWatSet);
  connect(ctl.TChiWatSupHrcSet, busHrc.TChiWatSet);
  connect(ctl.y1PumChiWatHrc, busPumChiWatHrc.y1);
  connect(ctl.y1PumHeaWatHrc, busPumHeaWatHrc.y1);
  /* Control point connection - stop */
  connect(busAirHan.reqResChiWat, reqResChiWatAirHan.u)
    annotation(Line(points={{260,140},{240,140},{240,80},{212,80}},
      color={255,204,51},
      thickness=0.5));
  connect(busEquZon.reqPlaHeaWat, reqPlaHeaWatEquZon.u)
    annotation(Line(points={{260,-140},{240,-140},{240,-80},{212,-80}},
      color={255,204,51},
      thickness=0.5));
  connect(busEquZon.reqResHeaWat, reqResHeaWatEquZon.u)
    annotation(Line(points={{260,-140},{240,-140},{240,-160},{212,-160}},
      color={255,204,51},
      thickness=0.5));
  connect(busEquZon.reqPlaChiWat, reqPlaChiWatEquZon.u)
    annotation(Line(points={{260,-140},{240,-140},{240,-120},{212,-120}},
      color={255,204,51},
      thickness=0.5));
  connect(busEquZon.reqResChiWat, reqResChiWatEquZon.u)
    annotation(Line(points={{260,-140},{240,-140},{240,-200},{212,-200}},
      color={255,204,51},
      thickness=0.5));
  connect(busAirHan.reqPlaChiWat, reqPlaChiWatAirHan.u)
    annotation(Line(points={{260,140},{240,140},{240,160},{212,160}},
      color={255,204,51},
      thickness=0.5));
  connect(busAirHan.reqPlaHeaWat, reqPlaHeaWatAirHan.u)
    annotation(Line(points={{260,140},{240,140},{240,200},{212,200}},
      color={255,204,51},
      thickness=0.5));
  connect(busAirHan.reqResHeaWat, reqResHeaWatAirHan.u)
    annotation(Line(points={{260,140},{240,140},{240,120},{212,120}},
      color={255,204,51},
      thickness=0.5));
  connect(reqPlaHeaWatAirHan.y, phReqPlaHeaWatAirHan.u)
    annotation(Line(points={{188,200},{172,200}},
      color={255,127,0}));
  connect(reqPlaChiWatAirHan.y, phReqPlaChiWatAirHan.u)
    annotation(Line(points={{188,160},{172,160}},
      color={255,127,0}));
  connect(reqResHeaWatAirHan.y, phReqResHeaWatAirHan.u)
    annotation(Line(points={{188,120},{172,120}},
      color={255,127,0}));
  connect(reqResChiWatAirHan.y, phReqResChiWatAirHan.u)
    annotation(Line(points={{188,80},{172,80}},
      color={255,127,0}));
  connect(reqPlaHeaWatEquZon.y, phReqPlaHeaWatEquZon.u)
    annotation(Line(points={{188,-80},{180,-80},{180,-80},{172,-80}},
      color={255,127,0}));
  connect(reqPlaChiWatEquZon.y, phReqPlaChiWatEquZon.u)
    annotation(Line(points={{188,-120},{172,-120}},
      color={255,127,0}));
  connect(reqResChiWatEquZon.y, phReqResChiWatEquZon.u)
    annotation(Line(points={{188,-200},{172,-200}},
      color={255,127,0}));
  connect(reqResHeaWatEquZon.y, phReqResHeaWatEquZon.u)
    annotation(Line(points={{188,-160},{178,-160},{178,-160},{172,-160}},
      color={255,127,0}));
  connect(phReqPlaHeaWatAirHan.y, reqPlaHeaWat.u1)
    annotation(Line(points={{148,200},{112,200}},
      color={255,127,0}));
  connect(phReqPlaHeaWatEquZon.y, reqPlaHeaWat.u2)
    annotation(Line(points={{148,-80},{140,-80},{140,188},{112,188}},
      color={255,127,0}));
  connect(phReqPlaChiWatAirHan.y, reqPlaChiWat.u1)
    annotation(Line(points={{148,160},{112,160}},
      color={255,127,0}));
  connect(phReqPlaChiWatEquZon.y, reqPlaChiWat.u2)
    annotation(Line(points={{148,-120},{138,-120},{138,148},{112,148}},
      color={255,127,0}));
  connect(phReqResHeaWatAirHan.y, reqResHeaWat.u1)
    annotation(Line(points={{148,120},{112,120}},
      color={255,127,0}));
  connect(phReqResChiWatAirHan.y, reqResChiWat.u1)
    annotation(Line(points={{148,80},{112,80}},
      color={255,127,0}));
  connect(phReqResHeaWatEquZon.y, reqResHeaWat.u2)
    annotation(Line(points={{148,-160},{136,-160},{136,108},{112,108}},
      color={255,127,0}));
  connect(phReqResChiWatEquZon.y, reqResChiWat.u2)
    annotation(Line(points={{148,-200},{134,-200},{134,68},{112,68}},
      color={255,127,0}));
  connect(reqPlaHeaWat.y, ctl.nReqPlaHeaWat)
    annotation(Line(points={{88,194},{-40,194},{-40,2},{-22,2}},
      color={255,127,0}));
  connect(reqPlaChiWat.y, ctl.nReqPlaChiWat)
    annotation(Line(points={{88,154},{-38,154},{-38,0},{-22,0}},
      color={255,127,0}));
  connect(reqResHeaWat.y, ctl.nReqResHeaWat)
    annotation(Line(points={{88,114},{-36,114},{-36,-2},{-22,-2}},
      color={255,127,0}));
  connect(reqResChiWat.y, ctl.nReqResChiWat)
    annotation(Line(points={{88,74},{-34,74},{-34,-4},{-22,-4}},
      color={255,127,0}));
  connect(resDpHeaWatLoc.dpLocSet, ctl.dpHeaWatLocSet)
    annotation(Line(points={{-68.2,-20},{-60,-20},{-60,-38},{-22,-38}},
      color={0,0,127}));
  connect(resDpChiWatLoc.dpLocSet, ctl.dpChiWatLocSet)
    annotation(Line(points={{-66.2,-60},{-40,-60},{-40,-44},{-22,-44}},
      color={0,0,127}));
  connect(ctl.dpChiWatRemSet, resDpChiWatLoc.dpRemSet)
    annotation(Line(
      points={{22,-24},{40,-24},{40,-78},{-98,-78},{-98,-54},{-90,-54}},
      color={0,0,127}));
  connect(ctl.dpHeaWatRemSet, resDpHeaWatLoc.dpRemSet)
    annotation(Line(
      points={{22,-22},{42,-22},{42,-80},{-100,-80},{-100,-14},{-92,-14}},
      color={0,0,127}));
  connect(bus.THeaWatLooRet, THeaWatLooOrSecRet.u) annotation (Line(
      points={{-260,0},{-220,0},{-220,20},{-212,20}},
      color={255,204,51},
      thickness=0.5));
  connect(bus.THeaWatSecRet, THeaWatLooOrSecRet.uPh) annotation (Line(
      points={{-260,0},{-220,0},{-220,14},{-212,14}},
      color={255,204,51},
      thickness=0.5));
  connect(bus.TChiWatLooRet, TChiWatLooOrSecRet.u) annotation (Line(
      points={{-260,0},{-180,0},{-180,20},{-172,20}},
      color={255,204,51},
      thickness=0.5));
  connect(bus.TChiWatSecRet, TChiWatLooOrSecRet.uPh) annotation (Line(
      points={{-260,0},{-180,0},{-180,14},{-172,14}},
      color={255,204,51},
      thickness=0.5));
  connect(bus.VHeaWatLoo_flow, VHeaWatLooOrSec.u) annotation (Line(
      points={{-260,0},{-140,0},{-140,20},{-132,20}},
      color={255,204,51},
      thickness=0.5));
  connect(bus.VHeaWatSec_flow, VHeaWatLooOrSec.uPh) annotation (Line(
      points={{-260,0},{-140,0},{-140,14},{-132,14}},
      color={255,204,51},
      thickness=0.5));
  connect(bus.VChiWatLoo_flow, VChiWatLooOrSec.u) annotation (Line(
      points={{-260,0},{-100,0},{-100,20},{-92,20}},
      color={255,204,51},
      thickness=0.5));
  connect(bus.VChiWatSec_flow, VChiWatLooOrSec.uPh) annotation (Line(
      points={{-260,0},{-100,0},{-100,14},{-92,14}},
      color={255,204,51},
      thickness=0.5));
  connect(VChiWatLooOrSec.y, ctl.VChiWatLooOrSec_flow) annotation (Line(points={
          {-68,20},{-48,20},{-48,-34},{-22,-34}}, color={0,0,127}));
  connect(VHeaWatLooOrSec.y, ctl.VHeaWatLooOrSec_flow) annotation (Line(points={
          {-108,20},{-102,20},{-102,38},{-44,38},{-44,-26},{-22,-26}}, color={0,
          0,127}));
  connect(TChiWatLooOrSecRet.y, ctl.TChiWatLooOrSecRet) annotation (Line(points
        ={{-148,20},{-142,20},{-142,40},{-46,40},{-46,-32},{-22,-32},{-22,-30}},
        color={0,0,127}));
  connect(THeaWatLooOrSecRet.y, ctl.THeaWatLooOrSecRet) annotation (Line(points
        ={{-188,20},{-184,20},{-184,42},{-42,42},{-42,-22},{-22,-22}}, color={0,
          0,127}));
annotation(defaultComponentName="ctl",
  Documentation(
    info="<html>
<p>
  This class implements the sequence of operation for plants with air-to-water
  heat pumps. It is based on the controller
  <a href=\"modelica://Buildings.Templates.Plants.Controls.HeatPumps.AirToWater\">
    Buildings.Templates.Plants.Controls.HeatPumps.AirToWater</a>.
</p>
<h4>Control points</h4>
<p>
  The control sequence requires the following external input points in
  addition to those already included in the AWHP plant template.
</p>
<ul>
  <li>
    Outdoor air temperature <code>TOut</code>: AI signal with a dimensionality
    of zero
  </li>
  <li>
    HW differential pressure from remote sensor(s) <code>dpHeaWatRem</code>:
    AI signal with a dimensionality of one, the number of remote sensors is
    specified by the parameter <code>nSenDpHeaWatRem</code>.
  </li>
  <li>
    CHW differential pressure from remote sensor(s) <code>dpChiWatRem</code> –
    only for heating and cooling plants: AI signal with a dimensionality of
    one, the number of remote sensors is specified by the parameter
    <code>nSenDpChiWatRem</code>.
  </li>
  <li>
    Inside the sub-bus <code>busAirHan[:]</code> or <code>busEquZon[:]</code>,
    with a dimensionality of one
    <ul>
      <li>
        HW plant requests yielded by the air handler or zone equipment
        controller <code>bus(AirHan|EquZon)[:].reqPlaHeaWat</code>: AI signal
        (Integer), with a dimensionality of one
      </li>
      <li>
        HW reset requests yielded by the air handler or zone equipment
        controller <code>bus(AirHan|EquZon)[:].reqResHeaWat</code>: AI signal
        (Integer), with a dimensionality of one
      </li>
      <li>
        CHW plant requests yielded by the air handler or zone equipment
        controller <code>bus(AirHan|EquZon)[:].reqPlaChiWat</code> – only for
        heating and cooling plants: AI signal (Integer), with a dimensionality
        of one
      </li>
      <li>
        CHW reset requests yielded by the air handler or zone equipment
        controller <code>bus(AirHan|EquZon)[:].reqResChiWat</code> – only for
        heating and cooling plants: AI signal (Integer), with a dimensionality
        of one
      </li>
    </ul>
  </li>
</ul>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Sized <code>reqResHeaWatAirHan</code> with <code>final nin=nAirHan</code> and
connected <code>busAirHan.reqResHeaWat</code> to
<code>reqResHeaWatAirHan.u</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
July 10, 2026, by Antoine Gautier:<br/>
Refactored for plants with polyvalent heat pumps.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4512\">#4512</a>.
</li>
</ul>
</html>"));
end AirToWater;
