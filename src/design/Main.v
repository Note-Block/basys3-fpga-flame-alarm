//顶层

module Main (
    input wire clk,

    //按键与开关
    input wire btnL_in,              //左 烟阈设置
    input wire btnC_in,              //中 短按消音 长按3s复位
    input wire btnR_in,              //右 温阈设置
    input wire btnU_in,              //上 值加
    input wire btnD_in,              //下 值减
    
    input wire sw0,                  //手动烟报
    input wire sw1,                  //手动红报
    input wire sw2,                  //手动温报

    //红外传感器信号
    input wire ja1_ir,               //低有效 JA1

    //ADC0832
    input wire adc_do,
    output wire adc_cs,
    output wire adc_clk,
    output wire adc_di,

    //显示与声音
    output wire [3:0] an,            //数码管位
    output wire [7:0] seg,           //数码管段
    output wire [15:0] led,          //LED
    output reg  piezo_buzzer         //蜂鸣器
);


    wire ir_high_trigger = ~ja1_ir;   // 红外极性翻转


    //全局复位 上电复位 3秒长按复位
    reg [15:0] power_on_cnt = 16'd0;
    reg power_on_rst = 1'b1;
    
    always @(posedge clk) begin
        if (power_on_cnt < 16'hFFFF) begin
            power_on_cnt <= power_on_cnt + 1'b1;
            power_on_rst <= 1'b1;
        end else begin
            power_on_rst <= 1'b0;
        end
    end

    //按键消抖
    wire btnL, btnC, btnR, btnU, btnD;
    buttonClear u_main_debounce (
        .clk(clk),
        .btnL_in(btnL_in), .btnC_in(btnC_in), .btnR_in(btnR_in), .btnU_in(btnU_in), .btnD_in(btnD_in),
        .sw0_in(1'b0), .sw1_in(1'b0), .sw2_in(1'b0),
        .btnL_out(btnL), .btnC_out(btnC), .btnR_out(btnR), .btnU_out(btnU), .btnD_out(btnD)
    );

    // 长按 3s 复位
    reg [28:0] rst_3s_cnt;
    reg sys_rst_3s; 

    always @(posedge clk) begin
        if (btnC) begin
            if (rst_3s_cnt >= 29'd299_999_999) begin // 3s
                sys_rst_3s  <= 1'b1;
                rst_3s_cnt  <= rst_3s_cnt;
            end else begin
                sys_rst_3s  <= 1'b0;
                rst_3s_cnt  <= rst_3s_cnt + 1'b1;
            end
        end else begin
            sys_rst_3s  <= 1'b0;
            rst_3s_cnt  <= 29'd0;
        end
    end

    wire total_rst_high = power_on_rst | sys_rst_3s;

    //消音
    reg btnC_d;
    wire btnC_pos = (btnC == 1'b1) && (btnC_d == 1'b0);
    always @(posedge clk or posedge total_rst_high) begin
        if (total_rst_high) btnC_d <= 1'b0;
        else                 btnC_d <= btnC;
    end

    reg silence_reg;
    wire [1:0] env_status_raw; 
    reg  [1:0] env_status;     

    always @(posedge clk or posedge total_rst_high) begin
        if (total_rst_high) begin
            silence_reg <= 1'b0;
        end else begin
            if (env_status == 2'b11) begin 
                if (btnC_pos) silence_reg <= 1'b1; //仅报警可消音
            end else begin
                silence_reg <= 1'b0; //退出报警自动恢复
            end
        end
    end

    //ADC采集与译码
    wire [7:0] ch0_raw_data; 
    wire [7:0] ch1_raw_data; 

    adc0832Driver u_adc_drive (
        .clk(clk),
        .rst_n(total_rst_high), 
        .adc_do(adc_do),
        .adc_cs(adc_cs), .adc_clk(adc_clk), .adc_di(adc_di),
        .ch0_data(ch0_raw_data), .ch1_data(ch1_raw_data)
    );

    wire [3:0] cur_temp_tens,  cur_temp_ones;
    wire [3:0] cur_smoke_tens, cur_smoke_ones;

    decoderAdc u_adc_decoder (
        .ch0_data(ch0_raw_data), .ch1_data(ch1_raw_data),
        .temp_10(cur_temp_tens),   .temp_1(cur_temp_ones),
        .smoke_10(cur_smoke_tens), .smoke_1(cur_smoke_ones)
    );

    wire [7:0] bin_cur_smoke = (cur_smoke_tens * 4'd10) + cur_smoke_ones;
    wire [7:0] bin_cur_temp  = (cur_temp_tens * 4'd10) + cur_temp_ones;

    //参数调节
    wire smoke_edit, temp_edit; 
    wire [3:0] set_temp_tens,  set_temp_ones;
    wire [3:0] set_smoke_tens, set_smoke_ones;
    wire [7:0] bin_smoke_threshold;
    wire [7:0] bin_temp_threshold;

    control u_system_control (
        .clk(clk),
        .rst_high(total_rst_high),
        .btnL_in(btnL), .btnC_in(btnC), .btnR_in(btnR), .btnU_in(btnU), .btnD_in(btnD),
        .smoke_edit_status(smoke_edit),
        .temp_edit_status(temp_edit),
        .temp_tens(set_temp_tens),   .temp_ones(set_temp_ones),
        .smoke_tens(set_smoke_tens), .smoke_ones(set_smoke_ones),
        .bin_temp_threshold(bin_temp_threshold),
        .bin_smoke_threshold(bin_smoke_threshold)
    );

    wire [1:0] edit_status_bus = smoke_edit ? 2'b10 :
                                 temp_edit  ? 2'b11 : 2'b00;

    //
    //环境判定
    wire [7:0] final_smoke_val = sw0 ? 8'd99 : bin_cur_smoke;
    wire [7:0] final_temp_val  = sw2 ? 8'd99 : bin_cur_temp;
    wire final_ir_signal       = sw1 ? 1'b1  : ir_high_trigger;

    judge u_safety_judge (
        .cur_smoke(final_smoke_val),
        .cur_temp(final_temp_val),
        .ir_signal(~final_ir_signal),
        .smoke_threshold(bin_smoke_threshold),
        .temp_threshold(bin_temp_threshold),
        .env_status(env_status_raw) 
    );

    //系统时钟域同步锁存消抖
    always @(posedge clk or posedge total_rst_high) begin
        if (total_rst_high) begin
            env_status <= 2'b01; // 默认正常
        end else begin
            env_status <= env_status_raw;
        end
    end

    //UI渲染
    ui u_ui_renderer (
        .clk(clk),
        .rst_high(total_rst_high),
        .env_status(env_status),       
        .edit_status(edit_status_bus),
        .cur_temp_tens(cur_temp_tens),   .cur_temp_ones(cur_temp_ones),
        .cur_smoke_tens(cur_smoke_tens), .cur_smoke_ones(cur_smoke_ones),
        .set_temp_tens(set_temp_tens),   .set_temp_ones(set_temp_ones),
        .set_smoke_tens(set_smoke_tens), .set_smoke_ones(set_smoke_ones),
        .an(an), .seg(seg), .led(led)
    );


    //蜂鸣器
    reg [22:0] buzzer_cnt;
    reg        buzzer_wave;

    always @(posedge clk or posedge total_rst_high) begin
        if (total_rst_high) begin
            buzzer_cnt  <= 23'd0;
            buzzer_wave <= 1'b0;
        end else begin
            if (env_status == 2'b11) begin
                if (buzzer_cnt >= 23'd4_999_999) begin
                    buzzer_cnt  <= 23'd0;
                    buzzer_wave <= ~buzzer_wave;
                end else begin
                    buzzer_cnt  <= buzzer_cnt + 1'b1;
                end
            end else begin
                buzzer_cnt  <= 23'd0;
                buzzer_wave <= 1'b0;
            end
        end
    end

    always @(*) begin
        if (env_status == 2'b11 && !silence_reg) begin
            piezo_buzzer = buzzer_wave;
        end else begin
            piezo_buzzer = 1'b1;
        end
    end

endmodule