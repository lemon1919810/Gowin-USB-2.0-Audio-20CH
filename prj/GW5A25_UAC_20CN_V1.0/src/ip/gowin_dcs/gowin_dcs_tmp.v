//Copyright (C)2014-2026 Gowin Semiconductor Corporation.
//All rights reserved.
//File Title: Template file for instantiation
//Tool Version: V1.9.12.03 (64-bit)
//IP Version: 1.0
//Part Number: GW5A-LV25UG324C2/I1
//Device: GW5A-25
//Device Version: A
//Created Time: Thu Jul 23 09:04:59 2026

//Change the instance name and port connections to the signal names
//--------Copy here to design--------

    Gowin_DCS your_instance_name(
        .clkout(clkout), //output clkout
        .clksel(clksel), //input [3:0] clksel
        .clkin0(clkin0), //input clkin0
        .clkin1(clkin1), //input clkin1
        .clkin2(clkin2), //input clkin2
        .clkin3(clkin3) //input clkin3
    );

//--------Copy end-------------------
