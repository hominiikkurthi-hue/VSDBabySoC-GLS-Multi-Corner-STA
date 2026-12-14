read_liberty /home/homin/open_pdks/sources/sky130_fd_sc_hd/timing/sky130_fd_sc_hd__ss_n40C_1v76.lib
read_liberty src/lib/avsdpll.lib
read_liberty src/lib/avsddac.lib
read_verilog output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc
read_sdc sdc/mine.sdc
puts "@@setup"
report_checks -path_delay max -fields {slew cap input_pins fanout} -digits 4
puts "@@hold"
report_checks -path_delay min -fields {slew cap input_pins fanout} -digits 4
puts "@@wns"
report_wns -digits 4
puts "@@tns"
report_tns -digits 4
