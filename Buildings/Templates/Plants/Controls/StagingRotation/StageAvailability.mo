within Buildings.Templates.Plants.Controls.StagingRotation;
block StageAvailability
  "Compute stage availability"
  parameter Boolean have_php = false
    "Set to true for plants with polyvalent heat pumps"
    annotation (Evaluate=true);
  parameter Real staEqu[:,:](
    each unit="1",
    each min=0,
    each max=1)
    "Staging matrix – Equipment required for each stage";
  final parameter Integer nSta=if have_php then
    integer((1 + sqrt(1 + 4*size(staEqu, 1))) / 2) - 1
    else size(staEqu, 1)
    "Number of stages"
    annotation (Evaluate=true);
  final parameter Integer nEqu=size(staEqu, 2)
    "Number of equipment"
    annotation (Evaluate=true);
  Buildings.Controls.OBC.CDL.Interfaces.BooleanInput u1Ava[nEqu]
    "Equipment available signal"
    annotation (Placement(transformation(extent={{-140,-60},{-100,-20}}),
      iconTransformation(extent={{-140,-20},{-100,20}})));
  Buildings.Controls.OBC.CDL.Interfaces.BooleanOutput y1[nSta]
    "Stage available signal"
    annotation (Placement(transformation(extent={{100,-20},{140,20}}),
      iconTransformation(extent={{100,-20},{140,20}})));
  Buildings.Controls.OBC.CDL.Reals.Sources.Constant matStaEqu[nSta, nEqu](
    final k=staEqu) if not have_php
    "Staging matrix"
    annotation (Placement(transformation(extent={{-88,-10},{-68,10}})));
  Buildings.Controls.OBC.CDL.Routing.BooleanVectorReplicator booVecRep(
    final nin=nEqu,
    final nout=nSta)
    "Replicate equipment available signal"
    annotation (Placement(transformation(extent={{-88,-50},{-68,-30}})));
  Buildings.Controls.OBC.CDL.Logical.MultiAnd isAva[nSta](each final nin=3)
    "Return true if stage available"
    annotation (Placement(transformation(extent={{70,-10},{90,10}})));
  Buildings.Controls.OBC.CDL.Integers.GreaterEqual isReqAltAvaGreReq[nSta]
    "Return true if number of required available equipment higher than number of required equipment"
    annotation (Placement(transformation(extent={{30,10},{50,30}})));
  Utilities.CountTrue nReqOrAltAva[nSta](each final nin=nEqu)
    "Number of units required (with or without lead/lag alternate) and available"
    annotation (Placement(transformation(extent={{-8,30},{12,50}})));
  BaseClasses.SelectEquipmentAtStage selEquSta[nSta](each final nEqu=nEqu)
    "Select equipment at stage"
    annotation (Placement(transformation(extent={{-52,-10},{-32,10}})));
  Buildings.Controls.OBC.CDL.Interfaces.IntegerInput uStaOpp(final min=0,
      final max=nSta) if have_php
                      "Stage index of opposite mode" annotation (Placement(
        transformation(extent={{-140,20},{-100,60}}),   iconTransformation(
          extent={{-140,40},{-100,80}})));
  PolyvalentHeatPumps.ExtractStagingMatrix extSta(final sta=staEqu, final
      is_transpose=false) if have_php
    "Extract staging matrix for the opposite mode stage index"
    annotation (Placement(transformation(extent={{-88,30},{-68,50}})));
  Buildings.Controls.OBC.CDL.Integers.GreaterThreshold      notZer[nSta](each final
            t=0)
    "True if the number of units required (with or without lead/lag alternate) is nonzero"
    annotation (Placement(transformation(extent={{30,50},{50,70}})));
  Utilities.CountTrue nReqAndAva[nSta](each final nin=nEqu)
    "Number of units required (without lead/lag alternate) and available"
    annotation (Placement(transformation(extent={{-10,-38},{10,-18}})));
  Buildings.Controls.OBC.CDL.Integers.Equal allReqAva[nSta]
    "True if all units required (without lead/lag alternate) are available"
    annotation (Placement(transformation(extent={{30,-30},{50,-10}})));
protected
  final parameter Integer nPhp=if have_php then nEqu - nSta else 0
    "Number of polyvalent heat pumps"
    annotation (Evaluate=true);
  final parameter Integer nHp=if have_php then 2 * nSta - nEqu else 0
    "Number of non-polyvalent heat pumps"
    annotation (Evaluate=true);
  Buildings.Controls.OBC.CDL.Routing.RealExtractSignal extEquHp[nSta](
    each final nin=nEqu,
    each final nout=max(1, nHp),
    each final extract={min(max(1, nEqu), j) for j in 1:max(1, nHp)})
    if have_php and nHp > 0
    "Extract staging row slice for non-polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Reals.MultiSum nTotHpRea[nSta](
    each final nin=max(1, nHp))
    if have_php and nHp > 0
    "Required count of non-polyvalent heat pumps as real";
  Buildings.Controls.OBC.CDL.Conversions.RealToInteger nTotHp[nSta]
    if have_php and nHp > 0
    "Required count of non-polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Routing.BooleanExtractSignal extAvaHp[nSta](
    each final nin=nEqu,
    each final nout=max(1, nHp),
    each final extract={min(max(1, nEqu), j) for j in 1:max(1, nHp)})
    if have_php and nHp > 0
    "Extract available required or alternate flags for non-polyvalent heat pumps";
  Utilities.CountTrue nAvaHp[nSta](
    each final nin=max(1, nHp))
    if have_php and nHp > 0
    "Available count of non-polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Integers.GreaterEqual greHp[nSta]
    if have_php and nHp > 0
    "True if enough non-polyvalent heat pumps are available";
  Utilities.PlaceholderLogical phAvaHp[nSta](
    each final have_inp=have_php and nHp > 0,
    each final have_inpPh=false,
    each final u_internal=true)
    if have_php
    "Pass-through or true when plant has no non-polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Routing.RealExtractSignal extEquPhpSin[nSta](
    each final nin=nEqu,
    each final nout=max(1, nPhp),
    each final extract={min(max(1, nEqu), nHp + j) for j in 1:max(1, nPhp)})
    if have_php
    "Extract staging row slice for single-mode polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Reals.MultiSum nTotPhpSinRea[nSta](
    each final nin=max(1, nPhp))
    if have_php
    "Required count of single-mode polyvalent heat pumps as real";
  Buildings.Controls.OBC.CDL.Conversions.RealToInteger nTotPhpSin[nSta]
    if have_php
    "Required count of single-mode polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Routing.BooleanExtractSignal extAvaPhpSin[nSta](
    each final nin=nEqu,
    each final nout=max(1, nPhp),
    each final extract={min(max(1, nEqu), nHp + j) for j in 1:max(1, nPhp)})
    if have_php
    "Extract available required or alternate flags for single-mode polyvalent heat pumps";
  Utilities.CountTrue nAvaPhpSin[nSta](
    each final nin=max(1, nPhp))
    if have_php
    "Available count of single-mode polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Integers.GreaterEqual grePhpSin[nSta]
    if have_php
    "True if enough single-mode polyvalent heat pumps are available";
  Buildings.Controls.OBC.CDL.Routing.RealExtractSignal extEquPhpShc[nSta](
    each final nin=nEqu,
    each final nout=max(1, nPhp),
    each final extract={min(max(1, nEqu), nHp + nPhp + j) for j in 1:max(1, nPhp)})
    if have_php
    "Extract staging row slice for SHC-mode polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Reals.MultiSum nTotPhpShcRea[nSta](
    each final nin=max(1, nPhp))
    if have_php
    "Required count of SHC-mode polyvalent heat pumps as real";
  Buildings.Controls.OBC.CDL.Conversions.RealToInteger nTotPhpShc[nSta]
    if have_php
    "Required count of SHC-mode polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Routing.BooleanExtractSignal extAvaPhpShc[nSta](
    each final nin=nEqu,
    each final nout=max(1, nPhp),
    each final extract={min(max(1, nEqu), nHp + nPhp + j) for j in 1:max(1, nPhp)})
    if have_php
    "Extract available required or alternate flags for SHC-mode polyvalent heat pumps";
  Utilities.CountTrue nAvaPhpShc[nSta](
    each final nin=max(1, nPhp))
    if have_php
    "Available count of SHC-mode polyvalent heat pumps";
  Buildings.Controls.OBC.CDL.Integers.GreaterEqual grePhpShc[nSta]
    if have_php
    "True if enough SHC-mode polyvalent heat pumps are available";
  Buildings.Controls.OBC.CDL.Logical.Or avaPhpUni[nSta, max(1, nPhp)]
    if have_php
    "True if polyvalent unit is available for single-mode or SHC-mode slot";
  Utilities.CountTrue nAvaPhpUni[nSta](
    each final nin=max(1, nPhp))
    if have_php
    "Number of distinct available polyvalent units across single-mode and SHC-mode slots";
  Buildings.Controls.OBC.CDL.Integers.Add nTotPhp[nSta]
    if have_php
    "Total polyvalent heat pumps required across single-mode and SHC-mode slots";
  Buildings.Controls.OBC.CDL.Integers.GreaterEqual grePhpUni[nSta]
    if have_php
    "True if enough distinct polyvalent heat pumps are available";
  Buildings.Controls.OBC.CDL.Logical.MultiAnd isAvaPhp[nSta](
    each final nin=5)
    if have_php
    "True if per-pool and disjoint polyvalent availability conditions are satisfied";
  Utilities.PlaceholderLogical phAvaPools[nSta](
    each final have_inp=have_php,
    each final have_inpPh=true)
    "Select per-pool availability check when plant has polyvalent heat pumps";
equation
  connect(selEquSta.y1ReqOrAltAndAva, nReqOrAltAva.u1) annotation (Line(points={{-30,-4},
    {-20,-4},{-20,40},{-10,40}},          color={255,0,255}));
  connect(selEquSta.y1ReqAndAva, nReqAndAva.u1) annotation (Line(points={{-30,0},
          {-22,0},{-22,-28},{-12,-28}},         color={255,0,255}));
  connect(isAva.y, y1)
    annotation (Line(points={{92,0},{120,0}}, color={255,0,255}));
  connect(u1Ava, booVecRep.u)
    annotation (Line(points={{-120,-40},{-90,-40}}, color={255,0,255}));
  connect(matStaEqu.y, selEquSta.uEquSta) annotation (Line(points={{-66,0},{-54,
          0}},                    color={0,0,127}));
  connect(booVecRep.y, selEquSta.u1Ava) annotation (Line(points={{-66,-40},{-60,
          -40},{-60,-6},{-54,-6}},     color={255,0,255}));
  connect(selEquSta.nTot, isReqAltAvaGreReq.u2) annotation (Line(points={{-30,8},
          {20,8},{20,12},{28,12}}, color={255,127,0}));
  connect(nReqOrAltAva.y, isReqAltAvaGreReq.u1)
    annotation (Line(points={{14,40},{20,40},{20,20},{28,20}},
                                               color={255,127,0}));
  connect(extSta.y, selEquSta.uEquSta) annotation (Line(points={{-66,40},{-60,
          40},{-60,0},{-54,0}}, color={0,0,127}));
  connect(notZer.y, isAva.u[1]) annotation (Line(points={{52,60},{60,60},{60,
          -2.33333},{68,-2.33333}},
         color={255,0,255}));
  connect(phAvaPools.y, isAva.u[2]) annotation (Line(points={{52,20},{60,
          20},{60,0},{68,0}},
    color={255,0,255}));
  connect(allReqAva.y, isAva.u[3]) annotation (Line(points={{52,-20},{60,-20},{
          60,2.33333},{68,2.33333}},
         color={255,0,255}));
  connect(nReqAndAva.y, allReqAva.u2) annotation (Line(points={{12,-28},{28,-28}},
                              color={255,127,0}));
  connect(selEquSta.nReq, allReqAva.u1) annotation (Line(points={{-30,6},{20,6},
          {20,-20},{28,-20}}, color={255,127,0}));
  connect(selEquSta.nTot, notZer.u) annotation (Line(points={{-30,8},{-22,8},{
          -22,60},{28,60}}, color={255,127,0}));
  connect(uStaOpp, extSta.u)
    annotation (Line(points={{-120,40},{-90,40}}, color={255,127,0}));
  connect(extSta.y, extEquHp.u);
  connect(extEquHp.y, nTotHpRea.u);
  connect(nTotHpRea.y, nTotHp.u);
  connect(selEquSta.y1ReqOrAltAndAva, extAvaHp.u);
  connect(extAvaHp.y, nAvaHp.u1);
  connect(nAvaHp.y, greHp.u1);
  connect(nTotHp.y, greHp.u2);
  connect(greHp.y, phAvaHp.u);
  connect(extSta.y, extEquPhpSin.u);
  connect(extEquPhpSin.y, nTotPhpSinRea.u);
  connect(nTotPhpSinRea.y, nTotPhpSin.u);
  connect(selEquSta.y1ReqOrAltAndAva, extAvaPhpSin.u);
  connect(extAvaPhpSin.y, nAvaPhpSin.u1);
  connect(nAvaPhpSin.y, grePhpSin.u1);
  connect(nTotPhpSin.y, grePhpSin.u2);
  connect(extSta.y, extEquPhpShc.u);
  connect(extEquPhpShc.y, nTotPhpShcRea.u);
  connect(nTotPhpShcRea.y, nTotPhpShc.u);
  connect(selEquSta.y1ReqOrAltAndAva, extAvaPhpShc.u);
  connect(extAvaPhpShc.y, nAvaPhpShc.u1);
  connect(nAvaPhpShc.y, grePhpShc.u1);
  connect(nTotPhpShc.y, grePhpShc.u2);
  connect(extAvaPhpSin.y, avaPhpUni.u1);
  connect(extAvaPhpShc.y, avaPhpUni.u2);
  connect(avaPhpUni.y, nAvaPhpUni.u1);
  connect(nTotPhpSin.y, nTotPhp.u1);
  connect(nTotPhpShc.y, nTotPhp.u2);
  connect(nAvaPhpUni.y, grePhpUni.u1);
  connect(nTotPhp.y, grePhpUni.u2);
  connect(isReqAltAvaGreReq.y, isAvaPhp.u[1]);
  connect(phAvaHp.y, isAvaPhp.u[2]);
  connect(grePhpSin.y, isAvaPhp.u[3]);
  connect(grePhpShc.y, isAvaPhp.u[4]);
  connect(grePhpUni.y, isAvaPhp.u[5]);
  connect(isAvaPhp.y, phAvaPools.u);
  connect(isReqAltAvaGreReq.y, phAvaPools.uPh);
  annotation (
    defaultComponentName="avaSta",
    Icon(
      coordinateSystem(
        preserveAspectRatio=true,
        extent={{-100,-100},{100,100}}),
      graphics={
        Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-150,150},{150,110}},
          textString="%name",
          textColor={0,0,255})}),
    Diagram(
      coordinateSystem(
        extent={{-100,-100},{100,100}}, grid={2,2})),
    Documentation(
      info="<html>
<p>
A stage is deemed available if all of the following are true:
</p>
<ul>
<li>
Each unit required to run at that stage without lead/lag alternate is available.
</li>
<li>
The number of units required to run at that stage &ndash;
with or without lead/lag alternate &ndash; that are available is greater
than or equal to the number of units required to run at that stage.
</li>
<li>
The number of units required to run at that stage &ndash;
with or without lead/lag alternate &ndash; is nonzero.
This condition is used by
<a href=\"modelica://Buildings.Templates.Plants.Controls.PolyvalentHeatPumps.StagingParameters\">
Buildings.Templates.Plants.Controls.PolyvalentHeatPumps.StagingParameters</a>
to encode that a stage is not feasible.
</li>
</ul>
<p>
Otherwise, the stage is deemed unavailable.
</p>
</html>", revisions="<html>
<ul>
<li>
December 9, 2026, by Michael Wetter:<br/>
Evaluated stage availability separately for non-polyvalent, single-mode
polyvalent, and SHC-mode polyvalent equipment pools and enforced distinct
physical unit counts when <code>have_php = true</code>.<br/>
This is for
<a href=\"https://github.com/lbl-srg/modelica-buildings/issues/#fixme\">Buildings, ##fixme</a>.
</li>
<li>
July 10, 2026, by Antoine Gautier:<br/>
Refactored to support plants with polyvalent heat pumps.<br/>
This is for <a href=\"https://github.com/lbl-srg/modelica-buildings/issues/4512\">#4512</a>.
</li>
<li>
March 29, 2024, by Antoine Gautier:<br/>
First implementation.
</li>
</ul>
</html>"));
end StageAvailability;
