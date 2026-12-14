#!/bin/bash
LIBDIR=$HOME/open_pdks/sources/sky130_fd_sc_hd/timing
CORNERS="tt_025C_1v80 ff_100C_1v65 ff_100C_1v95 ff_n40C_1v56 ff_n40C_1v65
ff_n40C_1v76 ss_100C_1v40 ss_100C_1v60 ss_n40C_1v28 ss_n40C_1v35
ss_n40C_1v40 ss_n40C_1v44 ss_n40C_1v76"
mkdir -p reports_mine
CSV=reports_mine/mine_sta_summary.csv
echo "corner,worst_setup_slack,worst_hold_slack,wns,tns" > $CSV

get() { awk -v m="@@$1" '$0==m {f=1; next} f && /slack [(]/ {print $1; exit} f && /^(wns|tns)/ {print $NF; exit}' "$2"; }

for c in $CORNERS; do
  rpt=reports_mine/$c.rpt
  cat > reports_mine/run.tcl <<TCL
read_liberty $LIBDIR/sky130_fd_sc_hd__$c.lib
read_liberty src/lib/avsdpll.lib
read_liberty src/lib/avsddac.lib
read_verilog output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc
read_sdc sdc/mine.sdc
puts "@@setup"
report_checks -path_delay max -fields {slew cap input_pins nets fanout} -digits 4
puts "@@hold"
report_checks -path_delay min -fields {slew cap input_pins nets fanout} -digits 4
puts "@@wns"
report_wns -digits 4
puts "@@tns"
report_tns -digits 4
TCL
  sta -no_splash -exit reports_mine/run.tcl > $rpt 2>&1
  if grep -q '^Error' $rpt; then
    echo "FAILED at $c:"; grep '^Error' $rpt | head -5; exit 1
  fi
  echo "$c,$(get setup $rpt),$(get hold $rpt),$(get wns $rpt),$(get tns $rpt)" >> $CSV
  echo "Done: $c"
done
column -t -s, $CSV
