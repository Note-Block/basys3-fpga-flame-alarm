//控制与菜单模块

module control (
    input wire clk,
    input wire rst_high,//高复位

    //未消抖输入
    input wire btnL_in,//按钮左
    input wire btnC_in,//按钮中
    input wire btnR_in,//按钮右
    input wire btnU_in,//按钮上
    input wire btnD_in,//按钮下

    //工作状态
    output reg smoke_edit_status,      //烟雾阈值修改状态 高修改
    output reg temp_edit_status,       //温度阈值修改状态

    //BCD 码传出
    output wire [3:0] temp_tens,       //温十
    output wire [3:0] temp_ones,       //温个
    output wire [3:0] smoke_tens,      //烟十
    output wire [3:0] smoke_ones,      //烟个

    output wire [7:0] bin_temp_threshold,   //温阈
    output wire [7:0] bin_smoke_threshold   //烟阈
);


    wire btnL_clean;
    wire btnC_clean;
    wire btnR_clean;
    wire btnU_clean;
    wire btnD_clean;

    buttonClear u_buttonClear (
        .clk(clk),
        .btnL_in(btnL_in),
        .btnC_in(btnC_in),
        .btnR_in(btnR_in),
        .btnU_in(btnU_in),
        .btnD_in(btnD_in),
        .sw0_in(1'b0),
        .sw1_in(1'b0),
        .sw2_in(1'b0),
        .btnL_out(btnL_clean),
        .btnC_out(btnC_clean),
        .btnR_out(btnR_clean),
        .btnU_out(btnU_clean),
        .btnD_out(btnD_clean),
        .sw0_out(),
        .sw1_out(),
        .sw2_out()
    );


    reg btnL_r1, btnL_r2, btnL_r3;
    reg btnC_r1, btnC_r2, btnC_r3;
    reg btnR_r1, btnR_r2, btnR_r3;
    reg btnU_r1, btnU_r2, btnU_r3;
    reg btnD_r1, btnD_r2, btnD_r3;

    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            btnL_r1 <= 1'b0; btnL_r2 <= 1'b0; btnL_r3 <= 1'b0;
            btnC_r1 <= 1'b0; btnC_r2 <= 1'b0; btnC_r3 <= 1'b0;
            btnR_r1 <= 1'b0; btnR_r2 <= 1'b0; btnR_r3 <= 1'b0;
            btnU_r1 <= 1'b0; btnU_r2 <= 1'b0; btnU_r3 <= 1'b0;
            btnD_r1 <= 1'b0; btnD_r2 <= 1'b0; btnD_r3 <= 1'b0;
        end else begin
            btnL_r1 <= btnL_clean; btnL_r2 <= btnL_r1; btnL_r3 <= btnL_r2;
            btnC_r1 <= btnC_clean; btnC_r2 <= btnC_r1; btnC_r3 <= btnC_r2;
            btnR_r1 <= btnR_clean; btnR_r2 <= btnR_r1; btnR_r3 <= btnR_r2;
            btnU_r1 <= btnU_clean; btnU_r2 <= btnU_r1; btnU_r3 <= btnU_r2;
            btnD_r1 <= btnD_clean; btnD_r2 <= btnD_r1; btnD_r3 <= btnD_r2;
        end
    end

    wire btnL_pos = btnL_r2 && !btnL_r3;
    wire btnC_pos = btnC_r2 && !btnC_r3;
    wire btnR_pos = btnR_r2 && !btnR_r3;
    wire btnU_pos = btnU_r2 && !btnU_r3;
    wire btnD_pos = btnD_r2 && !btnD_r3;


    //菜单切换逻辑
    always @(posedge clk or posedge rst_high) begin
        if (rst_high) begin
            smoke_edit_status <= 1'b0;
            temp_edit_status  <= 1'b0;
        end else begin
            if (smoke_edit_status) begin
                //设置烟雾状态
                if (btnL_pos) begin
                    smoke_edit_status <= 1'b0;//返回
                end
            end 
            else if (temp_edit_status) begin
                //设置温度状态
                if (btnR_pos) begin
                    temp_edit_status  <= 1'b0;//返回
                end
            end 
            else begin
                //未修改状态响应
                if (btnL_pos) begin
                    smoke_edit_status <= 1'b1;//左烟
                end 
                else if (btnR_pos) begin
                    temp_edit_status  <= 1'b1;//右温
                end
            end
        end
    end


    wire ctrl_inc = (smoke_edit_status || temp_edit_status) ? btnU_pos : 1'b0;
    wire ctrl_dec = (smoke_edit_status || temp_edit_status) ? btnD_pos : 1'b0;


    reg [1:0] sel_mode_wire;
    always @(*) begin
        if (smoke_edit_status)      sel_mode_wire = 2'b10;
        else if (temp_edit_status)  sel_mode_wire = 2'b11;
        else                        sel_mode_wire = 2'b00;
    end

    thresholdSetting u_threshold_inst (
        .clk(clk),
        .rst_high(rst_high),
        .val_inc(ctrl_inc),
        .val_dec(ctrl_dec),
        .sel_mode(sel_mode_wire),
        .temp_tens(temp_tens),
        .temp_ones(temp_ones),
        .smoke_tens(smoke_tens),
        .smoke_ones(smoke_ones),
        .bin_temp_threshold(bin_temp_threshold), 
        .bin_smoke_threshold(bin_smoke_threshold)
    );

endmodule