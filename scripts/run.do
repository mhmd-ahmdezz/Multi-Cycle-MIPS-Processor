quit -sim
vlib work
vlog -sv -f ./scripts/files.f
vsim -voptargs=+acc work.top_tb
add wave -position insertpoint\
sim:/top_tb/DUT/clk \
sim:/top_tb/DUT/arst \
sim:/top_tb/DUT/mem/mem \
sim:/top_tb/DUT/data_path/RegFile/reg_file \
sim:/top_tb/DUT/control_unit/main_controller/current_state \
sim:/top_tb/DUT/control_unit/main_controller/next_state \
sim:/top_tb/DUT/data_path/* \
sim:/top_tb/DUT/data_path/RegFile/*
run -all