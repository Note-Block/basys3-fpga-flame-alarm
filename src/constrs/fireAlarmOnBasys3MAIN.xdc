#clk 100Mhz
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]


#ADC0832
#时钟
set_property PACKAGE_PIN G3 [get_ports adc_clk]
set_property IOSTANDARD LVCMOS33 [get_ports adc_clk]

#使能
set_property PACKAGE_PIN H1 [get_ports adc_cs]
set_property IOSTANDARD LVCMOS33 [get_ports adc_cs]

#传入00-11
set_property PACKAGE_PIN K2 [get_ports adc_di]
set_property IOSTANDARD LVCMOS33 [get_ports adc_di]

#返回0-255
set_property PACKAGE_PIN H2 [get_ports adc_do]
set_property IOSTANDARD LVCMOS33 [get_ports adc_do]




#数码管
#位选 低有效
set_property PACKAGE_PIN U2 [get_ports {an[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[0]}]
set_property PACKAGE_PIN U4 [get_ports {an[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[1]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]
set_property PACKAGE_PIN W4 [get_ports {an[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]

#段选 低有效
set_property PACKAGE_PIN W7 [get_ports {seg[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[0]}]
set_property PACKAGE_PIN W6 [get_ports {seg[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[1]}]
set_property PACKAGE_PIN U8 [get_ports {seg[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[2]}]
set_property PACKAGE_PIN V8 [get_ports {seg[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[3]}]
set_property PACKAGE_PIN U5 [get_ports {seg[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[4]}]
set_property PACKAGE_PIN V5 [get_ports {seg[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[5]}]
set_property PACKAGE_PIN U7 [get_ports {seg[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[6]}]
set_property PACKAGE_PIN V7 [get_ports {seg[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[7]}]


#LED
set_property IOSTANDARD LVCMOS33 [get_ports {led[15]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[14]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[13]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[12]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[11]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[10]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[9]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[0]}]
set_property PACKAGE_PIN U16 [get_ports {led[0]}]
set_property PACKAGE_PIN E19 [get_ports {led[1]}]
set_property PACKAGE_PIN U19 [get_ports {led[2]}]
set_property PACKAGE_PIN V19 [get_ports {led[3]}]
set_property PACKAGE_PIN W18 [get_ports {led[4]}]
set_property PACKAGE_PIN U15 [get_ports {led[5]}]
set_property PACKAGE_PIN U14 [get_ports {led[6]}]
set_property PACKAGE_PIN V14 [get_ports {led[7]}]
set_property PACKAGE_PIN V13 [get_ports {led[8]}]
set_property PACKAGE_PIN V3 [get_ports {led[9]}]
set_property PACKAGE_PIN W3 [get_ports {led[10]}]
set_property PACKAGE_PIN U3 [get_ports {led[11]}]
set_property PACKAGE_PIN P3 [get_ports {led[12]}]
set_property PACKAGE_PIN N3 [get_ports {led[13]}]
set_property PACKAGE_PIN P1 [get_ports {led[14]}]
set_property PACKAGE_PIN L1 [get_ports {led[15]}]

#按钮
set_property IOSTANDARD LVCMOS33 [get_ports btnC_in]
set_property IOSTANDARD LVCMOS33 [get_ports btnD_in]
set_property IOSTANDARD LVCMOS33 [get_ports btnL_in]
set_property IOSTANDARD LVCMOS33 [get_ports btnR_in]
set_property IOSTANDARD LVCMOS33 [get_ports btnU_in]
set_property PACKAGE_PIN U18 [get_ports btnC_in]
set_property PACKAGE_PIN U17 [get_ports btnD_in]
set_property PACKAGE_PIN W19 [get_ports btnL_in]
set_property PACKAGE_PIN T17 [get_ports btnR_in]
set_property PACKAGE_PIN T18 [get_ports btnU_in]

#蜂鸣器 低有效
set_property IOSTANDARD LVCMOS33 [get_ports piezo_buzzer]
set_property PACKAGE_PIN G2 [get_ports piezo_buzzer]

#开关
set_property IOSTANDARD LVCMOS33 [get_ports sw0]
set_property IOSTANDARD LVCMOS33 [get_ports sw1]
set_property IOSTANDARD LVCMOS33 [get_ports sw2]
set_property PACKAGE_PIN V17 [get_ports sw0]
set_property PACKAGE_PIN V16 [get_ports sw1]
set_property PACKAGE_PIN W16 [get_ports sw2]

#红外输入 低有效
set_property PACKAGE_PIN J1 [get_ports ja1_ir]
set_property IOSTANDARD LVCMOS33 [get_ports ja1_ir]
