within Buildings.Examples;
model ArrayConditionalElements
  record Rec
    parameter Boolean have_pump;
    parameter Real dp_nominal if have_pump;
  end Rec;
  parameter Rec rec[2](
    have_pump={true, false});
end ArrayConditionalElements;
