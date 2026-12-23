within Buildings.Examples.DemandFlexibility.ChillerSetpointReset;
model Guideline36
  "Variable air volume flow system with terminal reheat and five thermal zones"
  extends Modelica.Icons.Example;
  extends Buildings.Examples.DemandFlexibility.ChillerSetpointReset.BaseClasses.HVACBuilding(
    mCor_flow_nominal=ACHCor*VRooCor*conv,
    mSou_flow_nominal=ACHSou*VRooSou*conv,
    mEas_flow_nominal=ACHEas*VRooEas*conv,
    mNor_flow_nominal=ACHNor*VRooNor*conv,
    mWes_flow_nominal=ACHWes*VRooWes*conv,
    redeclare Buildings.Examples.VAVReheat.BaseClasses.Guideline36 hvac(
        TCooWatInl_nominal=TCooWatInl_nominal),
    redeclare Buildings.Examples.VAVReheat.BaseClasses.Floor flo(sampleModel=
          true));

  parameter Real ACHCor(final unit="1/h")=6
    "Design air change per hour core";
  parameter Real ACHSou(final unit="1/h")=6
    "Design air change per hour south";
  parameter Real ACHEas(final unit="1/h")=9
    "Design air change per hour east";
  parameter Real ACHNor(final unit="1/h")=6
    "Design air change per hour north";
  parameter Real ACHWes(final unit="1/h")=7
    "Design air change per hour west";
  parameter Modelica.Units.SI.Temperature TCooWatInl_nominal(displayUnit="degC") = 279.15
    "Cooling coil nominal inlet water temperature";
  Buildings.Fluid.HeatExchangers.HeaterCooler_u coo(redeclare package Medium = MediumW,
    m_flow_nominal=hvac.mCooWat_flow_nominal,
    dp_nominal=1000,
    T_start=TCooWatInl_nominal,
    Q_flow_nominal=-100000)
    "Ideal cooler for the chilled water supply"
    annotation (Placement(transformation(extent={{-80,-140},{-60,-120}})));
  Buildings.Fluid.MixingVolumes.MixingVolume vol(
    T_start=TCooWatInl_nominal,
    m_flow_nominal=hvac.mCooWat_flow_nominal,
    V=0.05,
    nPorts=2,
    redeclare package Medium = MediumW)
    "Mixing volume for the cooling coil return water"
    annotation (Placement(transformation(extent={{-140,-60},{-120,-40}})));
  Buildings.Fluid.Sources.Boundary_pT bou(          redeclare package Medium = MediumW, nPorts=1)
    "Pressure and temperature boundary at the primary pump inlet"
    annotation (Placement(transformation(extent={{-200,-140},{-180,-120}})));
  Buildings.Controls.Continuous.LimPID conPID(k=0.3, Ti=300,
    reverseActing=false)
    "Controller for the chilled water supply temperature"
    annotation (Placement(transformation(extent={{-180,-40},{-160,-20}})));
  Buildings.Fluid.Movers.SpeedControlled_y mov(
    redeclare package Medium = MediumW,
    T_start=TCooWatInl_nominal,
    redeclare Buildings.Fluid.Movers.Data.Pumps.Wilo.Stratos50slash1to12 per,
    addPowerToMedium=false)
    "Primary chilled water pump"
    annotation (Placement(transformation(extent={{-140,-140},{-120,-120}})));
  Modelica.Blocks.Sources.RealExpression yValCooCoi(y=hvac.valCooCoi.y)
    "Cooling coil valve position"
    annotation (Placement(transformation(extent={{-280,-110},{-260,-90}})));
  Buildings.Controls.OBC.CDL.Reals.GreaterThreshold greThr(t=0.2, h=0.05)
    "Check if the cooling coil valve position is sufficient to enable the primary pump"
    annotation (Placement(transformation(extent={{-240,-110},{-220,-90}})));
  Buildings.Controls.OBC.CDL.Conversions.BooleanToReal booToRea
    "Convert the primary pump enable signal to a normalized speed command"
    annotation (Placement(transformation(extent={{-200,-110},{-180,-90}})));
  Modelica.Blocks.Sources.RealExpression QHeaTot_flow(y=QHeaCoi_flow.y +
        QHeaTer_flow.y) "Total heat flow"
    annotation (Placement(transformation(extent={{-140,60},{-120,80}})));
  Modelica.Blocks.Sources.RealExpression QHeaCoi_flow(y=hvac.heaCoi.Q2_flow)
    "Heat flow at the heating coil (positive during normal heating when heat leaves the heating coil and enters the air stream)"
    annotation (Placement(transformation(extent={{-300,60},{-280,80}})));
  Modelica.Blocks.Sources.RealExpression QCooCoi_flow(y=hvac.cooCoi.Q2_flow)
    "Heat flow at the cooling coil (negative during normal cooling when heat leaves the air stream and enters the cooling coil)"
    annotation (Placement(transformation(extent={{-240,60},{-220,80}})));
  Modelica.Blocks.Sources.RealExpression QHeaTer_flow(y=hvac.VAVBox[1].terHea.Q2_flow
         + hvac.VAVBox[2].terHea.Q2_flow + hvac.VAVBox[3].terHea.Q2_flow + hvac.VAVBox[
        4].terHea.Q2_flow + hvac.VAVBox[5].terHea.Q2_flow)
    "Heat flow at the heating units of all terminal boxes combined (positive during normal heating when heat leaves the heating units of terminal boxes and enters the air stream)"
    annotation (Placement(transformation(extent={{-180,60},{-160,80}})));
  Modelica.Blocks.Sources.RealExpression COPHeaCoi(y=(weaDat.weaBus.TDryBul - 273.15)
        *0.05 + 3)
    "The coefficient of performance of the heating equipment, such as a heat pump, that serves the heating coil "
    annotation (Placement(transformation(extent={{-300,40},{-280,60}})));
  Modelica.Blocks.Sources.RealExpression COPCoo(y=-(weaDat.weaBus.TDryBul - 273.15)
        *0.05 + 4.5) "The coefficient of performance of the ideal cooler"
    annotation (Placement(transformation(extent={{-240,40},{-220,60}})));
  Modelica.Blocks.Sources.RealExpression COPHeaTer(y=(weaDat.weaBus.TDryBul - 273.15)
        *0.05 + 2.5)
    "The coefficient of performance of the heating equipment, such as a heat pump, that serves the heating units inside the terminal boxes"
    annotation (Placement(transformation(extent={{-180,40},{-160,60}})));
  Modelica.Blocks.Sources.RealExpression PEleHeaCoi(y=max(QHeaCoi_flow.y/
        COPHeaCoi.y, 0))
    "The electricity consumption of the heating equipment, such as a heat pump, that serves the heating coil "
    annotation (Placement(transformation(extent={{-300,20},{-280,40}})));
  Modelica.Blocks.Sources.RealExpression PEleCoo(y=max(-QCoo_flow.y/COPCoo.y, 0))
    "The electricity consumption of the ideal cooler"
    annotation (Placement(transformation(extent={{-240,20},{-220,40}})));
  Modelica.Blocks.Sources.RealExpression PEleHeaTer(y=max(QHeaTer_flow.y/
        COPHeaTer.y, 0))
    "The electricity consumption of the heating equipment, such as a heat pump, that serves the heating units inside the terminal boxes"
    annotation (Placement(transformation(extent={{-180,20},{-160,40}})));
  Modelica.Blocks.Sources.RealExpression PEleHeaTot(y=PEleHeaCoi.y + PEleHeaTer.y)
    "Total heating electricity consumption"
    annotation (Placement(transformation(extent={{-140,40},{-120,60}})));
  Modelica.Blocks.Sources.RealExpression PEleTot(y=PEleHeaTot.y + PEleCoo.y)
    "Total electricity consumption from both heating and cooling"
    annotation (Placement(transformation(extent={{-140,20},{-120,40}})));
  Modelica.Blocks.Sources.RealExpression QCoo_flow(y=coo.Q_flow)
    "Heat flow at the ideal cooler (negative during normal cooling when heat leaves the air stream and enters the ideal cooler)"
    annotation (Placement(transformation(extent={{-240,80},{-220,100}})));
  Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Controller conChiSet(
    final nChi=1,
    final zonConVar=Buildings.Controls.OBC.DemandFlexibility.Types.ZoneControlVariant.Variant_2,
    final setChaWaiTim=300,
    final dTChiSetShe=0.25,
    final dTChiSetReb=0.25,
    final TChiSetDef={TCooWatInl_nominal},
    final TChiSetTarShe={TCooWatInl_nominal + 4}) "Chiller setpoint controller"
    annotation (Placement(transformation(extent={{-260,-10},{-240,10}})));
  Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Subsequences.Qualification           qua(
    final nChi=1,
    final uCooCoiMax={0.95},
    final fanSpeMax={0.95},
    final dTSupMax={2},
    final TZonMax = {298.15},
    final TChiWatSupMax={TCooWatInl_nominal + 5},
    final uCooCoiHys=0.01,
    final fanSpeHys=0.01,
    final dTSupHys=0.1,
    final TZonHys = 0.1,
    final TChiWatSupHys = 0.1)
    "Chiller qualification check"
    annotation (Placement(transformation(extent={{-360,0},{-340,20}})));
  Modelica.Blocks.Sources.RealExpression             fanSpe(y=hvac.fanSup.y)
    "Air handling unit fan speed"
    annotation (Placement(transformation(extent={{-420,0},{-400,20}})));
  Modelica.Blocks.Sources.RealExpression             dTSup(y=hvac.TSup.T - hvac.conAHU.TAirSupSet)
    "Air handling unit supply air temperature minus its setpoint"
    annotation (Placement(transformation(extent={{-420,-20},{-400,0}})));
  Modelica.Blocks.Sources.RealExpression TZon(y=flo.TRooAir[1])
    "Zone air temperature for the one zone with the highest cooling "
    annotation (Placement(transformation(extent={{-420,30},{-400,50}})));
  Modelica.Blocks.Sources.RealExpression TChiWatSup(y=coo.vol.heatPort.T)
    "Chiller supply water temperature"
    annotation (Placement(transformation(extent={{-420,-40},{-400,-20}})));
  Buildings.Controls.OBC.CDL.Integers.Sources.TimeTable           demFleMod(
    final table=[0,1; 16,2; 21,3; 23,1; 24,1],
    timeScale=3600,
    final period=86400)
    "Demand flexibility mode"
    annotation (Placement(transformation(extent={{-340,-40},{-320,-20}})));
  Buildings.Controls.OBC.CDL.Discrete.UnitDelay uniDel(each final samplePeriod=10, each final
            y_start=TCooWatInl_nominal)
    "Emulates a delayed setpoint change from the external chilled water setpoint controller"
    annotation (Placement(transformation(extent={{-220,-10},{-200,10}})));
equation
  connect(conPID.y,coo. u) annotation (Line(points={{-159,-30},{-100,-30},{-100,
          -124},{-82,-124}}, color={0,0,127}));
  connect(hvac.portCooCoiRet, vol.ports[1]) annotation (Line(points={{6.25,-28},
          {6,-28},{6,-60},{-131,-60}}, color={0,127,255}));
  connect(vol.ports[2], mov.port_a) annotation (Line(points={{-129,-60},{-152,-60},
          {-152,-130},{-140,-130}}, color={0,127,255}));
  connect(bou.ports[1], mov.port_a)
    annotation (Line(points={{-180,-130},{-140,-130}}, color={0,127,255}));
  connect(mov.port_b, coo.port_a)
    annotation (Line(points={{-120,-130},{-80,-130}}, color={0,127,255}));
  connect(yValCooCoi.y, greThr.u)
    annotation (Line(points={{-259,-100},{-242,-100}}, color={0,0,127}));
  connect(greThr.y, booToRea.u)
    annotation (Line(points={{-218,-100},{-202,-100}}, color={255,0,255}));
  connect(booToRea.y, mov.y) annotation (Line(points={{-178,-100},{-130,-100},{-130,
          -118}},                         color={0,0,127}));
  connect(coo.port_b, hvac.portCooCoiSup) annotation (Line(points={{-60,-130},{-2,
          -130},{-2,-28}}, color={0,127,255}));
  connect(qua.yQua, conChiSet.uQua) annotation (Line(points={{-338,10},{-300,10},
          {-300,8},{-262,8}},   color={255,0,255}));
  connect(demFleMod.y[1], conChiSet.demFleMod) annotation (Line(points={{-318,
          -30},{-300,-30},{-300,-4.2},{-262,-4.2}},
                                               color={255,127,0}));
  connect(fanSpe.y, qua.fanSpe[1])
    annotation (Line(points={{-399,10},{-362,10}}, color={0,0,127}));
  connect(TZon.y, qua.TZon[1]) annotation (Line(points={{-399,40},{-370,40},{-370,
          18},{-362,18}}, color={0,0,127}));
  connect(dTSup.y, qua.dTSup[1]) annotation (Line(points={{-399,-10},{-380,-10},
          {-380,6},{-362,6}}, color={0,0,127}));
  connect(TChiWatSup.y, qua.TChiWatSup[1]) annotation (Line(points={{-399,-30},{
          -370,-30},{-370,2},{-362,2}}, color={0,0,127}));
  connect(yValCooCoi.y, qua.uCooCoi[1]) annotation (Line(points={{-259,-100},{-250,
          -100},{-250,-80},{-440,-80},{-440,26},{-380,26},{-380,14},{-362,14}},
        color={0,0,127}));
  connect(conChiSet.TChiSetCom[1], uniDel.u)
    annotation (Line(points={{-238,0},{-222,0}}, color={0,0,127}));
  connect(uniDel.y, conChiSet.TChiSetCur[1]) annotation (Line(points={{-198,0},
          {-190,0},{-190,-20},{-280,-20},{-280,-8},{-262,-8}},color={0,0,127}));
  connect(uniDel.y, conPID.u_s) annotation (Line(points={{-198,0},{-190,0},{-190,
          -30},{-182,-30}}, color={0,0,127}));
  connect(TChiWatSup.y, conPID.u_m) annotation (Line(points={{-399,-30},{-370,-30},
          {-370,-60},{-170,-60},{-170,-42}},   color={0,0,127}));
  annotation (
    Documentation(info="<html>
<p>
This model demonstrates the closed-loop interaction between a chilled-water
temperature setpoint reset controller, an air-side HVAC system, and a building.
The air-side system and building are the same as in
<a href=\"modelica://Buildings.Examples.VAVReheat.Guideline36\">
Buildings.Examples.VAVReheat.Guideline36</a>.
This documentation therefore focuses on the chilled-water loop and the
additional demand flexibility controls.
</p>
<h4>Chilled-water loop</h4>
<p>
The ideal cooling source and sink of the original model are replaced by a
simplified chiller plant consisting of an ideal cooler, a primary pump, and a
mixing volume. Water returning from the cooling coil is circulated through the
cooler and back to the coil. The pump runs when the cooling coil valve position
exceeds 0.2, with hysteresis applied to this threshold. A PI controller adjusts
the heat flow of the ideal cooler so that the measured chilled-water supply
temperature tracks the commanded setpoint.
</p>
<p>
The commanded setpoint passes through a unit delay with a sampling period of
10&nbsp;s before it is sent to the PI controller. This delayed value also provides
the current setpoint feedback <code>TChiSetCur</code> to the demand flexibility
controller. It therefore represents a downstream chilled-water setpoint
controller and closes the setpoint reset feedback loop.
</p>
<h4>Demand flexibility control</h4>
<p>
The chiller setpoint reset controller
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Controller\">
Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Controller</a>
uses control Variant&nbsp;2, which makes gradual setpoint changes without using a
building electricity demand target. A daily schedule selects the default mode
until 16:00, load-shed mode from 16:00 to 21:00, load-rebound mode from 21:00 to
23:00, and the default mode after 23:00.
</p>
<p>
The default chilled-water temperature setpoint is 6&nbsp;&deg;C. When the chiller
is qualified, the controller changes the setpoint every 300&nbsp;s in increments
of 0.25&nbsp;K: it raises the setpoint during load shed toward a maximum of
10&nbsp;&deg;C and lowers it during load rebound toward the default value.
If the chiller is not qualified, the setpoint is held at its current value during
these modes. In default mode, the setpoint returns directly to 6&nbsp;&deg;C.
Raising the chilled-water temperature reduces the cooling delivered to the
air-side system during the load-shed period.
</p>
<h4>Interaction with the HVAC system and building</h4>
<p>
The air-side ASHRAE Guideline&nbsp;36 controls continue to regulate the cooling
coil valve, supply fan, dampers, and terminal reheat in response to the changed
chilled-water temperature and the resulting zone loads. Changes in cooling coil
capacity therefore propagate through the supply air conditions to the building,
while measurements from the HVAC system and building determine whether further
setpoint changes are allowed.
</p>
<p>
The qualification block
<a href=\"modelica://Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Subsequences.Qualification\">
Buildings.Controls.OBC.DemandFlexibility.ChillerSetpointReset.Subsequences.Qualification</a>
prevents further adjustment when the cooling load is at its limit, the monitored
zone becomes too warm, or the chilled-water supply temperature becomes too high.
The cooling load is considered to be at its limit when the cooling coil valve and
supply fan signals both exceed 0.95 and the supply air temperature is more than
2&nbsp;K above its setpoint. The other limits are 25&nbsp;&deg;C for the core zone
air temperature and 11&nbsp;&deg;C for the chilled-water supply temperature.
Hysteresis is used to prevent rapid switching of the qualification signal.
Although the model computes heating and cooling electricity use for
postprocessing, this Variant&nbsp;2 controller does not use those signals to
determine the setpoint adjustments.
</p>
</html>", revisions="<html>
<ul>
<li>
December 09, 2026, by Weiping Huang:<br/>
Copied the model from
<a href=\"modelica://Buildings.Examples.VAVReheat.Guideline36\">
Buildings.Examples.VAVReheat.Guideline36</a> and added a chiller setpoint reset
controller for the closed-loop simulation.
</li>
</ul>
</html>"),
    __Dymola_Commands(file=
          "modelica://Buildings/Resources/Scripts/Dymola/Examples/DemandFlexibility/ChillerSetpointReset/Guideline36.mos"
        "Simulate and plot"),
    experiment(
      StartTime=1.6416e+07,
      StopTime=1.65024e+07,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"),
    Icon(coordinateSystem(extent={{-100,-100},{100,100}}, grid={2,2})),
    Diagram(coordinateSystem(extent={{-460,-160},{100,100}}, grid={2,2})));
end Guideline36;
