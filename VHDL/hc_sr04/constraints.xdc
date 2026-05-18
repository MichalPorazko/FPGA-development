constarints:
## Clock signal
set_property -dict { PACKAGE_PIN E3    IOSTANDARD LVCMOS33 } [get_ports { Clock100MHz }]; #IO_L12P_T1_MRCC_35 Sch=gclk[100]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { Clock100MHz }];


## Switches
set_property -dict { PACKAGE_PIN A8    IOSTANDARD LVCMOS33 } [get_ports { reset }]; #IO_L12N_T1_MRCC_16 Sch=sw[0]


## LCD Display
set_property -dict { PACKAGE_PIN V15   IOSTANDARD LVCMOS33 } [get_ports { RS  }]; #IO_L16P_T2_CSI_B_14          Sch=ck_io[0]
set_property -dict { PACKAGE_PIN U16   IOSTANDARD LVCMOS33 } [get_ports { E   }]; #IO_L18P_T2_A12_D28_14        Sch=ck_io[1]
set_property -dict { PACKAGE_PIN V16   IOSTANDARD LVCMOS33 } [get_ports { lcd_data[0] }]; #IO_L16N_T2_A15_D31_14 Sch=ck_io[27]
set_property -dict { PACKAGE_PIN P14   IOSTANDARD LVCMOS33 } [get_ports { lcd_data[1]}]; #IO_L8N_T1_D12_14             Sch=ck_io[2]
set_property -dict { PACKAGE_PIN M13   IOSTANDARD LVCMOS33 } [get_ports { lcd_data[2] }]; #IO_L6N_T0_D08_VREF_14 Sch=ck_io[28]
set_property -dict { PACKAGE_PIN T11   IOSTANDARD LVCMOS33 } [get_ports { lcd_data[3] }]; #IO_L19P_T3_A10_D26_14        Sch=ck_io[3]


## Audio I2S Codec
##set_property -dict { PACKAGE_PIN R10   IOSTANDARD LVCMOS33 } [get_ports { I2S_DIN }]; #IO_25_14 Sch=ck_io[29]
##set_property -dict { PACKAGE_PIN R12   IOSTANDARD LVCMOS33 } [get_ports { I2S_DOUT  }]; #IO_L5P_T0_D06_14             Sch=ck_io[4]

set_property -dict { PACKAGE_PIN L18   IOSTANDARD LVCMOS33 } [get_ports { Trig  }]; #IO_L4P_T0_D04_14 Sch=ck_scl
set_property -dict { PACKAGE_PIN R18   IOSTANDARD LVCMOS33 } [get_ports { Echo }]; #IO_L7P_T1_D09_14 			Sch=ck_io[39]

set_property -dict { PACKAGE_PIN T14   IOSTANDARD LVCMOS33 } [get_ports { Trig_extra  }]; #IO_L14P_T2_SRCC_14           Sch=ck_io[5]
set_property -dict { PACKAGE_PIN R11   IOSTANDARD LVCMOS33 } [get_ports { Echo_previous_extra }]; #IO_0_14  		 			Sch=ck_io[30]
set_property -dict { PACKAGE_PIN R13   IOSTANDARD LVCMOS33 } [get_ports { Echo_current_extra }]; #IO_L5N_T0_D07_14 			Sch=ck_io[31]



       

set_property -dict { PACKAGE_PIN F1    IOSTANDARD LVCMOS33 } [get_ports { distance_result[0] }]; #IO_L18P_T2_35 Sch=ck_sck
set_property -dict { PACKAGE_PIN C1    IOSTANDARD LVCMOS33 } [get_ports { distance_result[1] }]; #IO_L16N_T2_35 Sch=ck_ss
set_property -dict { PACKAGE_PIN G1    IOSTANDARD LVCMOS33 } [get_ports { distance_result[2] }]; #IO_L17N_T2_35 Sch=ck_miso
set_property -dict { PACKAGE_PIN T15   IOSTANDARD LVCMOS33 } [get_ports { distance_result[3] }]; #IO_L14N_T2_SRCC_14           Sch=ck_io[6]
set_property -dict { PACKAGE_PIN R15   IOSTANDARD LVCMOS33 } [get_ports { distance_result[4] }]; #IO_L13N_T2_MRCC_14 			Sch=ck_io[32]
set_property -dict { PACKAGE_PIN T16   IOSTANDARD LVCMOS33 } [get_ports { distance_result[5] }]; #IO_L15N_T2_DQS_DOUT_CSO_B_14 Sch=ck_io[7]
set_property -dict { PACKAGE_PIN P15   IOSTANDARD LVCMOS33 } [get_ports { distance_result[6] }]; #IO_L13P_T2_MRCC_14 			Sch=ck_io[33]
set_property -dict { PACKAGE_PIN R16   IOSTANDARD LVCMOS33 } [get_ports { distance_result[7] }]; #IO_L15P_T2_DQS_RDWR_B_14 	Sch=ck_io[34]
set_property -dict { PACKAGE_PIN V17   IOSTANDARD LVCMOS33 } [get_ports { distance_result[8] }]; #IO_L18N_T2_A11_D27_14        Sch=ck_io[10]
set_property -dict { PACKAGE_PIN N14   IOSTANDARD LVCMOS33 } [get_ports { distance_result[9] }]; #IO_L8P_T1_D11_14 			Sch=ck_io[36]

set_property -dict { PACKAGE_PIN M16   IOSTANDARD LVCMOS33 } [get_ports { start_extra }]; #IO_L10P_T1_D14_14 


set_property -dict { PACKAGE_PIN F5    IOSTANDARD LVCMOS33 } [get_ports { Segment_A }]; #IO_0_35           	Sch=ck_a[0]		ChipKit pin=A0
set_property -dict { PACKAGE_PIN D8    IOSTANDARD LVCMOS33 } [get_ports { Segment_B }]; #IO_L4P_T0_35      	Sch=ck_a[1]		ChipKit pin=A1
set_property -dict { PACKAGE_PIN C7    IOSTANDARD LVCMOS33 } [get_ports { Segment_C }]; #IO_L4N_T0_35      	Sch=ck_a[2]		ChipKit pin=A2


