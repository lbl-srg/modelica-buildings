within Buildings.Templates.Plants.HeatPumps.Components.Interfaces;
model PartialHeatPumpGroup
  "Interface for heat pump group"
  replaceable package MediumHeaWat = Buildings.Media.Water
    constrainedby Modelica.Media.Interfaces.PartialMedium
    "HW medium"
    annotation(__ctrlFlow(enable=false));

  replaceable package MediumChiWat = MediumHeaWat
    constrainedby Modelica.Media.Interfaces.PartialMedium
    "CHW medium"
    annotation(Dialog(enable=have_php),
      __ctrlFlow(enable=false));

  /*
   * Derived classes representing AWHP shall use:
   * redeclare final package MediumSou = MediumAir
   */
  replaceable package MediumSou = Buildings.Media.Water
    constrainedby Modelica.Media.Interfaces.PartialMedium
    "Source-side medium"
    annotation(Dialog(
      enable=typHp ==
        Buildings.Templates.Components.Types.HeatPump.WaterToWater),
      __ctrlFlow(enable=false));

  replaceable package MediumAir = Buildings.Media.Air
    constrainedby Modelica.Media.Interfaces.PartialMedium
    "Air medium"
    annotation(Dialog(
      enable=typHp == Buildings.Templates.Components.Types.HeatPump.AirToWater),
      __ctrlFlow(enable=false));

  parameter Boolean have_hp = true
    "Set to true for plants with non-reversible or reversible heat pumps"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  parameter Boolean have_php=false
    "Set to true for plants with polyvalent heat pumps"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  parameter Integer nHp
    "Number of heat pumps (excluding polyvalent units)"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  parameter Integer nPhp=0 "Number of polyvalent heat pumps"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  parameter Buildings.Templates.Components.Types.HeatPump typHp
    "Equipment type"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  parameter Boolean is_rev
    "Set to true for reversible heat pumps, false for heating only"
    annotation(Evaluate=true,
      Dialog(group="Configuration"));
  parameter Buildings.Templates.Plants.HeatPumps.Components.Data.HeatPumpGroup dat(
    have_hp=have_hp,
    have_php=have_php,
    typHp=typHp,
    is_rev=is_rev,
    cpHeaWat_default=cpHeaWat_default,
    cpChiWatPhp_default=cpChiWat_default,
    cpSou_default=cpSou_default)
    "Design and operating parameters"
    annotation(Placement(transformation(extent={{-10,-120},{10,-100}})),
      __ctrlFlow(enable=false));
  final parameter Buildings.Templates.Components.Data.HeatPump datHp[nHp](
    each final typMod=if is_rev
      then Buildings.Templates.Components.Types.HeatPumpCapability.Reversible
      else Buildings.Templates.Components.Types.HeatPumpCapability.HeatingOnly,
    each final typ=typHp,
    each final cpHeaWat_default=cpHeaWat_default,
    each final cpSou_default=cpSou_default,
    final mHeaWat_flow_nominal=fill(dat.mHeaWatHp_flow_nominal, nHp),
    final mSouWwCoo_flow_nominal=fill(dat.mSouWwCooHp_flow_nominal, nHp),
    final TSouHea_nominal=fill(dat.TSouHeaHp_nominal, nHp),
    final mChiWat_flow_nominal=fill(dat.mChiWatHp_flow_nominal, nHp),
    final dpSouWwHea_nominal=fill(dat.dpSouWwHeaHp_nominal, nHp),
    final THeaWatSup_nominal=fill(dat.THeaWatSupHp_nominal, nHp),
    final dpHeaWat_nominal=fill(dat.dpHeaWatHp_nominal, nHp),
    final mSouWwHea_flow_nominal=fill(dat.mSouWwHeaHp_flow_nominal, nHp),
    final TSouCoo_nominal=fill(dat.TSouCooHp_nominal, nHp),
    each final perHea=dat.perHeaHp,
    each final perCoo=dat.perCooHp,
    final capCoo_nominal=fill(dat.capCooHp_nominal, nHp),
    final TChiWatSup_nominal=fill(dat.TChiWatSupHp_nominal, nHp),
    final capHea_nominal=fill(dat.capHeaHp_nominal, nHp),
    final P_min=fill(dat.PHp_min, nHp))
    if have_hp
    "Design and operating parameters - Each HP";
  final parameter Buildings.Templates.Components.Data.HeatPump datPhp[nPhp](
    each final typMod=Buildings.Templates.Components.Types.HeatPumpCapability.Polyvalent,
    each final typ=typHp,
    each final cpHeaWat_default=cpHeaWat_default,
    each final cpChiWatPhp_default=cpChiWat_default,
    each final cpSou_default=cpSou_default,
    final mHeaWat_flow_nominal=fill(dat.mHeaWatPhp_flow_nominal, nPhp),
    final mSouWwCoo_flow_nominal=fill(dat.mSouWwCooPhp_flow_nominal, nPhp),
    final TSouHea_nominal=fill(dat.TSouHeaPhp_nominal, nPhp),
    final mChiWat_flow_nominal=fill(dat.mChiWatPhp_flow_nominal, nPhp),
    final dpSouWwHea_nominal=fill(dat.dpSouWwHeaPhp_nominal, nPhp),
    final THeaWatSup_nominal=fill(dat.THeaWatSupPhp_nominal, nPhp),
    final dpHeaWat_nominal=fill(dat.dpHeaWatPhp_nominal, nPhp),
    final dpChiWatPhp_nominal=fill(dat.dpChiWatPhp_nominal, nPhp),
    final mSouWwHea_flow_nominal=fill(dat.mSouWwHeaPhp_flow_nominal, nPhp),
    final TSouCoo_nominal=fill(dat.TSouCooPhp_nominal, nPhp),
    each final perPhp=dat.perPhp,
    final capCoo_nominal=fill(dat.capCooPhp_nominal, nPhp),
    final TChiWatSup_nominal=fill(dat.TChiWatSupPhp_nominal, nPhp),
    final capHea_nominal=fill(dat.capHeaPhp_nominal, nPhp),
    final capCooShc_nominal=fill(dat.capCooShcPhp_nominal, nPhp),
    final capHeaShc_nominal=fill(dat.capHeaShcPhp_nominal, nPhp),
    final P_min=fill(dat.PPhp_min, nPhp)) if have_php
    "Design and operating parameters - Each polyvalent HP";
  final parameter Modelica.Units.SI.MassFlowRate mHeaWatHp_flow_nominal =
    dat.mHeaWatHp_flow_nominal
    "Design HW mass flow rate - Each heat pump";
  final parameter Modelica.Units.SI.HeatFlowRate capHeaHp_nominal =
    dat.capHeaHp_nominal
    "Design heating capacity - Each heat pump";
  final parameter Modelica.Units.SI.HeatFlowRate QHeaHp_flow_nominal =
    abs(capHeaHp_nominal)
    "Design heating heat flow rate - Each heat pump";
  final parameter Modelica.Units.SI.PressureDifference dpHeaWatHp_nominal =
    dat.dpHeaWatHp_nominal
    "Design HW pressure drop - Each heat pump";
  final parameter Modelica.Units.SI.Temperature THeaWatSupHp_nominal =
    dat.THeaWatSupHp_nominal
    "Design HW supply temperature - Each heat pump";
  final parameter Modelica.Units.SI.Temperature THeaWatRetHp_nominal =
    dat.THeaWatRetHp_nominal
    "Design HW return temperature - Each heat pump";
  final parameter Modelica.Units.SI.MassFlowRate mChiWatHp_flow_nominal =
    dat.mChiWatHp_flow_nominal
    "Design CHW mass flow rate - Each heat pump"
    annotation(Dialog(group="Nominal condition"));
  final parameter Modelica.Units.SI.PressureDifference dpChiWatHp_nominal =
    dat.dpChiWatHp_nominal
    "Design CHW pressure drop - Each heat pump";
  final parameter Modelica.Units.SI.HeatFlowRate capCooHp_nominal =
    dat.capCooHp_nominal
    "Design cooling capacity - Each heat pump";
  final parameter Modelica.Units.SI.HeatFlowRate QCooHp_flow_nominal =
    -abs(capCooHp_nominal)
    "Design cooling heat flow rate - Each heat pump";
  final parameter Modelica.Units.SI.Temperature TChiWatSupHp_nominal =
    dat.TChiWatSupHp_nominal
    "Design CHW supply temperature - Each heat pump";
  final parameter Modelica.Units.SI.Temperature TChiWatRetHp_nominal =
    dat.TChiWatRetHp_nominal
    "Design CHW return temperature - Each heat pump";
  final parameter Modelica.Units.SI.MassFlowRate mSouHeaHp_flow_nominal =
    dat.mSouHeaHp_flow_nominal
    "Design source fluid mass flow rate in heating mode - Each heat pump";
  final parameter Modelica.Units.SI.PressureDifference dpSouHeaHp_nominal =
    dat.dpSouHeaHp_nominal
    "Design source fluid pressure drop in heating mode - Each heat pump";
  final parameter Modelica.Units.SI.MassFlowRate mSouCooHp_flow_nominal =
    dat.mSouCooHp_flow_nominal
    "Design source fluid mass flow rate in cooling mode - Each heat pump";
  final parameter Modelica.Units.SI.PressureDifference dpSouCooHp_nominal =
    dat.dpSouCooHp_nominal
    "Designs source fluid pressure drop in cooling mode - Each heat pump";
  final parameter Modelica.Units.SI.Temperature TSouCooHp_nominal =
    dat.TSouCooHp_nominal
    "Design OAT or source fluid supply temperature (condenser entering) in cooling mode - Each heat pump";
  final parameter Modelica.Units.SI.Temperature TSouHeaHp_nominal =
    dat.TSouHeaHp_nominal
    "Design OAT or source fluid supply temperature (evaporator entering) in heating mode - Each heat pump";
  parameter Modelica.Fluid.Types.Dynamics energyDynamics =
    Modelica.Fluid.Types.Dynamics.DynamicFreeInitial
    "Type of energy balance: dynamic (3 initialization options) or steady state"
    annotation(Evaluate=true,
      Dialog(tab="Dynamics",
        group="Conservation equations"));
  parameter Boolean allowFlowReversal = true
    "Load side flow reversal: false to simplify equations, assuming, but not enforcing, no flow reversal"
    annotation(Dialog(tab="Assumptions"),
      Evaluate=true);
  parameter Boolean allowFlowReversalSou = true
    "Source side flow reversal: false to simplify equations, assuming, but not enforcing, no flow reversal"
    annotation(Dialog(tab="Assumptions",
      enable=typHp ==
        Buildings.Templates.Components.Types.HeatPump.WaterToWater),
      Evaluate=true);
  parameter Boolean have_dpChiHeaWat = true
    "Set to true for CHW/HW pressure drop computed by this model, false for external computation"
    annotation(Evaluate=true,
      Dialog(tab="Assumptions"));
  parameter Boolean have_dpSou = true
    "Set to true for source fluid pressure drop computed by this model, false for external computation"
    annotation(Evaluate=true,
      Dialog(tab="Assumptions",
        enable=typHp ==
          Buildings.Templates.Components.Types.HeatPump.WaterToWater));
  parameter String idEqu[nHp +nPhp]  =
    (if typHp == Buildings.Templates.Components.Types.HeatPump.AirToWater
    then "AW"
    elseif typHp == Buildings.Templates.Components.Types.HeatPump.WaterToWater
    then "WW"
    else "") .+
      {if i > nHp
      then "HR-" + String(i - nHp) else "HP-" + String(i) for i in 1:nHp +nPhp}
    "Equipment identifier"
    annotation(Dialog(tab="Advanced"));
  final parameter MediumHeaWat.SpecificHeatCapacity cpHeaWat_default =
    MediumHeaWat.specificHeatCapacityCp(staHeaWat_default)
    "HW default specific heat capacity";
  final parameter MediumHeaWat.ThermodynamicState staHeaWat_default =
    MediumHeaWat.setState_pTX(
      T=if have_hp then THeaWatSupHp_nominal
        elseif have_php then dat.THeaWatSupPhp_nominal
        else MediumHeaWat.T_default,
      p=MediumHeaWat.p_default,
      X=MediumHeaWat.X_default)
    "HW default state";
  final parameter MediumChiWat.SpecificHeatCapacity cpChiWat_default =
    MediumChiWat.specificHeatCapacityCp(staChiWat_default)
    "CHW default specific heat capacity";
  final parameter MediumChiWat.ThermodynamicState staChiWat_default =
    MediumChiWat.setState_pTX(
      T=if have_hp and is_rev then TChiWatSupHp_nominal
        elseif have_php then dat.TChiWatSupPhp_nominal
        else MediumChiWat.T_default,
      p=MediumChiWat.p_default,
      X=MediumChiWat.X_default)
    "CHW default state";
  final parameter MediumSou.SpecificHeatCapacity cpSou_default =
    MediumSou.specificHeatCapacityCp(staSou_default)
    "Source fluid default specific heat capacity";
  final parameter MediumSou.ThermodynamicState staSou_default =
    MediumSou.setState_pTX(
      T=if have_hp then TSouHeaHp_nominal
        elseif have_php then dat.TSouHeaPhp_nominal
        else MediumSou.T_default,
      p=MediumSou.p_default,
      X=MediumSou.X_default)
    "Source fluid default state";
  // Diagnostics
  parameter Boolean show_T = false
    "= true, if actual temperature at port is computed"
    annotation(Dialog(tab="Advanced",
      group="Diagnostics"),
      HideResult=true);
  Modelica.Fluid.Interfaces.FluidPorts_b ports_bChiHeaWatHp[nHp](
    redeclare each final package Medium=MediumHeaWat,
    each m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else 0),
    each h_outflow(
      start=MediumHeaWat.h_default,
      nominal=MediumHeaWat.h_default))
    if have_hp
    "CHW/HW supply – Heat pumps"
    annotation(Placement(transformation(extent={{-10,-40},{10,40}},
      rotation=90,
      origin={-180,200}),
      iconTransformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={-820,400})));
  Modelica.Fluid.Interfaces.FluidPorts_a ports_aChiHeaWatHp[nHp](
    redeclare each final package Medium=MediumHeaWat,
    each m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0),
    each h_outflow(
      start=MediumHeaWat.h_default,
      nominal=MediumHeaWat.h_default))
    if have_hp
    "CHW/HW return – Heat pumps"
    annotation(Placement(transformation(extent={{-10,-40},{10,40}},
      rotation=90,
      origin={180,200}),
      iconTransformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={820,400})));
  Modelica.Fluid.Interfaces.FluidPorts_b ports_bSou[nHp +nPhp](
    redeclare each final package Medium=MediumSou,
    each m_flow(
      max=if allowFlowReversalSou then +Modelica.Constants.inf else 0),
    each h_outflow(start=MediumSou.h_default, nominal=MediumSou.h_default))
    "Source fluid return (from heat pumps)"
    annotation(Placement(
      iconVisible=typHp ==
        Buildings.Templates.Components.Types.HeatPump.WaterToWater,
      transformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={160,-200}),
      iconTransformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={500,-398})));
  Modelica.Fluid.Interfaces.FluidPorts_a ports_aSou[nHp +nPhp](
    redeclare each final package Medium=MediumSou,
    each m_flow(
      min=if allowFlowReversalSou then -Modelica.Constants.inf else 0),
    each h_outflow(start=MediumSou.h_default, nominal=MediumSou.h_default))
    "Source fluid supply (to heat pumps)"
    annotation(Placement(
      iconVisible=typHp ==
        Buildings.Templates.Components.Types.HeatPump.WaterToWater,
      transformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={-160,-200}),
      iconTransformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={-500,-400})));
  Modelica.Fluid.Interfaces.FluidPorts_b ports_bHeaWatPhp[nPhp](
    redeclare each final package Medium=MediumHeaWat,
    each m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else 0),
    each h_outflow(
      start=MediumHeaWat.h_default,
      nominal=MediumHeaWat.h_default))
    if have_php
    "HW supply – Polyvalent heat pumps"
    annotation(Placement(transformation(extent={{-10,-40},{10,40}},
      rotation=90,
      origin={-120,200}),
      iconTransformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={-660,400})));
  Modelica.Fluid.Interfaces.FluidPorts_b ports_bChiWatPhp[nPhp](
    redeclare each final package Medium=MediumChiWat,
    each m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else 0),
    each h_outflow(
      start=MediumChiWat.h_default,
      nominal=MediumChiWat.h_default))
    if have_php
    "CHW supply – Polyvalent heat pumps"
    annotation(Placement(transformation(extent={{-10,-40},{10,40}},
      rotation=90,
      origin={-60,200}),
      iconTransformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={-500,400})));
  Modelica.Fluid.Interfaces.FluidPorts_a ports_aHeaWatPhp[nPhp](
    redeclare each final package Medium=MediumHeaWat,
    each m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0),
    each h_outflow(
      start=MediumHeaWat.h_default,
      nominal=MediumHeaWat.h_default))
    if have_php
    "HW return – Polyvalent heat pumps"
    annotation(Placement(transformation(extent={{-10,-40},{10,40}},
      rotation=90,
      origin={120,200}),
      iconTransformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={660,400})));
  Modelica.Fluid.Interfaces.FluidPorts_a ports_aChiWatPhp[nPhp](
    redeclare each final package Medium=MediumChiWat,
    each m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0),
    each h_outflow(
      start=MediumChiWat.h_default,
      nominal=MediumChiWat.h_default))
    if have_php
    "CHW return – Polyvalent heat pumps"
    annotation(Placement(transformation(extent={{-10,-40},{10,40}},
      rotation=90,
      origin={60,200}),
      iconTransformation(extent={{-10,-40},{10,40}},
        rotation=90,
        origin={500,400})));
  Buildings.Templates.Plants.HeatPumps.Interfaces.Bus bus
    "Plant control bus"
    annotation(Placement(transformation(extent={{-40,180},{0,220}}),
      iconTransformation(extent={{-20,380},{20,420}})));
  Buildings.BoundaryConditions.WeatherData.Bus busWea
    if typHp == Buildings.Templates.Components.Types.HeatPump.AirToWater
    "Weather bus"
    annotation(Placement(transformation(extent={{0,180},{40,220}}),
      iconTransformation(extent={{-220,380},{-180,420}})));
  MediumSou.ThermodynamicState sta_aSou[nHp +nPhp]  =
    MediumSou.setState_phX(
      ports_aSou.p,
      noEvent(actualStream(ports_aSou.h_outflow)),
      noEvent(actualStream(ports_aSou.Xi_outflow)))
    if show_T
    "Source medium properties in port_aSou";
  MediumSou.ThermodynamicState sta_bSou[nHp +nPhp]  =
    MediumSou.setState_phX(
      ports_bSou.p,
      noEvent(actualStream(ports_bSou.h_outflow)),
      noEvent(actualStream(ports_bSou.Xi_outflow)))
    if show_T
    "Source medium properties in port_bSou";
  MediumHeaWat.ThermodynamicState sta_aChiHeaWatHp[nHp] =
    MediumHeaWat.setState_phX(
      ports_aChiHeaWatHp.p,
      noEvent(actualStream(ports_aChiHeaWatHp.h_outflow)),
      noEvent(actualStream(ports_aChiHeaWatHp.Xi_outflow)))
    if show_T and have_hp
    "Source medium properties in port_aChiHeaWatHp";
  MediumHeaWat.ThermodynamicState sta_bChiHeaWatHp[nHp] =
    MediumHeaWat.setState_phX(
      ports_bChiHeaWatHp.p,
      noEvent(actualStream(ports_bChiHeaWatHp.h_outflow)),
      noEvent(actualStream(ports_bChiHeaWatHp.Xi_outflow)))
    if show_T and have_hp
    "Source medium properties in port_bChiHeaWatHp";
  MediumHeaWat.ThermodynamicState sta_aHeaWatPhp[nPhp] =
    MediumHeaWat.setState_phX(
      ports_aHeaWatPhp.p,
      noEvent(actualStream(ports_aHeaWatPhp.h_outflow)),
      noEvent(actualStream(ports_aHeaWatPhp.Xi_outflow)))
    if show_T and have_php
    "Source medium properties in port_aHeaWatPhp";
  MediumHeaWat.ThermodynamicState sta_bHeaWatPhp[nPhp] =
    MediumHeaWat.setState_phX(
      ports_bHeaWatPhp.p,
      noEvent(actualStream(ports_bHeaWatPhp.h_outflow)),
      noEvent(actualStream(ports_bHeaWatPhp.Xi_outflow)))
    if show_T and have_php
    "Source medium properties in port_bHeaWatPhp";
  MediumChiWat.ThermodynamicState sta_aChiWatPhp[nPhp] =
    MediumChiWat.setState_phX(
      ports_aChiWatPhp.p,
      noEvent(actualStream(ports_aChiWatPhp.h_outflow)),
      noEvent(actualStream(ports_aChiWatPhp.Xi_outflow)))
    if show_T and have_php
    "Source medium properties in port_aChiWatPhp";
  MediumChiWat.ThermodynamicState sta_bChiWatPhp[nPhp] =
    MediumChiWat.setState_phX(
      ports_bChiWatPhp.p,
      noEvent(actualStream(ports_bChiWatPhp.h_outflow)),
      noEvent(actualStream(ports_bChiWatPhp.Xi_outflow)))
    if show_T and have_php
    "Source medium properties in port_bChiWatPhp";
  protected
  Buildings.Templates.Components.Interfaces.Bus busHp[nHp]
    if have_hp
    "Heat pump control bus"
    annotation(Placement(transformation(extent={{-20,140},{20,180}}),
      iconTransformation(extent={{-522,206},{-482,246}})));
  protected
  Buildings.Templates.Components.Interfaces.Bus busPhp[nPhp]
    if have_php
    "Polyvalent HP control bus"
    annotation(Placement(transformation(extent={{-60,140},{-20,180}}),
      iconTransformation(extent={{-522,206},{-482,246}})));
equation
  connect(bus.hp, busHp)
    annotation(Line(points={{-20,200},{-20,160},{0,160}},
      color={255,204,51},
      thickness=0.5));
  connect(bus.php, busPhp)
    annotation(Line(points={{-20,200},{-20,160},{-40,160}},
      color={255,204,51},
      thickness=0.5));
annotation(Diagram(coordinateSystem(extent={{-200,-200},{200,200}})),
  Icon(coordinateSystem(preserveAspectRatio=false,
    extent={{-2400,-400},{2400,400}}),
    graphics={Bitmap(extent={{1880,160},{1960,240}},
      fileName="modelica://Buildings/Resources/Images/Templates/Components/Boilers/ControllerOnboard.svg",
      visible=nHp + nPhp >= 1),
    Rectangle(extent={{2240,400},{1960,0}},
      visible=nHp + nPhp >= 1,
      lineThickness=1),
    Text(extent={{1960,250},{2240,150}},
      textColor={0,0,0},
      visible=nHp + nPhp >= 1,
      textString=idEqu[1]),
    Bitmap(extent={{1080,160},{1160,240}},
      fileName="modelica://Buildings/Resources/Images/Templates/Components/Boilers/ControllerOnboard.svg",
      visible=nHp + nPhp >= 2),
    Rectangle(extent={{1440,400},{1160,0}},
      visible=nHp + nPhp >= 2,
      lineThickness=1),
    Text(extent={{1160,250},{1440,150}},
      textColor={0,0,0},
      visible=nHp + nPhp >= 2,
      textString=idEqu[2]),
    Bitmap(extent={{280,160},{360,240}},
      fileName="modelica://Buildings/Resources/Images/Templates/Components/Boilers/ControllerOnboard.svg",
      visible=nHp + nPhp >= 3),
    Rectangle(extent={{640,400},{360,0}},
      visible=nHp + nPhp >= 3,
      lineThickness=1),
    Text(extent={{360,250},{640,150}},
      textColor={0,0,0},
      visible=nHp + nPhp >= 3,
      textString=idEqu[3]),
    Bitmap(extent={{-520,160},{-440,240}},
      fileName="modelica://Buildings/Resources/Images/Templates/Components/Boilers/ControllerOnboard.svg",
      visible=nHp + nPhp >= 4),
    Rectangle(extent={{-160,400},{-440,0}},
      lineColor={0,0,0},
      lineThickness=1,
      visible=nHp + nPhp >= 4),
    Text(extent={{-440,250},{-160,150}},
      textColor={0,0,0},
      visible=nHp + nPhp >= 4,
      textString=idEqu[4]),
    Bitmap(extent={{-1320,160},{-1240,240}},
      fileName="modelica://Buildings/Resources/Images/Templates/Components/Boilers/ControllerOnboard.svg",
      visible=nHp + nPhp >= 5),
    Rectangle(extent={{-960,400},{-1240,0}},
      lineColor={0,0,0},
      lineThickness=1,
      visible=nHp + nPhp >= 5),
    Text(extent={{-1240,250},{-960,150}},
      textColor={0,0,0},
      visible=nHp + nPhp >= 5,
      textString=idEqu[5]),
    Bitmap(extent={{-2120,160},{-2040,240}},
      fileName="modelica://Buildings/Resources/Images/Templates/Components/Boilers/ControllerOnboard.svg",
      visible=nHp + nPhp >= 6),
    Rectangle(extent={{-1760,400},{-2040,0}},
      lineColor={0,0,0},
      lineThickness=1,
      visible=nHp + nPhp >= 6),
    Text(extent={{-2040,250},{-1760,150}},
      textColor={0,0,0},
      visible=nHp + nPhp >= 6,
      textString=idEqu[6]),
    Line(points={{2400,400},{2400,-80},{2200,-80},{2200,0}},
      color={0,0,0},
      thickness=5,
      pattern=LinePattern.Dash,
      visible=nHp + nPhp >= 1 and nHp < 1),
    Line(points={{1600,400},{1600,-80},{1400,-80},{1400,0}},
      color={0,0,0},
      thickness=5,
      pattern=LinePattern.Dash,
      visible=nHp + nPhp >= 2 and nHp < 2),
    Line(points={{800,400},{800,-80},{600,-80},{600,0}},
      color={0,0,0},
      thickness=5,
      pattern=LinePattern.Dash,
      visible=nHp + nPhp >= 3 and nHp < 3),
    Line(points={{0,400},{0,-80},{-200,-80},{-200,0}},
      color={0,0,0},
      thickness=5,
      pattern=LinePattern.Dash,
      visible=nHp + nPhp >= 4 and nHp < 4),
    Line(points={{-800,400},{-800,-80},{-1000,-80},{-1000,0}},
      color={0,0,0},
      thickness=5,
      pattern=LinePattern.Dash,
      visible=nHp + nPhp >= 5 and nHp < 5),
    Line(points={{-1600,400},{-1600,-80},{-1800,-80},{-1800,0}},
      color={0,0,0},
      thickness=5,
      pattern=LinePattern.Dash,
      visible=nHp + nPhp >= 6 and nHp < 6),
    Line(points={{1000,400},{1000,-80},{1200,-80},{1200,0}},
      color={0,0,0},
      thickness=5,
      visible=nHp + nPhp >= 2 and nHp < 2),
    Line(points={{1800,400},{1800,-80},{2000,-80},{2000,0}},
      color={0,0,0},
      thickness=5,
      visible=nHp + nPhp >= 1 and nHp < 1),
    Line(points={{200,400},{200,-80},{400,-80},{400,0}},
      color={0,0,0},
      thickness=5,
      visible=nHp + nPhp >= 3 and nHp < 3),
    Line(points={{-600,400},{-600,-80},{-400,-80},{-400,0}},
      color={0,0,0},
      thickness=5,
      visible=nHp + nPhp >= 4 and nHp < 4),
    Line(points={{-1400,400},{-1400,-80},{-1200,-80},{-1200,0}},
      color={0,0,0},
      thickness=5,
      visible=nHp + nPhp >= 5 and nHp < 5),
    Line(points={{-2200,400},{-2200,-80},{-2000,-80},{-2000,0}},
      color={0,0,0},
      thickness=5,
      visible=nHp + nPhp >= 6 and nHp < 6)}),
  Documentation(
    info="<html>
<p>
  This partial class provides a standard interface for heat pump group models.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Guarded temperature arguments in <code>staHeaWat_default</code>, <code>staChiWat_default</code>, and <code>staSou_default</code> for polyvalent-only and non-reversible configurations.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
July 10, 2026, by Antoine Gautier:<br/>
Refactored to support polyvalent heat pumps.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4512\">#4512</a>.
</li>
</ul>
</html>"));
end PartialHeatPumpGroup;
